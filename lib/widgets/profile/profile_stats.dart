import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../utils/helpers.dart';

class ProfileStats extends StatelessWidget {
  final int postsCount;
  final int friendsCount;
  final int followersCount;
  final int followingCount;
  final VoidCallback? onFriendsTap;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onFollowingTap;

  const ProfileStats({
    super.key,
    required this.postsCount,
    required this.friendsCount,
    required this.followersCount,
    required this.followingCount,
    this.onFriendsTap,
    this.onFollowersTap,
    this.onFollowingTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _StatItem(
          label: AppStrings.posts,
          value: Helpers.formatCount(postsCount),
        ),
        _Divider(),
        _StatItem(
          label: AppStrings.friends,
          value: Helpers.formatCount(friendsCount),
          onTap: onFriendsTap,
        ),
        _Divider(),
        _StatItem(
          label: AppStrings.followers,
          value: Helpers.formatCount(followersCount),
          onTap: onFollowersTap,
        ),
        _Divider(),
        _StatItem(
          label: AppStrings.following,
          value: Helpers.formatCount(followingCount),
          onTap: onFollowingTap,
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _StatItem({
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      color: AppColors.divider,
    );
  }
}
