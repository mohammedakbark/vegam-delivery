import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Initials avatar.
class AppAvatar extends StatelessWidget {
  const AppAvatar({required this.name, super.key, this.size = 36, this.onDark = false});

  final String name;
  final double size;
  final bool onDark;

  String get _initials {
    final parts = name.split(RegExp(r'[\s@._-]+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: onDark ? const Color(0x33FFFFFF) : AppColors.primarySoft,
        child: Text(
          _initials,
          style: AppTypography.label.copyWith(
            color: onDark ? AppColors.onDark : AppColors.greenDeep,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.36,
          ),
        ),
      ),
    );
  }
}
