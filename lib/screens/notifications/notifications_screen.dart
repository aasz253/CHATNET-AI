import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../models/notification_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/common/common_widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.notifications),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              if (notifProvider.unreadCount > 0) {
                return TextButton(
                  onPressed: () {
                    final authProvider = context.read<AuthProvider>();
                    notifProvider.markAllAsRead(authProvider.currentUserId!);
                  },
                  child: const Text('Mark all read'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, notifProvider, _) {
          if (notifProvider.notifications.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none,
              title: 'No notifications',
              subtitle: 'You\'re all caught up!',
            );
          }

          return ListView.builder(
            itemCount: notifProvider.notifications.length,
            itemBuilder: (context, index) {
              final notification = notifProvider.notifications[index];
              return _NotificationTile(
                notification: notification,
                onTap: () => _handleNotificationTap(context, notification),
              );
            },
          );
        },
      ),
    );
  }

  void _handleNotificationTap(BuildContext context, NotificationModel notification) {
    final notifProvider = context.read<NotificationProvider>();
    notifProvider.markAsRead(notification.id);

    switch (notification.type) {
      case NotificationType.friendRequest:
      case NotificationType.friendAccept:
        break;
      case NotificationType.like:
      case NotificationType.comment:
      case NotificationType.share:
        break;
      case NotificationType.message:
        break;
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: notification.fromUserPic != null
                ? NetworkImage(notification.fromUserPic!)
                : null,
            backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
            child: notification.fromUserPic == null
                ? Text(
                    Helpers.getInitials(notification.fromUserName),
                    style: const TextStyle(
                      color: AppColors.primaryLight,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _getNotificationColor(),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                _getNotificationIcon(),
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      title: Text(
        notification.fromUserName,
        style: TextStyle(
          fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notification.getMessage(),
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            Helpers.formatTimeAgo(notification.createdAt),
            style: const TextStyle(
              color: AppColors.textTertiary,
              fontSize: 12,
            ),
          ),
        ],
      ),
      trailing: notification.isRead
          ? null
          : Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
            ),
    );
  }

  IconData _getNotificationIcon() {
    switch (notification.type) {
      case NotificationType.friendRequest:
        return Icons.person_add;
      case NotificationType.friendAccept:
        return Icons.person_add_alt_1;
      case NotificationType.like:
        return Icons.thumb_up;
      case NotificationType.comment:
        return Icons.comment;
      case NotificationType.share:
        return Icons.share;
      case NotificationType.message:
        return Icons.message;
    }
  }

  Color _getNotificationColor() {
    switch (notification.type) {
      case NotificationType.friendRequest:
      case NotificationType.friendAccept:
        return AppColors.info;
      case NotificationType.like:
        return AppColors.likeColor;
      case NotificationType.comment:
        return AppColors.success;
      case NotificationType.share:
        return AppColors.warning;
      case NotificationType.message:
        return AppColors.secondaryLight;
    }
  }
}
