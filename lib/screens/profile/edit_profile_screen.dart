import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/cloudinary_service.dart';
import '../../utils/validators.dart';
import '../../utils/helpers.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final CloudinaryService _cloudinaryService = CloudinaryService();
  File? _profilePic;
  File? _coverPic;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _nameController.text = user.displayName;
      _bioController.text = user.bio ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePic() async {
    final file = await _cloudinaryService.pickImage();
    if (file != null) {
      setState(() {
        _profilePic = File(file.path);
      });
    }
  }

  Future<void> _pickCoverPic() async {
    final file = await _cloudinaryService.pickImage();
    if (file != null) {
      setState(() {
        _coverPic = File(file.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final userProvider = context.read<UserProvider>();
    final success = await userProvider.updateProfile(
      displayName: _nameController.text.trim(),
      bio: _bioController.text.trim(),
      profilePic: _profilePic,
      coverPic: _coverPic,
    );

    setState(() {
      _isSaving = false;
    });

    if (success && mounted) {
      Helpers.showSnackBar(context, 'Profile updated successfully');
      context.pop();
    } else if (mounted) {
      Helpers.showSnackBar(context, 'Failed to update profile', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.editProfile),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(AppStrings.save),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cover Photo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickCoverPic,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    image: _coverPic != null
                        ? DecorationImage(image: FileImage(_coverPic!), fit: BoxFit.cover)
                        : user?.coverPicUrl != null
                            ? DecorationImage(
                                image: NetworkImage(user!.coverPicUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                  ),
                  child: _coverPic == null && user?.coverPicUrl == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate, size: 40, color: AppColors.textSecondary),
                            SizedBox(height: 8),
                            Text('Add Cover Photo', style: TextStyle(color: AppColors.textSecondary)),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Profile Photo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Center(
                child: GestureDetector(
                  onTap: _pickProfilePic,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
                        backgroundImage: _profilePic != null
                            ? FileImage(_profilePic!)
                            : user?.profilePicUrl != null
                                ? NetworkImage(user!.profilePicUrl!)
                                : null,
                        child: _profilePic == null && user?.profilePicUrl == null
                            ? const Icon(Icons.person, size: 50, color: AppColors.primaryLight)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.secondaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                validator: Validators.validateName,
                decoration: const InputDecoration(
                  labelText: 'Display Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bioController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                maxLength: 150,
                validator: Validators.validateBio,
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  prefixIcon: Icon(Icons.info_outline),
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
