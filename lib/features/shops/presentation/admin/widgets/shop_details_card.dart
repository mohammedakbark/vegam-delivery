import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/features/location/domain/geo_point.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_status_badge.dart';

/// Everything the admin needs to review a shop: status, owner contact,
/// category, zone, address and GPS (with a Google Maps link).
class ShopDetailsCard extends StatelessWidget {
  const ShopDetailsCard({required this.shop, super.key});

  final Shop shop;

  Future<void> _openMaps(BuildContext context) async {
    final uri = GeoPoint(shop.latitude, shop.longitude).mapsUri;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) AppToast.error(context, 'Could not open Google Maps.');
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusLine(shop: shop),
          if (shop.isRejected && (shop.rejectionReason?.isNotEmpty ?? false)) ...[
            Gaps.v12,
            _Note(
              icon: Icons.report_gmailerrorred_rounded,
              color: AppColors.danger,
              background: AppColors.dangerBg,
              text: 'Rejection reason: ${shop.rejectionReason}',
            ),
          ],
          if (shop.ownerId == null) ...[
            Gaps.v12,
            const _Note(
              icon: Icons.admin_panel_settings_outlined,
              color: AppColors.info,
              background: AppColors.infoBg,
              text: 'Added by an admin. This shop has no owner login.',
            ),
          ],
          Gaps.v12,
          const Divider(color: AppColors.border),
          Gaps.v4,
          InfoRow(icon: Icons.person_outline_rounded, label: 'Owner', value: shop.ownerName),
          InfoRow(icon: Icons.phone_outlined, label: 'Mobile', value: Formatters.mobile(shop.mobile)),
          InfoRow(icon: Icons.mail_outline_rounded, label: 'Email', value: shop.email),
          InfoRow(icon: shop.category.icon, label: 'Category', value: shop.category.label),
          InfoRow(icon: Icons.route_outlined, label: 'Delivery zone', value: DeliveryZone.label(shop.zone)),
          InfoRow(icon: Icons.place_outlined, label: 'Address', value: shop.address),
          InfoRow(
            icon: Icons.my_location_rounded,
            label: 'GPS location',
            value: Formatters.coordinates(shop.latitude, shop.longitude),
            trailing: AppButton(
              label: 'Open in Maps',
              icon: Icons.open_in_new_rounded,
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.small,
              onPressed: () => _openMaps(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.shop});

  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final reviewed = shop.reviewedAt;
    final caption = switch (shop) {
      _ when shop.isPending => 'Waiting for review',
      _ when reviewed == null => null,
      _ when shop.isRejected => 'Rejected on ${Formatters.dateTime(reviewed)}',
      _ => 'Reviewed on ${Formatters.dateTime(reviewed)}',
    };
    return Row(
      children: [
        const Text('Status', style: AppTypography.headline),
        Gaps.h12,
        ShopStatusBadge(shop: shop),
        Gaps.h12,
        // Expanded (not Spacer + Flexible, which split the room in half and
        // wrapped the time onto a second line).
        Expanded(
          child: caption == null
              ? const SizedBox.shrink()
              : Text(caption, style: AppTypography.caption, textAlign: TextAlign.end),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.color, required this.background, required this.text});

  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: background, borderRadius: AppRadii.mdAll),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          Gaps.h8,
          Expanded(
            child: Text(text, style: AppTypography.label.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}
