class ConversationModel {
  final String id;
  final List<String> participants;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final String? lastMessageSender;
  final Map<String, int> unreadCount;
  final String? groupName;
  final String? groupPic;
  final bool isGroup;

  ConversationModel({
    required this.id,
    required this.participants,
    this.lastMessage,
    this.lastMessageTime,
    this.lastMessageSender,
    this.unreadCount = const {},
    this.groupName,
    this.groupPic,
    this.isGroup = false,
  });

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    return ConversationModel(
      id: map['id'] ?? '',
      participants: List<String>.from(map['participants'] ?? []),
      lastMessage: map['lastMessage'],
      lastMessageTime: map['lastMessageTime'] != null
          ? DateTime.parse(map['lastMessageTime'].toString())
          : null,
      lastMessageSender: map['lastMessageSender'],
      unreadCount: Map<String, int>.from(map['unreadCount'] ?? {}),
      groupName: map['groupName'],
      groupPic: map['groupPic'],
      isGroup: map['isGroup'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'lastMessageSender': lastMessageSender,
      'unreadCount': unreadCount,
      'groupName': groupName,
      'groupPic': groupPic,
      'isGroup': isGroup,
    };
  }

  ConversationModel copyWith({
    String? id,
    List<String>? participants,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? lastMessageSender,
    Map<String, int>? unreadCount,
    String? groupName,
    String? groupPic,
    bool? isGroup,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageSender: lastMessageSender ?? this.lastMessageSender,
      unreadCount: unreadCount ?? this.unreadCount,
      groupName: groupName ?? this.groupName,
      groupPic: groupPic ?? this.groupPic,
      isGroup: isGroup ?? this.isGroup,
    );
  }

  int getUnreadCount(String userId) => unreadCount[userId] ?? 0;
}
