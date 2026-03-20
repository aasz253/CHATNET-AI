import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/post/post_card.dart';
import '../../widgets/common/loading_shimmer.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _scrollController.addListener(_onScroll);
  }

  void _loadPosts() {
    final authProvider = context.read<AuthProvider>();
    final postProvider = context.read<PostProvider>();
    
    if (authProvider.currentUser != null) {
      final friendIds = authProvider.currentUser!.friends;
      postProvider.initFeedStream(authProvider.currentUserId!);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final authProvider = context.read<AuthProvider>();
      final postProvider = context.read<PostProvider>();
      
      if (authProvider.currentUser != null) {
        postProvider.loadMorePosts(authProvider.currentUser!.friends);
      }
    }
  }

  Future<void> _refresh() async {
    final authProvider = context.read<AuthProvider>();
    final postProvider = context.read<PostProvider>();
    
    if (authProvider.currentUser != null) {
      await postProvider.refreshFeed(authProvider.currentUser!.friends);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppStrings.appName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.message_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer2<AuthProvider, PostProvider>(
        builder: (context, auth, post, _) {
          if (post.isLoading && post.posts.isEmpty) {
            return const LoadingShimmer();
          }

          if (post.posts.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: post.posts.length + (post.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == post.posts.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final postModel = post.posts[index];
                return PostCard(
                  post: postModel,
                  currentUserId: auth.currentUserId ?? '',
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.article_outlined,
              size: 80,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No posts yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Follow friends or create your first post to see content here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
