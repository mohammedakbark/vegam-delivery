import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/feedback/skeleton.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Cached network image with a skeleton while loading and a branded
/// placeholder (e.g. the category icon) when there is no image.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    super.key,
    this.placeholderIcon = Icons.image_outlined,
    this.width,
    this.height,
    this.radius,
    this.fit = BoxFit.cover,
    this.framed = true,
  });

  final String? url;
  final IconData placeholderIcon;
  final double? width;
  final double? height;
  final BorderRadius? radius;
  final BoxFit fit;

  /// Draw the hairline frame. Off when the parent already has a border.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final hasUrl = url != null && url!.isNotEmpty;
    final image = hasUrl
        ? CachedNetworkImage(
            imageUrl: url!,
            width: width,
            height: height,
            fit: fit,
            fadeInDuration: const Duration(milliseconds: 200),
            placeholder: (_, _) => Skeleton(width: width, height: height ?? double.infinity, radius: BorderRadius.zero),
            errorWidget: (_, _, _) => _placeholder(),
          )
        : _placeholder();
    // White backing: logos with transparency read as a framed photo, not as
    // shapes floating on the page.
    final backed = ColoredBox(color: AppColors.surface, child: image);
    final clipped = radius == null ? backed : ClipRRect(borderRadius: radius!, child: backed);
    if (!framed) return clipped;
    // Hairline frame so photos with white edges don't dissolve into white cards.
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.border),
      ),
      child: clipped,
    );
  }

  Widget _placeholder() => Container(
    width: width,
    height: height,
    color: AppColors.primaryTint,
    alignment: Alignment.center,
    child: Icon(placeholderIcon, color: AppColors.primary, size: _iconSize),
  );

  double get _iconSize {
    final side = [width, height].whereType<double>().fold<double?>(null, (a, b) => a == null ? b : (a < b ? a : b));
    return side == null ? 32 : (side * 0.42).clamp(16, 48);
  }
}
