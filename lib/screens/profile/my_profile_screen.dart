import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/constants.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../../utils/helpers.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final authProvider = context.read<AuthProvider>();
    final postProvider = context.read<PostProvider>();
    
    if (authProvider.currentUserId != null) {
      postProvider.loadUserPosts(authProvider.currentUserId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, PostProvider>(
      builder: (context, auth, postProvider, _) {
        final user = auth.currentUser;
        
        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: AppDimens.coverHeight,
                pinned: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => context.push(AppRoutes.settings),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CoverPhoto(
                        imageUrl: user.coverPicUrl,
                        overlay: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.5),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -40),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 46,
                                backgroundImage: user.profilePicUrl != null
                                    ? CachedNetworkImageProvider(user.profilePicUrl!)
                                    : null,
                                backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
                                child: user.profilePicUrl == null
                                    ? const Icon(
                                        Icons.person,
                                        size: 46,
                                        color: AppColors.primaryLight,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 16, bottom: 8),
                            child: OutlinedButton(
                              onPressed: () => context.push(AppRoutes.editProfile),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit, size: 18),
                                  SizedBox(width: 4),
                                  Text(AppStrings.editProfile),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.displayName,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (user.bio != null && user.bio!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                user.bio!,
                                style: const TextStyle(color: AppColors.textSecondary),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _StatItem(
                                  count: user.friends.length,
                                  label: 'Friends',
                                ),
                                const SizedBox(width: 32),
                                _StatItem(
                                  count: user.followers.length,
                                  label: 'Followers',
                                ),
                                const SizedBox(width: 32),
                                _StatItem(
                                  count: user.following.length,
                                  label: 'Following',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 32),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 80),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= postProvider.userPosts.length) {
                        return null;
                      }
                      final post = postProvider.userPosts[index];
                      if (post.images.isEmpty) return const SizedBox.shrink();
                      
                      return GestureDetector(
                        onTap: () {},
                        child: CachedNetworkImage(
                          imageUrl: post.images.first,
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                    childCount: postProvider.userPosts.length,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final int count;
  final String label;

  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          Helpers.formatCount(count),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
