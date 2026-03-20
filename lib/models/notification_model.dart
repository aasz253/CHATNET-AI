enum NotificationType {
  friendRequest,
  friendAccept,
  like,
  comment,
  share,
  message,
}

class NotificationModel {
  final String id;
  final NotificationType type;
  final String fromUserId;
  final String fromUserName;
  final String? fromUserPic;
  final String? postId;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.type,
    required this.fromUserId,
    required this.fromUserName,
    this.fromUserPic,
    this.postId,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      type: _parseType(map['type']),
      fromUserId: map['fromUserId'] ?? '',
      fromUserName: map['fromUserName'] ?? '',
      fromUserPic: map['fromUserPic'],
      postId: map['postId'],
      isRead: map['isRead'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'].toString())
          : DateTime.now(),
    );
  }

  static NotificationType _parseType(String? type) {
    switch (type) {
      case 'friendRequest':
        return NotificationType.friendRequest;
      case 'friendAccept':
        return NotificationType.friendAccept;
      case 'like':
        return NotificationType.like;
      case 'comment':
        return NotificationType.comment;
      case 'share':
        return NotificationType.share;
      case 'message':
        return NotificationType.message;
      default:
        return NotificationType.message;
    }
  }

  Map<String, dynamic> toMap() {
    String typeStr;
    switch (type) {
      case NotificationType.friendRequest:
        typeStr = 'friendRequest';
        break;
      case NotificationType.friendAccept:
        typeStr = 'friendAccept';
        break;
      case NotificationType.like:
        typeStr = 'like';
        break;
      case NotificationType.comment:
        typeStr = 'comment';
        break;
      case NotificationType.share:
        typeStr = 'share';
        break;
      case NotificationType.message:
        typeStr = 'message';
        break;
    }
    return {
      'id': id,
      'type': typeStr,
      'fromUserId': fromUserId,
      'fromUserName': fromUserName,
      'fromUserPic': fromUserPic,
      'postId': postId,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  NotificationModel copyWith({
    String? id,
    NotificationType? type,
    String? fromUserId,
    String? fromUserName,
    String? fromUserPic,
    String? postId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      fromUserId: fromUserId ?? this.fromUserId,
      fromUserName: fromUserName ?? this.fromUserName,
      fromUserPic: fromUserPic ?? this.fromUserPic,
      postId: postId ?? this.postId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String getMessage() {
    switch (type) {
      case NotificationType.friendRequest:
        return 'sent you a friend request';
      case NotificationType.friendAccept:
        return 'accepted your friend request';
      case NotificationType.like:
        return 'liked your post';
      case NotificationType.comment:
        return 'commented on your post';
      case NotificationType.share:
        return 'shared your post';
      case NotificationType.message:
        return 'sent you a message';
    }
  }

  String getIcon() {
    switch (type) {
      case NotificationType.friendRequest:
        return 'person_add';
      case NotificationType.friendAccept:
        return 'person_add_done';
      case NotificationType.like:
        return 'thumb_up';
      case NotificationType.comment:
        return 'comment';
      case NotificationType.share:
        return 'share';
      case NotificationType.message:
        return 'message';
    }
  }
}
