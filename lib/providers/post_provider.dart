import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../models/notification_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class PostProvider extends ChangeNotifier {
  List<PostModel> _posts = [];
  List<PostModel> _userPosts = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMorePosts = true;
  String? _lastPostId;
  StreamSubscription? _feedSubscription;

  List<PostModel> get posts => _posts;
  List<PostModel> get userPosts => _userPosts;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMorePosts => _hasMorePosts;

  void initFeedStream(String currentUserId) {
    _feedSubscription?.cancel();
    _feedSubscription = FirestoreService.getFeedStream([currentUserId]).listen(
      (posts) {
        _posts = posts;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Error loading feed: $e');
      },
    );
  }

  Future<void> loadFeed(List<String> friendIds) async {
    _setLoading(true);
    try {
      _posts = await _loadPosts(friendIds, null);
      if (_posts.isNotEmpty) {
        _lastPostId = _posts.last.id;
      }
      _hasMorePosts = _posts.length >= 20;
    } catch (e) {
      debugPrint('Error loading feed: $e');
    }
    _setLoading(false);
  }

  Future<void> loadMorePosts(List<String> friendIds) async {
    if (_isLoadingMore || !_hasMorePosts) return;
    
    _isLoadingMore = true;
    notifyListeners();

    try {
      final newPosts = await _loadPosts(friendIds, _lastPostId);
      if (newPosts.isEmpty) {
        _hasMorePosts = false;
      } else {
        _posts.addAll(newPosts);
        _lastPostId = newPosts.last.id;
      }
    } catch (e) {
      debugPrint('Error loading more posts: $e');
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  Future<List<PostModel>> _loadPosts(List<String> friendIds, String? lastPostId) async {
    final userIds = [...friendIds];
    if (userIds.isEmpty) {
      userIds.add('__none__');
    }
    
    return [];
  }

  Future<void> refreshFeed(List<String> friendIds) async {
    _lastPostId = null;
    _hasMorePosts = true;
    await loadFeed(friendIds);
  }

  Future<void> loadUserPosts(String userId) async {
    _setLoading(true);
    try {
      _userPosts = await FirestoreService.getUserPosts(userId);
    } catch (e) {
      debugPrint('Error loading user posts: $e');
    }
    _setLoading(false);
  }

  Future<String?> createPost({
    required String authorId,
    required String authorName,
    required String authorPic,
    required String content,
    List<File>? images,
    String? videoUrl,
    PostPrivacy privacy = PostPrivacy.public_,
    String? location,
    required String currentUserId,
    required String currentUserName,
    required String currentUserPic,
  }) async {
    _setLoading(true);
    try {
      List<String> imageUrls = [];
      
      if (images != null && images.isNotEmpty) {
        for (int i = 0; i < images.length; i++) {
          final url = await StorageService.uploadPostImage(images[i], '', i);
          if (url != null) {
            imageUrls.add(url);
          }
        }
      }

      final post = PostModel(
        id: '',
        authorId: authorId,
        authorName: authorName,
        authorPic: authorPic,
        content: content,
        images: imageUrls,
        videoUrl: videoUrl,
        privacy: privacy,
        createdAt: DateTime.now(),
        location: location,
      );

      final postId = await FirestoreService.createPost(post);
      
      _posts.insert(0, post.copyWith(id: postId));
      notifyListeners();

      _setLoading(false);
      return postId;
    } catch (e) {
      debugPrint('Error creating post: $e');
      _setLoading(false);
      return null;
    }
  }

  Future<bool> deletePost(String postId) async {
    try {
      await FirestoreService.deletePost(postId);
      _posts.removeWhere((post) => post.id == postId);
      _userPosts.removeWhere((post) => post.id == postId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting post: $e');
      return false;
    }
  }

  Future<void> likePost(String postId, String userId) async {
    try {
      await FirestoreService.likePost(postId, userId);
      final index = _posts.indexWhere((p) => p.id == postId);
      if (index != -1) {
        final post = _posts[index];
        final newLikes = [...post.likes, userId];
        _posts[index] = post.copyWith(likes: newLikes);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error liking post: $e');
    }
  }

  Future<void> unlikePost(String postId, String userId) async {
    try {
      await FirestoreService.unlikePost(postId, userId);
      final index = _posts.indexWhere((p) => p.id == postId);
      if (index != -1) {
        final post = _posts[index];
        final newLikes = post.likes.where((id) => id != userId).toList();
        _posts[index] = post.copyWith(likes: newLikes);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error unliking post: $e');
    }
  }

  Future<void> addReaction(
    String postId,
    ReactionType reactionType,
    String userId,
    String userName,
  ) async {
    try {
      await FirestoreService.addReaction(postId, reactionType.name, userId);
      
      final index = _posts.indexWhere((p) => p.id == postId);
      if (index != -1) {
        final post = _posts[index];
        final reactions = Map<String, int>.from(post.reactions);
        reactions[reactionType.name] = (reactions[reactionType.name] ?? 0) + 1;
        _posts[index] = post.copyWith(reactions: reactions);
        
        if (!post.likes.contains(userId)) {
          final newLikes = [...post.likes, userId];
          _posts[index] = _posts[index].copyWith(likes: newLikes);
        }
        
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error adding reaction: $e');
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _feedSubscription?.cancel();
    super.dispose();
  }
}
