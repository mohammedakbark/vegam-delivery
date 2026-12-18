import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/buttons/app_icon_button.dart';
import 'package:vegham_delivery/core/design_system/components/layout/responsive.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Standard admin content page: header (optional back, title, subtitle,
/// actions) + body, width-capped and padded for large screens.
class AdminPage extends StatelessWidget {
  const AdminPage({
    required this.title,
    required this.child,
    super.key,
    this.subtitle,
    this.actions = const [],
    this.onBack,
    this.scrollable = true,
    this.maxWidth = 1280,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final Widget child;

  /// False when [child] manages its own scrolling (e.g. a list with Expanded).
  final bool scrollable;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final padding = context.isCompact ? AppSpacing.lg : AppSpacing.xxxl;
    final header = Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.md,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onBack != null) ...[
              AppIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Back', onPressed: onBack),
              Gaps.h16,
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTypography.display),
                  if (subtitle != null) ...[Gaps.v4, Text(subtitle!, style: AppTypography.label)],
                ],
              ),
            ),
          ],
        ),
        if (actions.isNotEmpty) Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: actions),
      ],
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        SizedBox(height: context.isCompact ? AppSpacing.lg : AppSpacing.xxl),
        if (scrollable) child else Expanded(child: child),
      ],
    );

    return ColoredBox(
      color: AppColors.canvas,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth + padding * 2),
          child: scrollable
              ? SingleChildScrollView(padding: EdgeInsets.all(padding), child: content)
              : Padding(padding: EdgeInsets.all(padding), child: content),
        ),
      ),
    );
  }
}
