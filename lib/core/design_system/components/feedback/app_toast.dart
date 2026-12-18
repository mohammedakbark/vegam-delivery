import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Floating snack-bar messages for mutation results.
abstract final class AppToast {
  static void success(BuildContext context, String message) =>
      _show(context, message, Icons.check_circle_rounded, AppColors.primarySoft);

  static void error(BuildContext context, String message) =>
      _show(context, message, Icons.error_rounded, const Color(0xFFFFB4AE));

  static void info(BuildContext context, String message) =>
      _show(context, message, Icons.info_rounded, AppColors.onDarkMuted);

  static void _show(BuildContext context, String message, IconData icon, Color iconColor) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              Gaps.h12,
              Expanded(child: Text(message)),
            ],
          ),
          width: MediaQuery.sizeOf(context).width > 600 ? 420 : null,
        ),
      );
  }
}
