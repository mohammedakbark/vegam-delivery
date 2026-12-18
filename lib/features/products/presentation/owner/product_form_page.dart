import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/products/presentation/owner/owner_products_provider.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_form_view.dart';

/// Add (no [productId]) or edit a product of the owner's shop.
class ProductFormPage extends StatelessWidget {
  const ProductFormPage({this.productId, super.key});

  /// Null = create; otherwise edit this product.
  final String? productId;

  bool get _isEditing => productId != null;

  /// Back to wherever the form was opened from (or the list after a deep link).
  static void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ShopRoutes.products);
    }
  }

  /// The header back arrow behaves like the system back gesture, so the
  /// form's unsaved-changes guard (a PopScope) gets a say.
  static void _back(BuildContext context) {
    if (context.canPop()) {
      unawaited(Navigator.of(context).maybePop());
    } else {
      context.go(ShopRoutes.products);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GreenHeaderScaffold(
      onBack: () => _back(context),
      pageTitle: _isEditing ? 'Edit product' : 'Add product',
      pageSubtitle: _isEditing ? null : 'Fields marked * are required',
      body: _isEditing
          ? _EditBody(productId: productId!, onSaved: () => _close(context))
          : ProductFormView(onSaved: () => _close(context)),
    );
  }
}

class _EditBody extends ConsumerWidget {
  const _EditBody({required this.productId, required this.onSaved});

  final String productId;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(ownerProductsProvider);
    return AsyncValueView(
      value: products,
      onRetry: () => ref.invalidate(ownerProductsProvider),
      data: (items) {
        final product = items.where((p) => p.id == productId).firstOrNull;
        if (product == null) {
          return EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Product not found',
            message: 'It may have been deleted.',
            action: AppButton(
              label: 'Back to products',
              variant: AppButtonVariant.secondary,
              onPressed: () => context.go(ShopRoutes.products),
            ),
          );
        }
        // Keyed by id: the form state survives live updates of the same product.
        return ProductFormView(key: ValueKey(product.id), initial: product, onSaved: onSaved);
      },
    );
  }
}
