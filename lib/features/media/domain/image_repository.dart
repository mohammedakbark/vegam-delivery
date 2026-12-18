import 'package:vegham_delivery/features/media/domain/picked_image.dart';

/// Storage buckets (see migration 0005).
enum ImageBucket {
  shopPhotos('shop-photos'),
  productImages('product-images')
  ;

  const ImageBucket(this.id);

  final String id;
}

/// Picks and stores images. Implementations throw `AppFailure` on error.
abstract interface class ImageRepository {
  /// Camera or gallery on mobile, a file picker on web. Null when cancelled.
  Future<PickedImage?> pick({bool fromCamera = false});

  /// Uploads into the caller's own folder and returns the public URL.
  Future<String> upload(PickedImage image, ImageBucket bucket);

  /// Best-effort removal of a previously uploaded image (never throws).
  Future<void> deleteByUrl(String publicUrl, ImageBucket bucket);
}
