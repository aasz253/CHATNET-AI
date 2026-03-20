enum PostPrivacy { public_, friends, onlyMe }

class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String authorPic;
  final String content;
  final List<String> images;
  final String? videoUrl;
  final PostPrivacy privacy;
  final List<String> likes;
  final Map<String, int> reactions;
  final int commentsCount;
  final int sharesCount;
  final DateTime createdAt;
  final String? location;

  PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorPic,
    required this.content,
    this.images = const [],
    this.videoUrl,
    this.privacy = PostPrivacy.public_,
    this.likes = const [],
    this.reactions = const {},
    this.commentsCount = 0,
    this.sharesCount = 0,
    required this.createdAt,
    this.location,
  });

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorPic: map['authorPic'] ?? '',
      content: map['content'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      videoUrl: map['videoUrl'],
      privacy: _parsePrivacy(map['privacy']),
      likes: List<String>.from(map['likes'] ?? []),
      reactions: Map<String, int>.from(map['reactions'] ?? {}),
      commentsCount: map['commentsCount'] ?? 0,
      sharesCount: map['sharesCount'] ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'].toString())
          : DateTime.now(),
      location: map['location'],
    );
  }

  static PostPrivacy _parsePrivacy(String? privacy) {
    switch (privacy) {
      case 'friends':
        return PostPrivacy.friends;
      case 'onlyMe':
        return PostPrivacy.onlyMe;
      default:
        return PostPrivacy.public_;
    }
  }

  Map<String, dynamic> toMap() {
    String privacyStr;
    switch (privacy) {
      case PostPrivacy.friends:
        privacyStr = 'friends';
        break;
      case PostPrivacy.onlyMe:
        privacyStr = 'onlyMe';
        break;
      default:
        privacyStr = 'public';
    }
    return {
      'id': id,
      'authorId': authorId,
      'authorName': authorName,
      'authorPic': authorPic,
      'content': content,
      'images': images,
      'videoUrl': videoUrl,
      'privacy': privacyStr,
      'likes': likes,
      'reactions': reactions,
      'commentsCount': commentsCount,
      'sharesCount': sharesCount,
      'createdAt': createdAt.toIso8601String(),
      'location': location,
    };
  }

  PostModel copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorPic,
    String? content,
    List<String>? images,
    String? videoUrl,
    PostPrivacy? privacy,
    List<String>? likes,
    Map<String, int>? reactions,
    int? commentsCount,
    int? sharesCount,
    DateTime? createdAt,
    String? location,
  }) {
    return PostModel(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorPic: authorPic ?? this.authorPic,
      content: content ?? this.content,
      images: images ?? this.images,
      videoUrl: videoUrl ?? this.videoUrl,
      privacy: privacy ?? this.privacy,
      likes: likes ?? this.likes,
      reactions: reactions ?? this.reactions,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      createdAt: createdAt ?? this.createdAt,
      location: location ?? this.location,
    );
  }

  bool isLikedBy(String userId) => likes.contains(userId);
}

enum ReactionType { like, love, haha, wow, sad, angry }

class ReactionModel {
  final ReactionType type;
  final String userId;
  final String userName;
  final DateTime createdAt;

  ReactionModel({
    required this.type,
    required this.userId,
    required this.userName,
    required this.createdAt,
  });

  factory ReactionModel.fromMap(Map<String, dynamic> map) {
    return ReactionModel(
      type: ReactionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ReactionType.like,
      ),
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'userId': userId,
      'userName': userName,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
