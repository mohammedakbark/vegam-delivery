import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';

/// One consistent badge for a shop's workflow state, used by both apps:
/// Pending · Rejected · Active · Inactive.
class ShopStatusBadge extends StatelessWidget {
  const ShopStatusBadge({required this.shop, super.key});

  final Shop shop;

  @override
  Widget build(BuildContext context) => switch (shop.status) {
    ShopStatus.pending => const StatusBadge(label: 'Pending', tone: StatusTone.warning),
    ShopStatus.rejected => const StatusBadge(label: 'Rejected', tone: StatusTone.danger),
    ShopStatus.approved when shop.isActive => const StatusBadge(label: 'Active', tone: StatusTone.success, solid: true),
    ShopStatus.approved => const StatusBadge(label: 'Inactive', tone: StatusTone.neutral),
  };
}
