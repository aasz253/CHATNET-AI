import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common/common_widgets.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() => _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen> {
  List<dynamic> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;
    
    if (user != null) {
      setState(() {
        _requests = user.friendRequests;
      });
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_requests.isEmpty) {
      return const EmptyState(
        icon: Icons.person_add_disabled_outlined,
        title: 'No friend requests',
        subtitle: 'When someone sends you a friend request, it will appear here',
      );
    }

    return FutureBuilder(
      future: FirestoreService.getUsers(_requests.cast<String>()),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final users = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return _RequestTile(
              user: user,
              onAccept: () => _acceptRequest(user.uid),
              onReject: () => _rejectRequest(user.uid),
            );
          },
        );
      },
    );
  }

  Future<void> _acceptRequest(String fromUid) async {
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    
    await userProvider.acceptFriendRequest(fromUid, authProvider.currentUserId!);
    await _loadRequests();
  }

  Future<void> _rejectRequest(String fromUid) async {
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    
    await userProvider.rejectFriendRequest(fromUid, authProvider.currentUserId!);
    await _loadRequests();
  }
}

class _RequestTile extends StatelessWidget {
  final dynamic user;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _RequestTile({
    required this.user,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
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
      subtitle: const Text('Wants to be your friend'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: onAccept,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text(AppStrings.accept, style: TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onReject,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text(AppStrings.reject, style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
