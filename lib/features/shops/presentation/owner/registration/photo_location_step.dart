import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/location/domain/geo_point.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/step_intro.dart';

/// Step 3: a photo of the shop and its GPS position (both required).
/// Stateless: picking and capturing are done by the page.
class PhotoLocationStep extends StatelessWidget {
  const PhotoLocationStep({
    required this.onPickGallery,
    required this.onPickCamera,
    required this.onRemovePhoto,
    required this.onCaptureLocation,
    super.key,
    this.photo,
    this.photoError,
    this.location,
    this.isLocating = false,
    this.locationError,
    this.locationActionLabel,
    this.onLocationAction,
    this.onOpenMap,
  });

  final PickedImage? photo;
  final String? photoError;
  final VoidCallback onPickGallery;
  final VoidCallback onPickCamera;
  final VoidCallback onRemovePhoto;

  final GeoPoint? location;
  final bool isLocating;
  final String? locationError;

  /// Fix-it action for the location error, e.g. "Open settings".
  final String? locationActionLabel;
  final VoidCallback? onLocationAction;
  final VoidCallback onCaptureLocation;
  final VoidCallback? onOpenMap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepIntro(
          icon: Icons.photo_camera_outlined,
          title: 'Photo and location',
          message: 'A clear shop-front photo and its exact location help us verify your shop.',
        ),
        Gaps.v24,
        ImagePickerField(
          label: 'Shop photo',
          isRequired: true,
          bytes: photo?.bytes,
          errorText: photoError,
          placeholderIcon: Icons.storefront_outlined,
          onPickCamera: onPickCamera,
          onPickGallery: onPickGallery,
          onRemove: onRemovePhoto,
        ),
        Gaps.v24,
        LocationCaptureField(
          isRequired: true,
          latitude: location?.latitude,
          longitude: location?.longitude,
          accuracyMeters: location?.accuracyMeters,
          isLoading: isLocating,
          errorText: locationError,
          errorActionLabel: locationActionLabel,
          onErrorAction: onLocationAction,
          onCapture: isLocating ? null : onCaptureLocation,
          onOpenMap: onOpenMap,
        ),
        Gaps.v12,
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.tips_and_updates_outlined, size: 16, color: AppColors.textSecondary),
            Gaps.h8,
            Expanded(
              child: Text(
                'Capture the location while standing inside your shop so delivery partners can find it.',
                style: AppTypography.caption,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
