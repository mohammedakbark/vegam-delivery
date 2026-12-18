import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/buttons/app_button.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Rounded dialog with title, close ✕, subtitle, content and an action row
/// (Cancel = outline pill, primary = black pill), as in the reference.
class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.title,
    super.key,
    this.subtitle,
    this.content,
    this.actions = const [],
    this.maxWidth = 440,
  });

  final String title;
  final String? subtitle;
  final Widget? content;
  final List<Widget> actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(title, style: AppTypography.title)),
                  IconButton(
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              if (subtitle != null) ...[Gaps.v4, Text(subtitle!, style: AppTypography.label)],
              if (content != null) ...[Gaps.v20, Flexible(child: SingleChildScrollView(child: content))],
              if (actions.isNotEmpty) ...[
                Gaps.v24,
                Row(
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) Gaps.h12,
                      Expanded(child: actions[i]),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for confirmation. Resolves to true only when confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AppDialog(
      title: title,
      subtitle: message,
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: confirmLabel,
          variant: destructive ? AppButtonVariant.danger : AppButtonVariant.primary,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
