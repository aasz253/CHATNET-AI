import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../services/cloudinary_service.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _contentController = TextEditingController();
  final CloudinaryService _cloudinaryService = CloudinaryService();
  final List<File> _selectedImages = [];
  PostPrivacy _selectedPrivacy = PostPrivacy.public_;
  bool _isPosting = false;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final images = await _cloudinaryService.pickMultipleImages();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((x) => File(x.path)));
      });
    }
  }

  Future<void> _takePhoto() async {
    final image = await _cloudinaryService.pickFromCamera();
    if (image != null) {
      setState(() {
        _selectedImages.add(File(image.path));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _createPost() async {
    if (_contentController.text.trim().isEmpty && _selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add some content to your post'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isPosting = true;
    });

    final authProvider = context.read<AuthProvider>();
    final postProvider = context.read<PostProvider>();
    final user = authProvider.currentUser;

    if (user == null) {
      setState(() {
        _isPosting = false;
      });
      return;
    }

    final postId = await postProvider.createPost(
      authorId: user.uid,
      authorName: user.displayName,
      authorPic: user.profilePicUrl ?? '',
      content: _contentController.text.trim(),
      images: _selectedImages.isNotEmpty ? _selectedImages : null,
      privacy: _selectedPrivacy,
      currentUserId: user.uid,
      currentUserName: user.displayName,
      currentUserPic: user.profilePicUrl ?? '',
    );

    setState(() {
      _isPosting = false;
    });

    if (postId != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post created successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text(AppStrings.createPost),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ElevatedButton(
              onPressed: _isPosting ? null : _createPost,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(80, 36),
              ),
              child: _isPosting
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(AppStrings.post),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: user?.profilePicUrl != null
                        ? NetworkImage(user!.profilePicUrl!)
                        : null,
                    backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
                    child: user?.profilePicUrl == null
                        ? const Icon(Icons.person, color: AppColors.primaryLight)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'User',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        GestureDetector(
                          onTap: _showPrivacyPicker,
                          child: Row(
                            children: [
                              Icon(
                                _getPrivacyIcon(),
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _getPrivacyText(),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              const Icon(
                                Icons.arrow_drop_down,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                minLines: 5,
                decoration: const InputDecoration(
                  hintText: AppStrings.whatsOnYourMind,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            if (_selectedImages.isNotEmpty) _buildImagePreview(),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  const Text(
                    'Add to your post',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.image, color: AppColors.success),
                    onPressed: _pickImages,
                  ),
                  IconButton(
                    icon: const Icon(Icons.camera_alt, color: AppColors.info),
                    onPressed: _takePhoto,
                  ),
                  IconButton(
                    icon: const Icon(Icons.location_on, color: AppColors.error),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _selectedImages.length,
        itemBuilder: (context, index) {
          return Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: FileImage(_selectedImages[index]),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 12,
                child: GestureDetector(
                  onTap: () => _removeImage(index),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showPrivacyPicker() {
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
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Who can see your post?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildPrivacyOption(
                PostPrivacy.public_,
                Icons.public,
                AppStrings.publicPost,
                'Anyone on or off ChatNet',
              ),
              _buildPrivacyOption(
                PostPrivacy.friends,
                Icons.people,
                AppStrings.friendsPost,
                'Your friends on ChatNet',
              ),
              _buildPrivacyOption(
                PostPrivacy.onlyMe,
                Icons.lock,
                AppStrings.privatePost,
                'Only you',
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPrivacyOption(
    PostPrivacy privacy,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final isSelected = _selectedPrivacy == privacy;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppColors.primaryLight : null),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppColors.primaryLight : null,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppColors.primaryLight)
          : null,
      onTap: () {
        setState(() {
          _selectedPrivacy = privacy;
        });
        Navigator.pop(context);
      },
    );
  }

  IconData _getPrivacyIcon() {
    switch (_selectedPrivacy) {
      case PostPrivacy.friends:
        return Icons.people;
      case PostPrivacy.onlyMe:
        return Icons.lock;
      default:
        return Icons.public;
    }
  }

  String _getPrivacyText() {
    switch (_selectedPrivacy) {
      case PostPrivacy.friends:
        return AppStrings.friendsPost;
      case PostPrivacy.onlyMe:
        return AppStrings.privatePost;
      default:
        return AppStrings.publicPost;
    }
  }
}
