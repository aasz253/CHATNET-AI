import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primaryLight = Color(0xFF1E3A5F);
  static const Color primaryDark = Color(0xFF0D2137);
  
  // Secondary/Accent Colors
  static const Color secondaryLight = Color(0xFFFF6B6B);
  static const Color secondaryDark = Color(0xFFE05555);
  
  // Background Colors
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF121212);
  
  // Surface Colors
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  
  // Text Colors
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  
  // Other Colors
  static const Color divider = Color(0xFFE5E7EB);
  static const Color dividerDark = Color(0xFF374151);
  static const Color shimmerBase = Color(0xFFE5E7EB);
  static const Color shimmerHighlight = Color(0xFFF9FAFB);
  
  // Chat Colors
  static const Color senderBubble = Color(0xFF1E3A5F);
  static const Color receiverBubble = Color(0xFFE5E7EB);
  static const Color senderBubbleDark = Color(0xFF2D4A6F);
  static const Color receiverBubbleDark = Color(0xFF374151);
  
  // Online Status
  static const Color online = Color(0xFF10B981);
  static const Color offline = Color(0xFF9CA3AF);
  
  // Reaction Colors
  static const Color likeColor = Color(0xFF3B82F6);
  static const Color loveColor = Color(0xFFEF4444);
  static const Color hahaColor = Color(0xFFF59E0B);
  static const Color wowColor = Color(0xFFF59E0B);
  static const Color sadColor = Color(0xFF8B5CF6);
  static const Color angryColor = Color(0xFFEF4444);
}

class AppDimens {
  AppDimens._();
  
  // Padding & Margin
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  
  // Border Radius
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusCircle = 100.0;
  
  // Icon Sizes
  static const double iconXS = 16.0;
  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;
  
  // Avatar Sizes
  static const double avatarS = 32.0;
  static const double avatarM = 40.0;
  static const double avatarL = 56.0;
  static const double avatarXL = 80.0;
  static const double avatarXXL = 120.0;
  
  // Cover Photo Height
  static const double coverHeight = 200.0;
  static const double coverHeightSmall = 120.0;
  
  // Button Heights
  static const double buttonHeight = 48.0;
  static const double buttonHeightSmall = 36.0;
  
  // Card Elevation
  static const double elevationS = 2.0;
  static const double elevationM = 4.0;
  static const double elevationL = 8.0;
}

class AppStrings {
  AppStrings._();
  
  static const String appName = 'ChatNet';
  static const String appTagline = 'Connect with friends';
  
  // Auth
  static const String login = 'Login';
  static const String signup = 'Sign Up';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String resetPassword = 'Reset Password';
  static const String noAccount = "Don't have an account?";
  static const String haveAccount = 'Already have an account?';
  static const String orContinueWith = 'Or continue with';
  static const String googleSignIn = 'Google';
  
  // Navigation
  static const String feed = 'Feed';
  static const String friends = 'Friends';
  static const String createPost = 'Create';
  static const String notifications = 'Notifications';
  static const String profile = 'Profile';
  
  // Post
  static const String createPostTitle = 'Create Post';
  static const String whatsOnYourMind = "What's on your mind?";
  static const String addToPost = 'Add to your post';
  static const String post = 'Post';
  static const String publicPost = 'Public';
  static const String friendsPost = 'Friends';
  static const String privatePost = 'Only Me';
  
  // Chat
  static const String messages = 'Messages';
  static const String typeMessage = 'Type a message...';
  static const String noMessages = 'No messages yet';
  static const String startConversation = 'Start a conversation';
  
  // Friends
  static const String friendRequests = 'Friend Requests';
  static const String suggestions = 'Suggestions';
  static const String allFriends = 'All Friends';
  static const String searchUsers = 'Search users...';
  static const String addFriend = 'Add Friend';
  static const String cancelRequest = 'Cancel Request';
  static const String accept = 'Accept';
  static const String reject = 'Reject';
  static const String following = 'Following';
  static const String followers = 'Followers';
  
  // Profile
  static const String editProfile = 'Edit Profile';
  static const String settings = 'Settings';
  static const String logout = 'Logout';
  static const String posts = 'Posts';
  static const String bio = 'Bio';
  
  // Common
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String done = 'Done';
  static const String error = 'Error';
  static const String success = 'Success';
  static const String loading = 'Loading...';
  static const String retry = 'Retry';
  static const String seeAll = 'See all';
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
}
