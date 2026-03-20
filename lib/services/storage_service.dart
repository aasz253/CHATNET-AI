import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  static Future<String?> uploadFile(File file, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Storage upload error: $e');
      return null;
    }
  }

  static Future<String?> uploadProfilePic(File file, String userId) async {
    final path = 'profile_pics/$userId.jpg';
    return await uploadFile(file, path);
  }

  static Future<String?> uploadCoverPic(File file, String userId) async {
    final path = 'cover_pics/$userId.jpg';
    return await uploadFile(file, path);
  }

  static Future<String?> uploadPostImage(File file, String postId, int index) async {
    final path = 'posts/$postId/image_$index.jpg';
    return await uploadFile(file, path);
  }

  static Future<String?> uploadPostVideo(File file, String postId) async {
    final path = 'posts/$postId/video.mp4';
    final ref = _storage.ref().child(path);
    final uploadTask = ref.putFile(
      file,
      SettableMetadata(contentType: 'video/mp4'),
    );
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  static Future<String?> uploadChatImage(File file, String messageId) async {
    final path = 'chat/$messageId.jpg';
    return await uploadFile(file, path);
  }

  static Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      print('Storage delete error: $e');
    }
  }

  static Future<void> deletePostImages(List<String> urls) async {
    for (final url in urls) {
      await deleteFile(url);
    }
  }

  static Future<void> deleteUserFiles(String userId) async {
    try {
      final profileRef = _storage.ref().child('profile_pics/$userId.jpg');
      await profileRef.delete();
    } catch (e) {}
    
    try {
      final coverRef = _storage.ref().child('cover_pics/$userId.jpg');
      await coverRef.delete();
    } catch (e) {}
  }
}
