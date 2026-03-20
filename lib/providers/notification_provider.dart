import 'dart:async';
import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/firestore_service.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  int _unreadCount = 0;
  StreamSubscription? _notificationsSubscription;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _unreadCount;

  void initNotificationsStream(String userId) {
    _notificationsSubscription?.cancel();
    _notificationsSubscription = FirestoreService.getNotificationsStream(userId).listen(
      (notifs) {
        _notifications = notifs;
        _unreadCount = notifs.where((n) => !n.isRead).length;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Error loading notifications: $e');
      },
    );
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await FirestoreService.markNotificationAsRead(notificationId);
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        _unreadCount = _notifications.where((n) => !n.isRead).length;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<void> markAllAsRead(String userId) async {
    try {
      await FirestoreService.markAllNotificationsAsRead(userId);
      _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
    }
  }

  Future<void> createNotification({
    required NotificationType type,
    required String fromUserId,
    required String fromUserName,
    String? fromUserPic,
    String? postId,
  }) async {
    try {
      final notification = NotificationModel(
        id: '',
        type: type,
        fromUserId: fromUserId,
        fromUserName: fromUserName,
        fromUserPic: fromUserPic,
        postId: postId,
        createdAt: DateTime.now(),
      );

      await FirestoreService.createNotification(notification);
    } catch (e) {
      debugPrint('Error creating notification: $e');
    }
  }

  @override
  void dispose() {
    _notificationsSubscription?.cancel();
    super.dispose();
  }
}
