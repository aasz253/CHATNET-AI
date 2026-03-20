class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? bio;
  final String? profilePicUrl;
  final String? coverPicUrl;
  final List<String> friends;
  final List<String> friendRequests;
  final List<String> followers;
  final List<String> following;
  final DateTime createdAt;
  final bool isOnline;
  final DateTime? lastSeen;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.bio,
    this.profilePicUrl,
    this.coverPicUrl,
    this.friends = const [],
    this.friendRequests = const [],
    this.followers = const [],
    this.following = const [],
    required this.createdAt,
    this.isOnline = false,
    this.lastSeen,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      bio: map['bio'],
      profilePicUrl: map['profilePicUrl'],
      coverPicUrl: map['coverPicUrl'],
      friends: List<String>.from(map['friends'] ?? []),
      friendRequests: List<String>.from(map['friendRequests'] ?? []),
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'].toString())
          : DateTime.now(),
      isOnline: map['isOnline'] ?? false,
      lastSeen: map['lastSeen'] != null
          ? DateTime.parse(map['lastSeen'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'bio': bio,
      'profilePicUrl': profilePicUrl,
      'coverPicUrl': coverPicUrl,
      'friends': friends,
      'friendRequests': friendRequests,
      'followers': followers,
      'following': following,
      'createdAt': createdAt.toIso8601String(),
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? bio,
    String? profilePicUrl,
    String? coverPicUrl,
    List<String>? friends,
    List<String>? friendRequests,
    List<String>? followers,
    List<String>? following,
    DateTime? createdAt,
    bool? isOnline,
    DateTime? lastSeen,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      coverPicUrl: coverPicUrl ?? this.coverPicUrl,
      friends: friends ?? this.friends,
      friendRequests: friendRequests ?? this.friendRequests,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      createdAt: createdAt ?? this.createdAt,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  bool get isFriend => friends.isNotEmpty;
  bool get hasPendingRequest => friendRequests.isNotEmpty;
}
