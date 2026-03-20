import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/cloudinary_service.dart';
import '../services/storage_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  List<UserModel> _friendSuggestions = [];
  bool _isLoading = false;

  UserModel? get user => _user;
  List<UserModel> get friendSuggestions => _friendSuggestions;
  bool get isLoading => _isLoading;

  Future<void> loadUser(String uid) async {
    _setLoading(true);
    try {
      _user = await FirestoreService.getUser(uid);
    } catch (e) {
      debugPrint('Error loading user: $e');
    }
    _setLoading(false);
  }

  Future<void> loadFriendSuggestions(String currentUserId) async {
    try {
      final friendIds = _user?.friends ?? [];
      _friendSuggestions = await FirestoreService.getFriendSuggestions(
        currentUserId,
        friendIds,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading friend suggestions: $e');
    }
  }

  Future<bool> updateProfile({
    String? displayName,
    String? bio,
    File? profilePic,
    File? coverPic,
  }) async {
    _setLoading(true);
    try {
      final updates = <String, dynamic>{};

      if (displayName != null) updates['displayName'] = displayName;
      if (bio != null) updates['bio'] = bio;

      if (profilePic != null) {
        final url = await StorageService.uploadProfilePic(profilePic, _user!.uid);
        if (url != null) updates['profilePicUrl'] = url;
      }

      if (coverPic != null) {
        final url = await StorageService.uploadCoverPic(coverPic, _user!.uid);
        if (url != null) updates['coverPicUrl'] = url;
      }

      if (updates.isNotEmpty) {
        await FirestoreService.updateUser(_user!.uid, updates);
        await loadUser(_user!.uid);
      }

      _setLoading(false);
      return true;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendFriendRequest(String fromUid, String toUid) async {
    try {
      await FirestoreService.sendFriendRequest(fromUid, toUid);
      return true;
    } catch (e) {
      debugPrint('Error sending friend request: $e');
      return false;
    }
  }

  Future<bool> cancelFriendRequest(String fromUid, String toUid) async {
    try {
      await FirestoreService.cancelFriendRequest(fromUid, toUid);
      return true;
    } catch (e) {
      debugPrint('Error canceling friend request: $e');
      return false;
    }
  }

  Future<bool> acceptFriendRequest(String fromUid, String toUid) async {
    try {
      await FirestoreService.acceptFriendRequest(fromUid, toUid);
      await loadUser(toUid);
      return true;
    } catch (e) {
      debugPrint('Error accepting friend request: $e');
      return false;
    }
  }

  Future<bool> rejectFriendRequest(String fromUid, String toUid) async {
    try {
      await FirestoreService.rejectFriendRequest(fromUid, toUid);
      return true;
    } catch (e) {
      debugPrint('Error rejecting friend request: $e');
      return false;
    }
  }

  Future<bool> unfriend(String uid1, String uid2) async {
    try {
      await FirestoreService.unfriend(uid1, uid2);
      await loadUser(uid1);
      return true;
    } catch (e) {
      debugPrint('Error unfriending: $e');
      return false;
    }
  }

  Future<bool> followUser(String fromUid, String toUid) async {
    try {
      await FirestoreService.followUser(fromUid, toUid);
      return true;
    } catch (e) {
      debugPrint('Error following user: $e');
      return false;
    }
  }

  Future<bool> unfollowUser(String fromUid, String toUid) async {
    try {
      await FirestoreService.unfollowUser(fromUid, toUid);
      return true;
    } catch (e) {
      debugPrint('Error unfollowing user: $e');
      return false;
    }
  }

  Future<List<UserModel>> searchUsers(String query) async {
    return await FirestoreService.searchUsers(query);
  }

  Future<List<UserModel>> getFriends(List<String> friendIds) async {
    return await FirestoreService.getUsers(friendIds);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
