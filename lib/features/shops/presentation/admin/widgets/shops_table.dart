import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/shop_actions_menu.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_status_badge.dart';

/// Desktop shop table: one row per shop, the whole row opens the detail page
/// and the last column holds the actions menu.
class ShopsTable extends StatelessWidget {
  const ShopsTable({required this.shops, required this.onOpen, super.key, this.footer});

  final List<Shop> shops;
  final ValueChanged<Shop> onOpen;
  final Widget? footer;

  // Column flex values, shared by the header and the rows.
  static const _shop = 5;
  static const _owner = 4;
  static const _category = 3;
  static const _zone = 2;
  static const _status = 2;
  static const _registered = 2;
  static const double _actionsWidth = 48;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const _HeaderRow(),
          const Divider(height: 1, color: AppColors.border),
          for (var i = 0; i < shops.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _ShopRow(shop: shops[i], onTap: () => onOpen(shops[i])),
          ],
          if (footer != null) ...[
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
              child: footer,
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    Widget cell(String text, int flex) => Expanded(
      flex: flex,
      child: Text(text.toUpperCase(), style: AppTypography.caption.copyWith(letterSpacing: 0.6)),
    );
    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
        child: Row(
          children: [
            cell('Shop', ShopsTable._shop),
            cell('Owner', ShopsTable._owner),
            cell('Category', ShopsTable._category),
            cell('Zone', ShopsTable._zone),
            cell('Status', ShopsTable._status),
            cell('Registered', ShopsTable._registered),
            const SizedBox(width: ShopsTable._actionsWidth),
          ],
        ),
      ),
    );
  }
}

class _ShopRow extends StatelessWidget {
  const _ShopRow({required this.shop, required this.onTap});

  final Shop shop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              flex: ShopsTable._shop,
              child: Row(
                children: [
                  AppNetworkImage(
                    url: shop.photoUrl,
                    width: 44,
                    height: 44,
                    radius: AppRadii.smAll,
                    placeholderIcon: shop.category.icon,
                  ),
                  Gaps.h12,
                  Expanded(child: _TwoLines(shop.shopName, shop.email)),
                ],
              ),
            ),
            Expanded(flex: ShopsTable._owner, child: _TwoLines(shop.ownerName, Formatters.mobile(shop.mobile))),
            Expanded(
              flex: ShopsTable._category,
              child: Text(shop.category.label, style: AppTypography.body, overflow: TextOverflow.ellipsis),
            ),
            Expanded(
              flex: ShopsTable._zone,
              child: Text(DeliveryZone.label(shop.zone), style: AppTypography.body),
            ),
            Expanded(
              flex: ShopsTable._status,
              child: Align(
                alignment: Alignment.centerLeft,
                child: ShopStatusBadge(shop: shop),
              ),
            ),
            Expanded(
              flex: ShopsTable._registered,
              child: Text(Formatters.date(shop.createdAt), style: AppTypography.label),
            ),
            SizedBox(
              width: ShopsTable._actionsWidth,
              child: ShopActionsMenu(shop: shop),
            ),
          ],
        ),
      ),
    );
  }
}

class _TwoLines extends StatelessWidget {
  const _TwoLines(this.primary, this.secondary);

  final String primary;
  final String secondary;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(primary, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
      Text(secondary, style: AppTypography.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
    ],
  );
}
