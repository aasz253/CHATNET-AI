import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../../utils/helpers.dart';

class OtherProfileScreen extends StatefulWidget {
  final String userId;

  const OtherProfileScreen({super.key, required this.userId});

  @override
  State<OtherProfileScreen> createState() => _OtherProfileScreenState();
}

class _OtherProfileScreenState extends State<OtherProfileScreen> {
  dynamic _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final userProvider = context.read<UserProvider>();
    await userProvider.loadUser(widget.userId);
    await userProvider.loadUser(widget.userId);
    
    final postProvider = context.read<PostProvider>();
    await postProvider.loadUserPosts(widget.userId);

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Consumer3<AuthProvider, UserProvider, PostProvider>(
      builder: (context, auth, userProvider, postProvider, _) {
        final currentUser = auth.currentUser;
        final user = userProvider.user;
        
        if (user == null) {
          return const Scaffold(
            body: ErrorState(message: 'User not found'),
          );
        }

        final isFriend = currentUser?.friends.contains(user.uid) ?? false;
        final isFollowing = currentUser?.following.contains(user.uid) ?? false;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: AppDimens.coverHeight,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: CoverPhoto(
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
                                    ? const Icon(Icons.person, size: 46, color: AppColors.primaryLight)
                                    : null,
                              ),
                            ),
                          ),
                          if (currentUser?.uid != user.uid)
                            Padding(
                              padding: const EdgeInsets.only(right: 16, bottom: 8),
                              child: Row(
                                children: [
                                  if (!isFriend)
                                    ElevatedButton(
                                      onPressed: () => _sendFriendRequest(currentUser!.uid),
                                      child: const Text(AppStrings.addFriend),
                                    )
                                  else
                                    OutlinedButton(
                                      onPressed: () => _unfriend(currentUser!.uid),
                                      child: const Text('Friends'),
                                    ),
                                  const SizedBox(width: 8),
                                  OutlinedButton.icon(
                                    onPressed: () {},
                                    icon: const Icon(Icons.chat_bubble_outline),
                                    label: const Text('Message'),
                                  ),
                                ],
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
                        return const SizedBox.shrink();
                      }
                      final post = postProvider.userPosts[index];
                      if (post.images.isEmpty) return const SizedBox.shrink();
                      
                      return CachedNetworkImage(
                        imageUrl: post.images.first,
                        fit: BoxFit.cover,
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

  Future<void> _sendFriendRequest(String fromUid) async {
    final userProvider = context.read<UserProvider>();
    final authProvider = context.read<AuthProvider>();
    
    await userProvider.sendFriendRequest(fromUid, widget.userId);
    Helpers.showSnackBar(context, 'Friend request sent');
  }

  Future<void> _unfriend(String currentUserId) async {
    final confirmed = await Helpers.showConfirmDialog(
      context,
      title: 'Unfriend',
      message: 'Are you sure you want to unfriend this user?',
      confirmText: 'Unfriend',
      isDangerous: true,
    );

    if (confirmed && mounted) {
      final userProvider = context.read<UserProvider>();
      await userProvider.unfriend(currentUserId, widget.userId);
      setState(() {});
    }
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
