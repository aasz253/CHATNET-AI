import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/other_profile_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/chat/conversation_screen.dart';
import '../screens/chat/create_group_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/friends/friends_screen.dart';
import '../screens/friends/friend_requests_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/home/create_post_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String resetPassword = '/reset-password';
  static const String home = '/home';
  static const String createPost = '/create-post';
  static const String editProfile = '/edit-profile';
  static const String otherProfile = '/user/:userId';
  static const String chat = '/chat';
  static const String conversation = '/chat/:conversationId';
  static const String createGroup = '/create-group';
  static const String settings = '/settings';
  static const String friends = '/friends';
  static const String friendRequests = '/friend-requests';
  static const String notifications = '/notifications';

  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(
        path: splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: signup,
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: resetPassword,
        name: 'resetPassword',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: createPost,
        name: 'createPost',
        builder: (context, state) => const CreatePostScreen(),
      ),
      GoRoute(
        path: editProfile,
        name: 'editProfile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: otherProfile,
        name: 'otherProfile',
        builder: (context, state) {
          final userId = state.pathParameters['userId']!;
          return OtherProfileScreen(userId: userId);
        },
      ),
      GoRoute(
        path: chat,
        name: 'chat',
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: conversation,
        name: 'conversation',
        builder: (context, state) {
          final conversationId = state.pathParameters['conversationId']!;
          return ConversationScreen(conversationId: conversationId);
        },
      ),
      GoRoute(
        path: createGroup,
        name: 'createGroup',
        builder: (context, state) => const CreateGroupScreen(),
      ),
      GoRoute(
        path: settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: friends,
        name: 'friends',
        builder: (context, state) => const FriendsScreen(),
      ),
      GoRoute(
        path: friendRequests,
        name: 'friendRequests',
        builder: (context, state) => const FriendRequestsScreen(),
      ),
      GoRoute(
        path: notifications,
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}
