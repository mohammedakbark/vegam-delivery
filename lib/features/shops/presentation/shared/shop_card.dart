import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_status_badge.dart';

/// Compact shop summary: photo, name, owner, category · zone, status.
class ShopCard extends StatelessWidget {
  const ShopCard({
    required this.shop,
    super.key,
    this.onTap,
    this.trailing,
    this.showStatus = true,
    this.compact = false,
  });

  final Shop shop;
  final VoidCallback? onTap;

  /// Hide the badge where the context already says it (e.g. a pending list).
  final bool showStatus;

  /// Narrow layout: a smaller photo, a name that may wrap to two lines and
  /// the status badge on its own line, so the name is not cut short.
  final bool compact;

  /// E.g. quick approve/reject buttons or an actions menu.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          AppNetworkImage(
            url: shop.photoUrl,
            width: compact ? 44 : 56,
            height: compact ? 44 : 56,
            radius: AppRadii.mdAll,
            placeholderIcon: shop.category.icon,
          ),
          Gaps.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        shop.shopName,
                        style: AppTypography.bodyStrong,
                        maxLines: compact ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (showStatus && !compact) ...[Gaps.h8, ShopStatusBadge(shop: shop)],
                  ],
                ),
                Gaps.v4,
                Text(
                  '${shop.ownerName} · ${shop.category.label} · ${DeliveryZone.label(shop.zone)}',
                  style: AppTypography.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (showStatus && compact) ...[Gaps.v8, ShopStatusBadge(shop: shop)],
              ],
            ),
          ),
          if (trailing != null) ...[Gaps.h8, trailing!],
        ],
      ),
    );
  }
}
