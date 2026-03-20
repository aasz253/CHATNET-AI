# ChatNet - Social Media App Specification

## 1. Project Overview

**Project Name:** ChatNet  
**Project Type:** Flutter Mobile Application (iOS & Android)  
**Core Functionality:** A social media platform with user authentication, news feed, real-time messaging, friend system, and notifications - similar to Facebook but with a custom modern design.

## 2. Technology Stack & Choices

### Framework & Language
- **Framework:** Flutter 3.x (latest stable)
- **Language:** Dart 3.x
- **Minimum SDK:** Android 21 (Lollipop) / iOS 12.0

### Key Libraries/Dependencies
| Package | Version | Purpose |
|---------|---------|---------|
| firebase_core | ^3.0.0 | Firebase initialization |
| firebase_auth | ^5.0.0 | User authentication |
| cloud_firestore | ^5.0.0 | NoSQL database |
| firebase_storage | ^12.0.0 | File storage backup |
| firebase_messaging | ^15.0.0 | Push notifications |
| cloudinary | ^1.4.0 | Image/video upload & optimization |
| provider | ^6.1.0 | State management |
| google_sign_in | ^6.2.0 | Google OAuth login |
| image_picker | ^1.0.0 | Media selection |
| cached_network_image | ^3.3.0 | Image caching |
| flutter_svg | ^2.0.0 | SVG support |
| timeago | ^3.6.0 | Human-readable timestamps |
| uuid | ^4.3.0 | Unique ID generation |
| intl | ^0.19.0 | Internationalization |
| shared_preferences | ^2.2.0 | Local storage |
| flutter_local_notifications | ^17.0.0 | Local notifications |
| video_player | ^2.8.0 | Video playback |
| chewie | ^1.7.0 | Video player UI |
| shimmer | ^3.0.0 | Loading placeholders |
| connectivity_plus | ^6.0.0 | Network status |
| permission_handler | ^11.3.0 | Runtime permissions |

### State Management
- **Primary:** Provider with ChangeNotifier
- **Pattern:** Service-based repositories with providers for UI state

### Architecture Pattern
- **Clean Architecture** with 3 layers:
  - **Presentation Layer:** Screens, Widgets, Providers
  - **Domain Layer:** Models, Business Logic
  - **Data Layer:** Services, Repositories, Firebase Firestore

## 3. Feature List

### Phase 1: Authentication & User Profiles
- [x] Splash screen with animated logo
- [x] Email/password login
- [x] Google sign-in authentication
- [x] Email signup with profile picture
- [x] Password reset via email
- [x] User profile with cover photo
- [x] Edit profile (name, bio, avatar, cover)
- [x] Settings page (dark mode, notifications, logout)

### Phase 2: Posts & Feed
- [x] News feed with posts from friends
- [x] Create post (text, images, videos)
- [x] Privacy selector (Public/Friends/Only Me)
- [x] Like/unlike posts
- [x] Comment on posts
- [x] Share posts
- [x] Pull-to-refresh
- [x] Infinite scroll pagination
- [x] Post reactions (like, love, haha, wow, sad, angry)

### Phase 3: Chat System
- [x] Conversation list
- [x] Real-time messaging
- [x] Text messages with bubbles
- [x] Image sharing in chat
- [x] Typing indicators
- [x] Online/offline status
- [x] Read receipts
- [x] Group chat support

### Phase 4: Friend System
- [x] Friend suggestions
- [x] Send friend requests
- [x] Accept/reject requests
- [x] Search users
- [x] Friends list
- [x] Follow/unfollow

### Phase 5: Notifications
- [x] Push notifications (FCM)
- [x] In-app notification center
- [x] Notification types: friend requests, likes, comments, messages

## 4. UI/UX Design Direction

### Overall Visual Style
- Modern, clean design with rounded corners throughout
- Card-based layouts for posts and messages
- Smooth animations and transitions
- Material Design 3 principles with custom styling

### Color Scheme
| Color | Hex | Usage |
|-------|-----|-------|
| Primary | #1E3A5F | App bar, buttons, accents |
| Primary Dark | #0D2137 | Dark mode primary |
| Secondary | #FF6B6B | Accent, highlights, FAB |
| Secondary Dark | #E05555 | Dark mode accent |
| Background Light | #F5F7FA | Light mode background |
| Background Dark | #121212 | Dark mode background |
| Surface Light | #FFFFFF | Cards, dialogs |
| Surface Dark | #1E1E1E | Dark mode surfaces |
| Text Primary Light | #1A1A2E | Main text |
| Text Primary Dark | #FFFFFF | Dark mode text |
| Text Secondary | #6B7280 | Subtitles, hints |
| Success | #10B981 | Online status, success |
| Error | #EF4444 | Errors, delete actions |

### Layout Approach
- **Bottom Navigation:** 5 tabs (Feed, Friends, Create, Notifications, Profile)
- **Navigation:** GoRouter for declarative routing
- **Responsive:** Adaptive layouts for phones and tablets

### Custom UI Elements
- Rounded corners: 16dp for cards, 24dp for buttons
- Custom chat bubbles with tail design
- Profile avatars with online indicator
- Cover photo with gradient overlay
- Shimmer loading placeholders
- Custom dark/light theme toggle

## 5. Data Models

### User
```
- uid: String
- email: String
- displayName: String
- bio: String
- profilePicUrl: String
- coverPicUrl: String
- friends: List<String>
- friendRequests: List<String>
- followers: List<String>
- following: List<String>
- createdAt: DateTime
- isOnline: bool
- lastSeen: DateTime
```

### Post
```
- id: String
- authorId: String
- authorName: String
- authorPic: String
- content: String
- images: List<String>
- videoUrl: String
- privacy: String (public/friends/me)
- likes: List<String>
- reactions: Map<String, int>
- commentsCount: int
- sharesCount: int
- createdAt: DateTime
```

### Message
```
- id: String
- conversationId: String
- senderId: String
- content: String
- imageUrl: String
- isRead: bool
- createdAt: DateTime
```

### Conversation
```
- id: String
- participants: List<String>
- lastMessage: String
- lastMessageTime: DateTime
- lastMessageSender: String
- unreadCount: Map<String, int>
```

### Notification
```
- id: String
- type: String (friend_request/like/comment/message)
- fromUserId: String
- fromUserName: String
- fromUserPic: String
- postId: String
- isRead: bool
- createdAt: DateTime
```

## 6. Firebase & Cloudinary Setup

### Firebase Services
1. **Firebase Auth:** Email/password, Google OAuth
2. **Cloud Firestore:** All database operations
3. **Firebase Storage:** Backup storage
4. **Firebase Cloud Messaging:** Push notifications

### Cloudinary Configuration
- Cloud Name: Configurable via environment
- Upload Presets: avatar, post_image, chat_image
- Transformations: thumbnail, medium, large

## 7. File Structure

```
lib/
├── main.dart
├── app.dart
├── config/
│   ├── routes.dart
│   ├── theme.dart
│   └── constants.dart
├── models/
│   ├── user_model.dart
│   ├── post_model.dart
│   ├── message_model.dart
│   ├── conversation_model.dart
│   └── notification_model.dart
├── services/
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   ├── cloudinary_service.dart
│   ├── notification_service.dart
│   └── storage_service.dart
├── providers/
│   ├── auth_provider.dart
│   ├── user_provider.dart
│   ├── post_provider.dart
│   ├── chat_provider.dart
│   ├── notification_provider.dart
│   └── theme_provider.dart
├── screens/
│   ├── splash/
│   ├── auth/
│   ├── home/
│   ├── profile/
│   ├── chat/
│   └── settings/
├── widgets/
│   ├── common/
│   ├── post/
│   ├── chat/
│   └── profile/
└── utils/
    ├── helpers.dart
    ├── validators.dart
    └── extensions.dart
```
