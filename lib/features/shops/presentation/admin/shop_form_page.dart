import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

// TODO(track): placeholder, replaced by the feature implementation.
class ShopFormPage extends StatelessWidget {
  const ShopFormPage({this.shopId, super.key});

  /// Null = create; otherwise edit this shop.
  final String? shopId;
  @override
  Widget build(BuildContext context) => const EmptyState(icon: Icons.construction_rounded, title: 'Shop form');
}
