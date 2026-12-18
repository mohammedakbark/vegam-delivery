import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_status_badge.dart';

/// The owner's own shop at a glance: photo banner, name, status and
/// category · zone. [showDetails] adds the address and the submission date.
class OwnerShopSummaryCard extends StatelessWidget {
  const OwnerShopSummaryCard({required this.shop, super.key, this.showDetails = false});

  final Shop shop;
  final bool showDetails;

  static const double _photoAspectRatio = 16 / 9;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      elevated: true,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: _photoAspectRatio,
            // The card is the frame here.
            child: AppNetworkImage(url: shop.photoUrl, placeholderIcon: shop.category.icon, framed: false),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        shop.shopName,
                        style: AppTypography.headline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Gaps.h8,
                    ShopStatusBadge(shop: shop),
                  ],
                ),
                Gaps.v4,
                _DetailLine(
                  icon: shop.category.icon,
                  text: '${shop.category.label} · ${DeliveryZone.label(shop.zone)}',
                ),
                if (showDetails) ...[
                  Gaps.v12,
                  const Divider(height: 1),
                  Gaps.v12,
                  _DetailLine(icon: Icons.place_outlined, text: shop.address, maxLines: 3),
                  Gaps.v8,
                  _DetailLine(icon: Icons.event_outlined, text: 'Submitted on ${Formatters.date(shop.createdAt)}'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text, this.maxLines = 1});

  final IconData icon;
  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        Gaps.h8,
        Expanded(
          child: Text(text, style: AppTypography.label, maxLines: maxLines, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
