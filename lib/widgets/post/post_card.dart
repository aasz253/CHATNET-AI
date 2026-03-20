import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/constants.dart';
import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../utils/helpers.dart';
import '../common/common_widgets.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final String currentUserId;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;

  const PostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    this.onTap,
    this.onLike,
    this.onComment,
    this.onShare,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.likes.contains(widget.currentUserId);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(0),
      ),
      elevation: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildContent(),
          if (widget.post.images.isNotEmpty) _buildImages(),
          _buildActions(),
          _buildLikesAndComments(),
          const Divider(height: 1),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return ListTile(
      leading: UserAvatar(
        imageUrl: widget.post.authorPic,
        name: widget.post.authorName,
        radius: 20,
      ),
      title: Text(
        widget.post.authorName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Row(
        children: [
          Text(
            Helpers.formatTimeAgo(widget.post.createdAt),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          if (widget.post.privacy != PostPrivacy.public_) ...[
            const Text(' · ', style: TextStyle(color: AppColors.textSecondary)),
            Icon(
              widget.post.privacy == PostPrivacy.friends
                  ? Icons.people
                  : Icons.lock,
              size: 14,
              color: AppColors.textSecondary,
            ),
          ],
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.more_horiz),
        onPressed: _showOptions,
      ),
    );
  }

  Widget _buildContent() {
    if (widget.post.content.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        widget.post.content,
        style: const TextStyle(fontSize: 15),
      ),
    );
  }

  Widget _buildImages() {
    if (widget.post.images.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: widget.post.images.length == 1
            ? CachedNetworkImage(
                imageUrl: widget.post.images.first,
                fit: BoxFit.cover,
                height: 250,
                width: double.infinity,
              )
            : SizedBox(
                height: 200,
                child: GridView.builder(
                  scrollDirection: Axis.horizontal,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: widget.post.images.length > 4 ? 4 : widget.post.images.length,
                  itemBuilder: (context, index) {
                    if (index == 3 && widget.post.images.length > 4) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: widget.post.images[index],
                            fit: BoxFit.cover,
                          ),
                          Container(
                            color: Colors.black54,
                            child: Center(
                              child: Text(
                                '+${widget.post.images.length - 3}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                    return CachedNetworkImage(
                      imageUrl: widget.post.images[index],
                      fit: BoxFit.cover,
                    );
                  },
                ),
              ),
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: _toggleLike,
            icon: Icon(
              _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
              size: 20,
              color: _isLiked ? AppColors.primaryLight : AppColors.textSecondary,
            ),
            label: Text(
              _isLiked ? 'Liked' : 'Like',
              style: TextStyle(
                color: _isLiked ? AppColors.primaryLight : AppColors.textSecondary,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: widget.onComment,
            icon: const Icon(
              Icons.chat_bubble_outline,
              size: 20,
              color: AppColors.textSecondary,
            ),
            label: Text(
              '${widget.post.commentsCount}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton.icon(
            onPressed: widget.onShare,
            icon: const Icon(
              Icons.share_outlined,
              size: 20,
              color: AppColors.textSecondary,
            ),
            label: const Text(
              'Share',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLikesAndComments() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          if (widget.post.likes.isNotEmpty) ...[
            const Icon(Icons.thumb_up, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              Helpers.formatCount(widget.post.likes.length),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
          if (widget.post.commentsCount > 0) ...[
            const Spacer(),
            Text(
              '${Helpers.formatCount(widget.post.commentsCount)} comments',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _toggleLike() {
    final postProvider = context.read<PostProvider>();
    
    setState(() {
      _isLiked = !_isLiked;
    });

    if (_isLiked) {
      postProvider.likePost(widget.post.id, widget.currentUserId);
    } else {
      postProvider.unlikePost(widget.post.id, widget.currentUserId);
    }
  }

  void _showOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              if (widget.post.authorId == widget.currentUserId) ...[
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: AppColors.error),
                  title: const Text('Delete Post'),
                  onTap: () {
                    Navigator.pop(context);
                    _deletePost();
                  },
                ),
              ],
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: const Text('Share Post'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Copy Link'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deletePost() async {
    final confirmed = await Helpers.showConfirmDialog(
      context,
      title: 'Delete Post',
      message: 'Are you sure you want to delete this post?',
      confirmText: 'Delete',
      isDangerous: true,
    );

    if (confirmed) {
      final postProvider = context.read<PostProvider>();
      await postProvider.deletePost(widget.post.id);
    }
  }
}
