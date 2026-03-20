import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/common/common_widgets.dart';
import '../../widgets/common/loading_shimmer.dart';
import 'friend_requests_screen.dart';


class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  void _loadData() {
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    
    if (authProvider.currentUser != null) {
      userProvider.loadUser(authProvider.currentUserId!);
      userProvider.loadFriendSuggestions(authProvider.currentUserId!);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.friends),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Friends'),
            Tab(text: 'Requests'),
            Tab(text: 'Suggestions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _FriendsList(),
          const FriendRequestsScreen(),
          _SuggestionsList(),
        ],
      ),
    );
  }
}

class _FriendsList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, UserProvider>(
      builder: (context, auth, userProvider, _) {
        if (userProvider.isLoading) {
          return const UserListShimmer();
        }

        final user = auth.currentUser;
        if (user == null || user.friends.isEmpty) {
          return const EmptyState(
            icon: Icons.people_outline,
            title: 'No friends yet',
            subtitle: 'Add friends to see them here',
          );
        }

        return FutureBuilder(
          future: userProvider.getFriends(user.friends),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const UserListShimmer();
            }

            final friends = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: friends.length,
              itemBuilder: (context, index) {
                final friend = friends[index];
                return ListTile(
                  leading: UserAvatar(
                    imageUrl: friend.profilePicUrl,
                    name: friend.displayName,
                    radius: 24,
                  ),
                  title: Text(
                    friend.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    '${friend.friends.length} friends',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chat_bubble_outline),
                        onPressed: () {},
                      ),
                      PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'unfriend',
                            child: Text('Unfriend'),
                          ),
                        ],
                        onSelected: (value) async {
                          if (value == 'unfriend') {
                            final confirmed = await Helpers.showConfirmDialog(
                              context,
                              title: 'Unfriend',
                              message: 'Are you sure you want to unfriend ${friend.displayName}?',
                              confirmText: 'Unfriend',
                              isDangerous: true,
                            );
                            if (confirmed && context.mounted) {
                              await userProvider.unfriend(auth.currentUserId!, friend.uid);
                            }
                          }
                        },
                      ),
                    ],
                  ),
                  onTap: () {},
                );
              },
            );
          },
        );
      },
    );
  }
}

class _SuggestionsList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, UserProvider>(
      builder: (context, auth, userProvider, _) {
        final suggestions = userProvider.friendSuggestions;

        if (suggestions.isEmpty) {
          return const EmptyState(
            icon: Icons.person_add_outlined,
            title: 'No suggestions',
            subtitle: 'Check back later for friend suggestions',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final user = suggestions[index];
            return ListTile(
              leading: UserAvatar(
                imageUrl: user.profilePicUrl,
                name: user.displayName,
                radius: 24,
              ),
              title: Text(
                user.displayName,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                user.bio ?? 'No bio',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      await userProvider.sendFriendRequest(
                        auth.currentUserId!,
                        user.uid,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Text(AppStrings.addFriend),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
