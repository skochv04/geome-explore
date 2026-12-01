import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class PhotoBuckets {
  static const avatars = 'avatars';
  static const collections = 'collection-photos';
}

class PhotoStorage {
  PhotoStorage({this.client, ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  static final PhotoStorage instance = PhotoStorage();
  static const _contentTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  final SupabaseClient? client;
  final ImagePicker _picker;

  SupabaseClient get _db => client ?? Supabase.instance.client;

  Future<String?> pickAndUpload(String bucket, {double maxSize = 1600}) async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxSize,
      maxHeight: maxSize,
      imageQuality: 85,
    );
    if (file == null) return null;
    return upload(bucket, file);
  }

  Future<List<String>> pickManyAndUpload(
    String bucket, {
    required int limit,
    double maxSize = 1600,
  }) async {
    if (limit <= 0) return [];
    final files = await _picker.pickMultiImage(
      maxWidth: maxSize,
      maxHeight: maxSize,
      imageQuality: 85,
    );
    final urls = <String>[];
    for (final file in files.take(limit)) {
      urls.add(await upload(bucket, file));
    }
    return urls;
  }

  Future<String> upload(String bucket, XFile file) async {
    final userId = _db.auth.currentUser?.id;
    if (userId == null) throw Exception('Log in to upload photos.');

    final name = file.name.toLowerCase();
    final nameExtension = name.contains('.') ? name.split('.').last : '';
    final contentType =
        file.mimeType ?? _contentTypes[nameExtension] ?? 'image/jpeg';
    final extension = _contentTypes.containsKey(nameExtension)
        ? nameExtension
        : switch (contentType) {
            'image/png' => 'png',
            'image/webp' => 'webp',
            _ => 'jpg',
          };
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await _db.storage
        .from(bucket)
        .uploadBinary(
          path,
          await file.readAsBytes(),
          fileOptions: FileOptions(contentType: contentType),
        );
    return _db.storage.from(bucket).getPublicUrl(path);
  }
}
