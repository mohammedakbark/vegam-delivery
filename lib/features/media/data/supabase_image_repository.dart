import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/errors/error_mapper.dart';
import 'package:vegham_delivery/core/utils/app_logger.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';

class SupabaseImageRepository implements ImageRepository {
  SupabaseImageRepository(this._client, {ImagePicker? picker, Uuid? uuid})
    : _picker = picker ?? ImagePicker(),
      _uuid = uuid ?? const Uuid();

  final SupabaseClient _client;
  final ImagePicker _picker;
  final Uuid _uuid;

  /// Matches the bucket limit (5 MB); checked client-side for a fast, clear error.
  static const int maxBytes = 5 * 1024 * 1024;

  static const Map<String, String> _mimeByExtension = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  @override
  Future<PickedImage?> pick({bool fromCamera = false}) => guard(() async {
    // Downscale on device: faster uploads, smaller storage, same quality on screen.
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
    );
    if (file == null) return null;
    return PickedImage(bytes: await file.readAsBytes(), fileName: file.name);
  });

  @override
  Future<String> upload(
    PickedImage image,
    ImageBucket bucket,
  ) => guard(() async {
    final ext = image.extension == 'jpeg' ? 'jpg' : image.extension;
    final mime = _mimeByExtension[ext];
    if (mime == null) {
      throw const StorageFailure(
        'Unsupported image type. Use JPG, PNG or WebP.',
      );
    }
    if (image.sizeInBytes > maxBytes) {
      throw const StorageFailure(
        'Image is too large. Please choose one under 5 MB.',
      );
    }
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw const AuthFailure(
        'Your session has expired. Please sign in again.',
      );
    }

    // Storage policy only allows writes under "<uid>/"; random names can't be guessed.
    final path = '$uid/${_uuid.v4()}.$ext';
    final storage = _client.storage.from(bucket.id);
    await storage.uploadBinary(
      path,
      image.bytes,
      fileOptions: FileOptions(contentType: mime),
    );
    return storage.getPublicUrl(path);
  });

  @override
  Future<void> deleteByUrl(String publicUrl, ImageBucket bucket) async {
    final marker = '/object/public/${bucket.id}/';
    final index = publicUrl.indexOf(marker);
    if (index == -1) return;
    final path = Uri.decodeComponent(
      publicUrl.substring(index + marker.length),
    );
    try {
      await _client.storage.from(bucket.id).remove([path]);
    } on Object catch (error) {
      // Orphaned images are harmless; never fail the user's action for cleanup.
      AppLogger.warn('Could not delete old image $path', error);
    }
  }
}
