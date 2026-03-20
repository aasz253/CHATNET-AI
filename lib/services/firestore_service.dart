import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../models/message_model.dart';
import '../models/conversation_model.dart';
import '../models/notification_model.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const _uuid = Uuid();

  static const String usersCollection = 'users';
  static const String postsCollection = 'posts';
  static const String conversationsCollection = 'conversations';
  static const String messagesCollection = 'messages';
  static const String notificationsCollection = 'notifications';

  // User Methods
  static Future<void> createUser(UserModel user) async {
    await _db.collection(usersCollection).doc(user.uid).set(user.toMap());
  }

  static Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection(usersCollection).doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  static Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection(usersCollection).doc(uid).update(data);
  }

  static Future<void> deleteUser(String uid) async {
    await _db.collection(usersCollection).doc(uid).delete();
  }

  static Stream<UserModel?> userStream(String uid) {
    return _db
        .collection(usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromMap(doc.data()!) : null);
  }

  static Future<List<UserModel>> searchUsers(String query) async {
    final snapshot = await _db
        .collection(usersCollection)
        .where('displayName', isGreaterThanOrEqualTo: query)
        .where('displayName', isLessThanOrEqualTo: '$query\uf8ff')
        .limit(20)
        .get();
    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data()!)).toList();
  }

  static Future<List<UserModel>> getUsers(List<String> uids) async {
    final futures = uids.map((uid) => getUser(uid));
    final users = await Future.wait(futures);
    return users.whereType<UserModel>().toList();
  }

  static Future<List<UserModel>> getFriendSuggestions(String currentUserId, List<String> friendIds) async {
    final snapshot = await _db
        .collection(usersCollection)
        .where('uid', whereNotIn: [...friendIds, currentUserId])
        .limit(10)
        .get();
    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data()!)).toList();
  }

  // Post Methods
  static Future<String> createPost(PostModel post) async {
    final id = _uuid.v4();
    final newPost = post.copyWith(id: id);
    await _db.collection(postsCollection).doc(id).set(newPost.toMap());
    return id;
  }

  static Future<PostModel?> getPost(String postId) async {
    final doc = await _db.collection(postsCollection).doc(postId).get();
    if (doc.exists) {
      return PostModel.fromMap(doc.data()!);
    }
    return null;
  }

  static Future<void> updatePost(String postId, Map<String, dynamic> data) async {
    await _db.collection(postsCollection).doc(postId).update(data);
  }

  static Future<void> deletePost(String postId) async {
    await _db.collection(postsCollection).doc(postId).delete();
  }

  static Stream<List<PostModel>> getFeedStream(List<String> friendIds) {
    return _db
        .collection(postsCollection)
        .where('authorId', whereIn: friendIds.isEmpty ? ['__none__'] : friendIds)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PostModel.fromMap(doc.data()!)).toList());
  }

  static Future<List<PostModel>> getUserPosts(String userId, {int limit = 20, String? lastPostId}) async {
    Query query = _db
        .collection(postsCollection)
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (lastPostId != null) {
      final lastPost = await getPost(lastPostId);
      if (lastPost != null) {
        query = query.startAfter([lastPost.createdAt]);
      }
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => PostModel.fromMap(doc.data() as Map<String, dynamic>)).toList();

  }

  static Future<void> likePost(String postId, String userId) async {
    await _db.collection(postsCollection).doc(postId).update({
      'likes': FieldValue.arrayUnion([userId]),
    });
  }

  static Future<void> unlikePost(String postId, String userId) async {
    await _db.collection(postsCollection).doc(postId).update({
      'likes': FieldValue.arrayRemove([userId]),
    });
  }

  static Future<void> addReaction(String postId, String reactionType, String userId) async {
    await _db.collection(postsCollection).doc(postId).update({
      'reactions.$reactionType': FieldValue.increment(1),
    });
  }

  static Future<void> removeReaction(String postId, String reactionType, String userId) async {
    await _db.collection(postsCollection).doc(postId).update({
      'reactions.$reactionType': FieldValue.increment(-1),
    });
  }

  // Friend Methods
  static Future<void> sendFriendRequest(String fromUid, String toUid) async {
    await _db.collection(usersCollection).doc(toUid).update({
      'friendRequests': FieldValue.arrayUnion([fromUid]),
    });
  }

  static Future<void> cancelFriendRequest(String fromUid, String toUid) async {
    await _db.collection(usersCollection).doc(toUid).update({
      'friendRequests': FieldValue.arrayRemove([fromUid]),
    });
  }

  static Future<void> acceptFriendRequest(String fromUid, String toUid) async {
    final batch = _db.batch();
    
    batch.update(_db.collection(usersCollection).doc(toUid), {
      'friends': FieldValue.arrayUnion([fromUid]),
      'friendRequests': FieldValue.arrayRemove([fromUid]),
    });
    
    batch.update(_db.collection(usersCollection).doc(fromUid), {
      'friends': FieldValue.arrayUnion([toUid]),
    });
    
    await batch.commit();
  }

  static Future<void> rejectFriendRequest(String fromUid, String toUid) async {
    await _db.collection(usersCollection).doc(toUid).update({
      'friendRequests': FieldValue.arrayRemove([fromUid]),
    });
  }

  static Future<void> unfriend(String uid1, String uid2) async {
    final batch = _db.batch();
    
    batch.update(_db.collection(usersCollection).doc(uid1), {
      'friends': FieldValue.arrayRemove([uid2]),
    });
    
    batch.update(_db.collection(usersCollection).doc(uid2), {
      'friends': FieldValue.arrayRemove([uid1]),
    });
    
    await batch.commit();
  }

  static Future<void> followUser(String fromUid, String toUid) async {
    final batch = _db.batch();
    
    batch.update(_db.collection(usersCollection).doc(toUid), {
      'followers': FieldValue.arrayUnion([fromUid]),
    });
    
    batch.update(_db.collection(usersCollection).doc(fromUid), {
      'following': FieldValue.arrayUnion([toUid]),
    });
    
    await batch.commit();
  }

  static Future<void> unfollowUser(String fromUid, String toUid) async {
    final batch = _db.batch();
    
    batch.update(_db.collection(usersCollection).doc(toUid), {
      'followers': FieldValue.arrayRemove([fromUid]),
    });
    
    batch.update(_db.collection(usersCollection).doc(fromUid), {
      'following': FieldValue.arrayRemove([toUid]),
    });
    
    await batch.commit();
  }

  // Conversation Methods
  static Future<String> createConversation(ConversationModel conversation) async {
    final id = _uuid.v4();
    final newConv = conversation.copyWith(id: id);
    await _db.collection(conversationsCollection).doc(id).set(newConv.toMap());
    return id;
  }

  static Future<ConversationModel?> getConversation(String conversationId) async {
    final doc = await _db.collection(conversationsCollection).doc(conversationId).get();
    if (doc.exists) {
      return ConversationModel.fromMap(doc.data()!);
    }
    return null;
  }

  static Stream<List<ConversationModel>> getConversationsStream(String userId) {
    return _db
        .collection(conversationsCollection)
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ConversationModel.fromMap(doc.data()!))
            .toList());
  }

  static Future<ConversationModel?> getOrCreateConversation(
    List<String> participants,
    bool isGroup,
    String? groupName,
    String? groupPic,
  ) async {
    if (!isGroup && participants.length == 2) {
      final snapshot = await _db
          .collection(conversationsCollection)
          .where('participants', isEqualTo: participants)
          .where('isGroup', isEqualTo: false)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        return ConversationModel.fromMap(snapshot.docs.first.data()!);
      }
    }

    final conversation = ConversationModel(
      id: '',
      participants: participants,
      isGroup: isGroup,
      groupName: groupName,
      groupPic: groupPic,
    );
    
    final id = await createConversation(conversation);
    return conversation.copyWith(id: id);
  }

  // Message Methods
  static Future<String> sendMessage(MessageModel message) async {
    final id = _uuid.v4();
    final newMessage = message.copyWith(id: id);
    await _db.collection(messagesCollection).doc(id).set(newMessage.toMap());
    
    await _db.collection(conversationsCollection).doc(message.conversationId).update({
      'lastMessage': message.content,
      'lastMessageTime': message.createdAt.toIso8601String(),
      'lastMessageSender': message.senderId,
    });
    
    return id;
  }

  static Stream<List<MessageModel>> getMessagesStream(String conversationId) {
    return _db
        .collection(messagesCollection)
        .where('conversationId', isEqualTo: conversationId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data()!))
            .toList());
  }

  static Future<void> markMessagesAsRead(String conversationId, String userId) async {
    final snapshot = await _db
        .collection(messagesCollection)
        .where('conversationId', isEqualTo: conversationId)
        .where('isRead', isEqualTo: false)
        .where('senderId', isNotEqualTo: userId)
        .get();
    
    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // Notification Methods
  static Future<String> createNotification(NotificationModel notification) async {
    final id = _uuid.v4();
    final newNotif = notification.copyWith(id: id);
    await _db.collection(notificationsCollection).doc(id).set(newNotif.toMap());
    return id;
  }

  static Stream<List<NotificationModel>> getNotificationsStream(String userId) {
    return _db
        .collection(notificationsCollection)
        .where('fromUserId', isNotEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromMap(doc.data()!))
            .toList());
  }

  static Future<void> markNotificationAsRead(String notificationId) async {
    await _db.collection(notificationsCollection).doc(notificationId).update({
      'isRead': true,
    });
  }

  static Future<void> markAllNotificationsAsRead(String userId) async {
    final snapshot = await _db
        .collection(notificationsCollection)
        .where('isRead', isEqualTo: false)
        .get();
    
    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
