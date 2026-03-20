import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../models/conversation_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class ChatProvider extends ChangeNotifier {
  List<ConversationModel> _conversations = [];
  Map<String, List<MessageModel>> _messages = {};
  Map<String, UserModel> _users = {};
  bool _isLoading = false;
  bool _isLoadingMessages = false;
  String? _typingConversationId;
  StreamSubscription? _conversationsSubscription;
  Map<String, StreamSubscription?> _messageSubscriptions = {};

  List<ConversationModel> get conversations => _conversations;
  bool get isLoading => _isLoading;
  bool get isLoadingMessages => _isLoadingMessages;
  String? get typingConversationId => _typingConversationId;

  List<MessageModel> getMessages(String conversationId) => _messages[conversationId] ?? [];
  UserModel? getUser(String uid) => _users[uid];

  void initConversationsStream(String userId) {
    _conversationsSubscription?.cancel();
    _conversationsSubscription = FirestoreService.getConversationsStream(userId).listen(
      (convs) {
        _conversations = convs;
        _loadConversationUsers(convs, userId);
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Error loading conversations: $e');
      },
    );
  }

  Future<void> _loadConversationUsers(List<ConversationModel> conversations, String currentUserId) async {
    final userIds = <String>{};
    for (final conv in conversations) {
      for (final uid in conv.participants) {
        if (uid != currentUserId) {
          userIds.add(uid);
        }
      }
    }
    
    for (final uid in userIds) {
      if (!_users.containsKey(uid)) {
        final user = await FirestoreService.getUser(uid);
        if (user != null) {
          _users[uid] = user;
        }
      }
    }
    notifyListeners();
  }

  Future<void> loadMessages(String conversationId, String userId) async {
    _isLoadingMessages = true;
    notifyListeners();

    _messageSubscriptions[conversationId]?.cancel();
    _messageSubscriptions[conversationId] = FirestoreService.getMessagesStream(conversationId).listen(
      (msgs) {
        _messages[conversationId] = msgs;
        FirestoreService.markMessagesAsRead(conversationId, userId);
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Error loading messages: $e');
      },
    );

    _isLoadingMessages = false;
    notifyListeners();
  }

  void setTyping(String conversationId, bool isTyping) {
    _typingConversationId = isTyping ? conversationId : null;
    notifyListeners();
  }

  Future<String?> sendMessage({
    required String conversationId,
    required String senderId,
    required String content,
    String? imageUrl,
    MessageType type = MessageType.text,
  }) async {
    try {
      final message = MessageModel(
        id: '',
        conversationId: conversationId,
        senderId: senderId,
        content: content,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
        type: type,
      );

      final messageId = await FirestoreService.sendMessage(message);
      return messageId;
    } catch (e) {
      debugPrint('Error sending message: $e');
      return null;
    }
  }

  Future<String?> sendImageMessage({
    required String conversationId,
    required String senderId,
    required File imageFile,
  }) async {
    try {
      final imageUrl = await StorageService.uploadChatImage(imageFile, DateTime.now().millisecondsSinceEpoch.toString());
      if (imageUrl == null) return null;

      return await sendMessage(
        conversationId: conversationId,
        senderId: senderId,
        content: '',
        imageUrl: imageUrl,
        type: MessageType.image,
      );
    } catch (e) {
      debugPrint('Error sending image: $e');
      return null;
    }
  }

  Future<ConversationModel?> getOrCreateConversation(
    String currentUserId,
    String otherUserId,
  ) async {
    try {
      return await FirestoreService.getOrCreateConversation(
        [currentUserId, otherUserId],
        false,
        null,
        null,
      );
    } catch (e) {
      debugPrint('Error getting conversation: $e');
      return null;
    }
  }

  Future<ConversationModel?> createGroupConversation(
    String currentUserId,
    List<String> participantIds,
    String groupName,
    String? groupPic,
  ) async {
    try {
      final participants = [currentUserId, ...participantIds];
      return await FirestoreService.getOrCreateConversation(
        participants,
        true,
        groupName,
        groupPic,
      );
    } catch (e) {
      debugPrint('Error creating group: $e');
      return null;
    }
  }

  Future<void> loadUser(String uid) async {
    if (!_users.containsKey(uid)) {
      final user = await FirestoreService.getUser(uid);
      if (user != null) {
        _users[uid] = user;
        notifyListeners();
      }
    }
  }

  void clearMessages(String conversationId) {
    _messageSubscriptions[conversationId]?.cancel();
    _messages.remove(conversationId);
    notifyListeners();
  }

  @override
  void dispose() {
    _conversationsSubscription?.cancel();
    for (final sub in _messageSubscriptions.values) {
      sub?.cancel();
    }
    super.dispose();
  }
}
