import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_actions_controller.dart';

/// Trailing controls of a product row: availability switch + actions menu.
class ProductItemActions extends StatelessWidget {
  const ProductItemActions({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AvailabilitySwitch(product: product),
        _ProductMenu(product: product),
      ],
    );
  }
}

/// Optimistic switch: flips immediately, reverts if the server refuses.
/// The live list then confirms the new value.
class _AvailabilitySwitch extends ConsumerStatefulWidget {
  const _AvailabilitySwitch({required this.product});

  final Product product;

  @override
  ConsumerState<_AvailabilitySwitch> createState() => _AvailabilitySwitchState();
}

class _AvailabilitySwitchState extends ConsumerState<_AvailabilitySwitch> {
  bool? _optimistic;
  bool _busy = false;

  @override
  void didUpdateWidget(covariant _AvailabilitySwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Fresh data arrived: the server value wins again.
    if (oldWidget.product.isAvailable != widget.product.isAvailable) _optimistic = null;
  }

  Future<void> _toggle(bool value) async {
    setState(() {
      _optimistic = value;
      _busy = true;
    });
    final ok = await ref
        .read(productActionsControllerProvider.notifier)
        .setAvailability(widget.product, isAvailable: value);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) _optimistic = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final value = _optimistic ?? widget.product.isAvailable;
    return Tooltip(
      message: value ? 'Available: tap to mark out of stock' : 'Out of stock: tap to mark available',
      child: Semantics(
        label: 'Available for sale',
        child: Switch(value: value, onChanged: _busy ? null : _toggle),
      ),
    );
  }
}

enum _ProductAction { edit, delete }

class _ProductMenu extends ConsumerStatefulWidget {
  const _ProductMenu({required this.product});

  final Product product;

  @override
  ConsumerState<_ProductMenu> createState() => _ProductMenuState();
}

class _ProductMenuState extends ConsumerState<_ProductMenu> {
  /// A delete is in flight: show progress in place of the menu (the card
  /// disappears once the live list refreshes).
  bool _deleting = false;

  Product get product => widget.product;

  Future<void> _delete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete product?',
      message: '"${product.name}" will be removed from your shop. This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting = true);
    final ok = await ref.read(productActionsControllerProvider.notifier).delete(product);
    if (!mounted) return;
    setState(() => _deleting = false);
    if (ok) AppToast.success(context, 'Product deleted');
  }

  @override
  Widget build(BuildContext context) {
    if (_deleting) {
      return const SizedBox.square(
        dimension: 48,
        child: Center(
          child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }
    return PopupMenuButton<_ProductAction>(
      tooltip: 'Product actions',
      icon: const Icon(Icons.more_vert_rounded, color: AppColors.textSecondary),
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
      color: AppColors.surface,
      onSelected: (action) {
        switch (action) {
          case _ProductAction.edit:
            unawaited(context.push(ShopRoutes.editProduct(product.id)));
          case _ProductAction.delete:
            unawaited(_delete());
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: _ProductAction.edit,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.edit_outlined),
            title: Text('Edit'),
          ),
        ),
        PopupMenuItem(
          value: _ProductAction.delete,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.delete_outline_rounded, color: AppColors.danger),
            title: Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ),
      ],
    );
  }
}
