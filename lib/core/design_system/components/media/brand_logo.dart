import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Vegham mark: two leaves forming a "V" (custom-painted, no image asset).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 36, this.onDark = true, this.showWordmark = false, this.subtitle});

  final double size;

  /// White leaves for green backgrounds; green leaves otherwise.
  final bool onDark;
  final bool showWordmark;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final mark = Semantics(
      label: 'Vegham',
      child: CustomPaint(
        size: Size.square(size),
        painter: _LeafVPainter(color: onDark ? AppColors.onDark : AppColors.primary),
      ),
    );
    if (!showWordmark) return mark;
    final textColor = onDark ? AppColors.onDark : AppColors.textPrimary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        Gaps.h12,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Vegham', style: AppTypography.headline.copyWith(color: textColor, fontSize: 18)),
            if (subtitle != null)
              Text(
                subtitle!,
                style: AppTypography.caption.copyWith(color: onDark ? AppColors.onDarkMuted : AppColors.textSecondary),
              ),
          ],
        ),
      ],
    );
  }
}

class _LeafVPainter extends CustomPainter {
  _LeafVPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final base = Offset(w / 2, h * 0.92);

    void leaf(double angle, double opacity) {
      canvas
        ..save()
        ..translate(base.dx, base.dy)
        ..rotate(angle);
      final len = h * 0.86;
      final bulge = w * 0.2;
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-bulge, -len * 0.5, 0, -len)
        ..quadraticBezierTo(bulge, -len * 0.5, 0, 0)
        ..close();
      canvas
        ..drawPath(path, Paint()..color = color.withValues(alpha: opacity))
        ..drawLine(
          Offset.zero,
          Offset(0, -len * 0.82),
          Paint()
            ..color = (color == AppColors.onDark ? AppColors.greenDeep : AppColors.onDark).withValues(alpha: 0.35)
            ..strokeWidth = math.max(1, w * 0.03)
            ..strokeCap = StrokeCap.round,
        )
        ..restore();
    }

    leaf(-0.42, 0.75);
    leaf(0.42, 1);
  }

  @override
  bool shouldRepaint(_LeafVPainter oldDelegate) => oldDelegate.color != color;
}
