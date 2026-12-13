import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class StorageRepository {
  Future<String> uploadAvatar({
    required String uid,
    required Uint8List fileBytes,
    required String fileExtension,
  });

  Future<void> deleteUserAvatars(String uid);
}

class SupabaseStorageRepository implements StorageRepository {
  final SupabaseClient _supabase;
  static const String _bucketName = 'avatars';

  SupabaseStorageRepository({SupabaseClient? supabaseClient})
      : _supabase = supabaseClient ?? Supabase.instance.client;

  @override
  Future<String> uploadAvatar({
    required String uid,
    required Uint8List fileBytes,
    required String fileExtension,
  }) async {
    try {
      final cleanExt = fileExtension.toLowerCase().replaceAll('.', '');
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '$uid/avatar_$timestamp.$cleanExt';

      await _supabase.storage.from(_bucketName).uploadBinary(
        filePath,
        fileBytes,
        fileOptions: FileOptions(
          contentType: 'image/$cleanExt',
          upsert: true,
        ),
      );

      final publicUrl =
      _supabase.storage.from(_bucketName).getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      throw Exception('Не вдалося завантажити фото у хмарне сховище: $e');
    }
  }

  @override
  Future<void> deleteUserAvatars(String uid) async {
    try {
      final files = await _supabase.storage.from(_bucketName).list(path: uid);
      if (files.isNotEmpty) {
        final paths = files.map((file) => '$uid/${file.name}').toList();
        await _supabase.storage.from(_bucketName).remove(paths);
      }
    } catch (_) {
      // Ігноруємо помилку, якщо папка користувача ще не створювалась
    }
  }
}