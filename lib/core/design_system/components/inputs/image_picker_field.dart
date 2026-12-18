import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/buttons/app_button.dart';
import 'package:vegham_delivery/core/design_system/components/inputs/field_label.dart';
import 'package:vegham_delivery/core/design_system/components/media/app_network_image.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Image input: preview + pick/replace/remove. Picking itself is done by the
/// caller (via ImageRepository), so this widget stays dumb and testable.
class ImagePickerField extends StatelessWidget {
  const ImagePickerField({
    required this.label,
    required this.onPickGallery,
    super.key,
    this.onPickCamera,
    this.onRemove,
    this.bytes,
    this.imageUrl,
    this.errorText,
    this.isRequired = false,
    this.placeholderIcon = Icons.add_photo_alternate_outlined,
    this.aspectRatio = 16 / 9,
  });

  final String label;

  /// Gallery (mobile) or file picker (web).
  final VoidCallback? onPickGallery;

  /// Null hides the camera option (e.g. on web).
  final VoidCallback? onPickCamera;
  final VoidCallback? onRemove;

  /// Newly picked, not yet uploaded.
  final Uint8List? bytes;

  /// Already stored image.
  final String? imageUrl;
  final String? errorText;
  final bool isRequired;
  final IconData placeholderIcon;
  final double aspectRatio;

  bool get _hasImage => bytes != null || (imageUrl?.isNotEmpty ?? false);

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label, isRequired: isRequired),
        AspectRatio(
          aspectRatio: aspectRatio,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadii.lgAll,
              border: Border.all(color: hasError ? AppColors.danger : AppColors.border, width: hasError ? 1.5 : 1),
            ),
            child: _hasImage ? _preview() : _empty(),
          ),
        ),
        Gaps.v12,
        _actions(),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.xs),
            child: Text(errorText!, style: AppTypography.caption.copyWith(color: AppColors.danger)),
          ),
      ],
    );
  }

  /// Mobile (camera available): equal-width buttons in one row.
  /// Web (file picker only): natural-width buttons.
  Widget _actions() {
    final buttons = <Widget>[
      if (onPickCamera != null)
        AppButton(
          label: 'Camera',
          icon: Icons.photo_camera_outlined,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.small,
          expand: true,
          onPressed: onPickCamera,
        ),
      AppButton(
        label: _hasImage ? 'Replace' : (onPickCamera != null ? 'Gallery' : 'Upload image'),
        icon: Icons.photo_library_outlined,
        variant: AppButtonVariant.secondary,
        size: AppButtonSize.small,
        expand: onPickCamera != null,
        onPressed: onPickGallery,
      ),
      if (_hasImage && onRemove != null)
        AppButton(
          label: 'Remove',
          icon: Icons.delete_outline_rounded,
          variant: AppButtonVariant.ghost,
          size: AppButtonSize.small,
          expand: onPickCamera != null,
          onPressed: onRemove,
        ),
    ];
    if (onPickCamera == null) {
      return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: buttons);
    }
    return Row(
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) Gaps.h8,
          Expanded(child: buttons[i]),
        ],
      ],
    );
  }

  Widget _preview() => bytes != null
      ? Image.memory(bytes!, fit: BoxFit.cover, gaplessPlayback: true)
      // The picker box draws the border, so no second frame inside it.
      : AppNetworkImage(url: imageUrl, placeholderIcon: placeholderIcon, framed: false);

  Widget _empty() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.surface,
          child: Icon(placeholderIcon, color: AppColors.primary),
        ),
        Gaps.v8,
        const Text('No image selected', style: AppTypography.caption),
      ],
    ),
  );
}
