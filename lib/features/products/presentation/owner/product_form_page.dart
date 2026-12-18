import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

// TODO(track): placeholder, replaced by the feature implementation.
class ProductFormPage extends StatelessWidget {
  const ProductFormPage({this.productId, super.key});

  /// Null = create; otherwise edit this product.
  final String? productId;
  @override
  Widget build(BuildContext context) => const EmptyState(icon: Icons.construction_rounded, title: 'Product form');
}
