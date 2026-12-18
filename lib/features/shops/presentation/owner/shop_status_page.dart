import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/my_shop_provider.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/owner_actions.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/owner_shop_summary_card.dart';

/// Where a registered-but-not-live owner waits: pending review, rejected (with
/// the admin's reason) or deactivated. The page is live, so an approval moves
/// the owner into the app without a refresh (the router reacts to the change).
class ShopStatusPage extends ConsumerWidget {
  const ShopStatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenForMutationErrors(ref, context, authControllerProvider);
    final shop = ref.watch(myShopProvider);
    final isSigningOut = ref.watch(authControllerProvider).isLoading;

    return GreenHeaderScaffold(
      headerActions: [
        AppIconButton(
          icon: Icons.logout_rounded,
          tooltip: 'Sign out',
          variant: AppIconButtonVariant.onDark,
          onPressed: isSigningOut ? null : () => confirmSignOut(context, ref),
        ),
      ],
      pageTitle: 'Shop status',
      body: AsyncValueView(
        value: shop,
        onRetry: () => ref.invalidate(myShopProvider),
        // Null means "not registered": the router is already moving away.
        data: (shop) => shop == null ? const SizedBox.shrink() : _StatusBody(shop: shop, isSigningOut: isSigningOut),
      ),
    );
  }
}

class _StatusBody extends ConsumerWidget {
  const _StatusBody({required this.shop, required this.isSigningOut});

  final Shop shop;
  final bool isSigningOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variant = _StatusVariant.of(shop);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxxl),
      children: [
        _StatusHero(variant: variant),
        if (variant == _StatusVariant.pending) ...[Gaps.v12, const Center(child: _LiveIndicator())],
        if (variant == _StatusVariant.rejected) ...[Gaps.v20, _RejectionReason(reason: shop.rejectionReason)],
        Gaps.v24,
        OwnerShopSummaryCard(shop: shop, showDetails: true),
        Gaps.v24,
        AppButton(
          label: 'Sign out',
          icon: Icons.logout_rounded,
          variant: AppButtonVariant.secondary,
          expand: true,
          isLoading: isSigningOut,
          onPressed: () => confirmSignOut(context, ref),
        ),
      ],
    );
  }
}

enum _StatusVariant {
  pending(
    icon: Icons.hourglass_top_rounded,
    color: AppColors.warning,
    background: AppColors.warningBg,
    title: 'Awaiting approval',
    message:
        'Thanks for registering! Our team is reviewing your shop. '
        'This page updates automatically as soon as a decision is made.',
  ),
  rejected(
    icon: Icons.highlight_off_rounded,
    color: AppColors.danger,
    background: AppColors.dangerBg,
    title: 'Registration not approved',
    message: 'Unfortunately your shop registration was not approved.',
  ),
  deactivated(
    icon: Icons.pause_circle_outline_rounded,
    color: AppColors.neutral,
    background: AppColors.neutralBg,
    title: 'Shop temporarily deactivated',
    message:
        'An admin has switched your shop off, so it is hidden and its products '
        'cannot be managed. Please contact Vegham support to reactivate it.',
  )
  ;

  const _StatusVariant({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String message;

  static _StatusVariant of(Shop shop) {
    if (shop.isRejected) return rejected;
    if (shop.isDeactivated) return deactivated;
    return pending;
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.variant});

  final _StatusVariant variant;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: variant.background,
          child: Icon(variant.icon, size: 40, color: variant.color),
        ),
        Gaps.v16,
        Text(variant.title, style: AppTypography.title, textAlign: TextAlign.center),
        Gaps.v8,
        Text(variant.message, style: AppTypography.label, textAlign: TextAlign.center),
      ],
    );
  }
}

class _RejectionReason extends StatelessWidget {
  const _RejectionReason({required this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context) {
    final text = reason?.trim() ?? '';
    return AppCard(
      color: AppColors.dangerBg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.feedback_outlined, color: AppColors.danger),
          Gaps.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reason from the admin', style: AppTypography.label.copyWith(color: AppColors.danger)),
                Gaps.v4,
                Text(
                  text.isEmpty ? 'No reason was given. Please contact Vegham support for details.' : text,
                  style: AppTypography.bodyStrong,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pulsing dot + caption: tells the owner they don't need to refresh.
class _LiveIndicator extends StatefulWidget {
  const _LiveIndicator();

  @override
  State<_LiveIndicator> createState() => _LiveIndicatorState();
}

class _LiveIndicatorState extends State<_LiveIndicator> with SingleTickerProviderStateMixin {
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: const BoxDecoration(color: AppColors.successBg, borderRadius: AppRadii.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: Tween<double>(begin: 0.3, end: 1).animate(_controller),
            child: const SizedBox.square(
              dimension: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
              ),
            ),
          ),
          Gaps.h8,
          Text('Live · updates automatically', style: AppTypography.caption.copyWith(color: AppColors.success)),
        ],
      ),
    );
  }
}
