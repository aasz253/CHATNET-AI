import 'dart:io';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String cloudName = 'dlkqzsqxu';
  static const String uploadPreset = 'chatnet';
  
  final Dio _dio = Dio();
  final ImagePicker _picker = ImagePicker();

  Future<String?> uploadImage(File file, {String folder = 'general'}) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
        'upload_preset': uploadPreset,
        'folder': folder,
      });

      final response = await _dio.post(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
      );

      if (response.statusCode == 200) {
        return response.data['secure_url'];
      }
      return null;
    } catch (e) {
      print('Cloudinary upload error: $e');
      return null;
    }
  }

  Future<String?> uploadVideo(File file, {String folder = 'videos'}) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
        'upload_preset': uploadPreset,
        'folder': folder,
        'resource_type': 'video',
      });

      final response = await _dio.post(
        'https://api.cloudinary.com/v1_1/$cloudName/video/upload',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
      );

      if (response.statusCode == 200) {
        return response.data['secure_url'];
      }
      return null;
    } catch (e) {
      print('Cloudinary video upload error: $e');
      return null;
    }
  }

  Future<List<String>> uploadMultipleImages(List<File> files, {String folder = 'posts'}) async {
    final urls = <String>[];
    for (final file in files) {
      final url = await uploadImage(file, folder: folder);
      if (url != null) {
        urls.add(url);
      }
    }
    return urls;
  }

  String getOptimizedImageUrl(String url, {String width = '500', String height = '500'}) {
    final parts = url.split('/upload/');
    if (parts.length != 2) return url;
    return '${parts[0]}/upload/w_$width,h_$height,c_fill,q_auto,f_auto/${parts[1]}';
  }

  String getThumbnail(String url) {
    return getOptimizedImageUrl(url, width: '200', height: '200');
  }

  String getMediumImage(String url) {
    return getOptimizedImageUrl(url, width: '800', height: '800');
  }

  Future<XFile?> pickImage({ImageSource source = ImageSource.gallery}) async {
    return await _picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
  }

  Future<List<XFile>> pickMultipleImages() async {
    return await _picker.pickMultiImage(
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
  }

  Future<XFile?> pickVideo({ImageSource source = ImageSource.gallery}) async {
    return await _picker.pickVideo(
      source: source,
      maxDuration: const Duration(minutes: 5),
    );
  }

  Future<XFile?> pickFromCamera() async {
    return await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
  }
}
