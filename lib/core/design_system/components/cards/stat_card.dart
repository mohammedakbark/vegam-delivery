import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/cards/app_card.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Dashboard metric: icon circle, big value, label; optional live pulse.
class StatCard extends StatelessWidget {
  const StatCard({
    required this.label,
    required this.value,
    required this.icon,
    super.key,
    this.color = AppColors.primary,
    this.background = AppColors.primarySoft,
    this.caption,
    this.isLive = false,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color background;
  final String? caption;

  /// Shows a pulsing dot to signal realtime data.
  final bool isLive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      elevated: true,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: background,
                child: Icon(icon, size: 20, color: color),
              ),
              const Spacer(),
              if (isLive) const _LivePulse(),
            ],
          ),
          Gaps.v16,
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(animation),
                child: child,
              ),
            ),
            child: Text(value, key: ValueKey(value), style: AppTypography.metric),
          ),
          Gaps.v4,
          Text(label, style: AppTypography.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (caption != null) ...[
            Gaps.v4,
            Text(caption!, style: AppTypography.caption.copyWith(color: AppColors.textTertiary)),
          ],
        ],
      ),
    );
  }
}

class _LivePulse extends StatefulWidget {
  const _LivePulse();

  @override
  State<_LivePulse> createState() => _LivePulseState();
}

class _LivePulseState extends State<_LivePulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Updates live',
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.35, end: 1).animate(_controller),
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
