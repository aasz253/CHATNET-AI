import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../../utils/helpers.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  @override
  void initState() {
    super.initState();
    _initChat();
  }

  void _initChat() {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    
    if (authProvider.currentUserId != null) {
      chatProvider.initConversationsStream(authProvider.currentUserId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.messages),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add),
            onPressed: () => context.push('/create-group'),
          ),
        ],
      ),
      body: Consumer2<AuthProvider, ChatProvider>(
        builder: (context, auth, chatProvider, _) {
          final conversations = chatProvider.conversations;
          
          if (conversations.isEmpty) {
            return const EmptyState(
              icon: Icons.chat_bubble_outline,
              title: 'No messages yet',
              subtitle: 'Start a conversation with your friends',
            );
          }

          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final conversation = conversations[index];
              final otherUserId = conversation.participants.firstWhere(
                (id) => id != auth.currentUserId,
                orElse: () => '',
              );
              
              return _ConversationTile(
                conversation: conversation,
                otherUserId: otherUserId,
                currentUserId: auth.currentUserId!,
                onTap: () => context.push('/chat/${conversation.id}'),
              );
            },
          );
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final dynamic conversation;
  final String otherUserId;
  final String currentUserId;
  final VoidCallback onTap;

  const _ConversationTile({
    required this.conversation,
    required this.otherUserId,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.read<ChatProvider>();
    final otherUser = chatProvider.getUser(otherUserId);
    final unreadCount = conversation.getUnreadCount(currentUserId);

    return ListTile(
      onTap: onTap,
      leading: UserAvatar(
        imageUrl: conversation.isGroup ? conversation.groupPic : otherUser?.profilePicUrl,
        name: conversation.isGroup ? conversation.groupName : (otherUser?.displayName ?? 'User'),
        radius: 24,
        showOnlineIndicator: !conversation.isGroup,
        isOnline: otherUser?.isOnline ?? false,
      ),
      title: Text(
        conversation.isGroup
            ? conversation.groupName ?? 'Group'
            : (otherUser?.displayName ?? 'User'),
        style: TextStyle(
          fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        conversation.lastMessage ?? 'No messages yet',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: unreadCount > 0 ? AppColors.textPrimaryLight : AppColors.textSecondary,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (conversation.lastMessageTime != null)
            Text(
              Helpers.formatMessageTime(conversation.lastMessageTime!),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          if (unreadCount > 0) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: const BoxDecoration(
                color: AppColors.secondaryLight,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: Text(
                Helpers.formatCount(unreadCount),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
