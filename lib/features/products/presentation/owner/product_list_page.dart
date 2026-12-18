import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/presentation/owner/owner_products_provider.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_actions_controller.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_item_actions.dart';
import 'package:vegham_delivery/features/products/presentation/shared/product_card.dart';

enum _StockFilter { all, inStock, outOfStock }

/// The owner's product catalogue: live list with search, stock filter,
/// availability toggle, edit and delete.
class ProductListPage extends ConsumerStatefulWidget {
  const ProductListPage({super.key});

  @override
  ConsumerState<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends ConsumerState<ProductListPage> {
  final _search = TextEditingController();
  String _query = '';
  _StockFilter _filter = _StockFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Product product) {
    final inFilter = switch (_filter) {
      _StockFilter.all => true,
      _StockFilter.inStock => product.isInStock,
      _StockFilter.outOfStock => !product.isInStock,
    };
    if (!inFilter) return false;
    final q = _query.trim().toLowerCase();
    return q.isEmpty || product.name.toLowerCase().contains(q) || product.category.label.toLowerCase().contains(q);
  }

  void _clearFilters() {
    _search.clear();
    setState(() {
      _query = '';
      _filter = _StockFilter.all;
    });
  }

  void _addProduct() => context.push(ShopRoutes.newProduct);

  @override
  Widget build(BuildContext context) {
    listenForMutationErrors(ref, context, productActionsControllerProvider);
    final products = ref.watch(ownerProductsProvider);
    final count = products.value?.length;

    return GreenHeaderScaffold(
      pageTitle: 'Products',
      pageSubtitle: count == null ? null : '$count ${count == 1 ? 'product' : 'products'} in your shop',
      pageAction: AppButton(label: 'Add', icon: Icons.add_rounded, size: AppButtonSize.small, onPressed: _addProduct),
      body: AsyncValueView(
        value: products,
        onRetry: () => ref.invalidate(ownerProductsProvider),
        data: (all) {
          if (all.isEmpty) {
            return EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No products yet',
              message: 'Add your first product so customers can find it.',
              action: AppButton(label: 'Add product', icon: Icons.add_rounded, onPressed: _addProduct),
            );
          }
          final inStock = all.where((p) => p.isInStock).length;
          final visible = all.where(_matches).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SearchField(
                      controller: _search,
                      onChanged: (value) => setState(() => _query = value),
                      onClear: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
                    Gaps.v12,
                    AppSegmentedControl<_StockFilter>(
                      selected: _filter,
                      onChanged: (value) => setState(() => _filter = value),
                      segments: [
                        Segment(_StockFilter.all, 'All', count: all.length),
                        Segment(_StockFilter.inStock, 'In stock', count: inStock),
                        Segment(_StockFilter.outOfStock, 'Out of stock', count: all.length - inStock),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No matching products',
                        message: 'Try a different search or filter.',
                        action: AppButton(
                          label: 'Clear filters',
                          variant: AppButtonVariant.secondary,
                          size: AppButtonSize.small,
                          onPressed: _clearFilters,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          AppSpacing.sm,
                          AppSpacing.xl,
                          AppSpacing.xxxl,
                        ),
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => Gaps.v12,
                        itemBuilder: (context, index) {
                          final product = visible[index];
                          return ProductCard(
                            key: ValueKey(product.id),
                            product: product,
                            onTap: () => context.push(ShopRoutes.editProduct(product.id)),
                            trailing: ProductItemActions(product: product),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged, required this.onClear});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppTypography.body,
      decoration: InputDecoration(
        hintText: 'Search by name or category',
        prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textSecondary),
                onPressed: onClear,
              ),
      ),
    );
  }
}
