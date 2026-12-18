import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_status_badge.dart';

/// Compact shop summary: photo, name, owner, category · zone, status.
class ShopCard extends StatelessWidget {
  const ShopCard({required this.shop, super.key, this.onTap, this.trailing});

  final Shop shop;
  final VoidCallback? onTap;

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
            width: 56,
            height: 56,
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Gaps.h8,
                    ShopStatusBadge(shop: shop),
                  ],
                ),
                Gaps.v4,
                Text(
                  '${shop.ownerName} · ${shop.category.label} · ${DeliveryZone.label(shop.zone)}',
                  style: AppTypography.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (trailing != null) ...[Gaps.h8, trailing!],
        ],
      ),
    );
  }
}
