import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';

/// Product summary used by the owner list and the admin shop detail:
/// image, name, category, price (with offer), stock and availability.
class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, super.key, this.onTap, this.trailing});

  final Product product;
  final VoidCallback? onTap;

  /// E.g. the availability switch or an actions menu (owner app).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppNetworkImage(
            url: product.imageUrl,
            width: 68,
            height: 68,
            radius: AppRadii.mdAll,
            placeholderIcon: product.category.icon,
          ),
          Gaps.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppTypography.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                Gaps.v4,
                Text(product.category.label, style: AppTypography.caption),
                Gaps.v8,
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      Formatters.pricePerUnit(product.effectivePrice, product.unit),
                      style: AppTypography.bodyStrong.copyWith(color: AppColors.greenDeep),
                    ),
                    if (product.hasOffer) ...[
                      Text(
                        Formatters.rupees(product.sellingPrice),
                        style: AppTypography.caption.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      StatusBadge(label: '${product.discountPercent}% off', tone: StatusTone.info),
                    ],
                  ],
                ),
                Gaps.v8,
                Row(
                  children: [
                    if (product.isInStock)
                      const StatusBadge(label: 'In stock', tone: StatusTone.success)
                    else
                      const StatusBadge(label: 'Out of stock', tone: StatusTone.danger),
                    Gaps.h8,
                    Flexible(
                      child: Text(
                        'Qty ${Formatters.quantity(product.quantity, product.unit)}',
                        style: AppTypography.caption,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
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
