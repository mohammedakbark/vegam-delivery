import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/constants/product_category.dart';
import 'package:vegham_delivery/core/constants/product_unit.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/core/utils/input_formatters.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/core/utils/validators.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/domain/product_draft.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_form_controller.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/my_shop_provider.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/owner_actions.dart';

/// The add / edit product form. Controllers are initialised once from
/// [initial], so live updates of the product do not overwrite the user's edits.
class ProductFormView extends ConsumerStatefulWidget {
  const ProductFormView({required this.onSaved, super.key, this.initial});

  /// Null = create a new product.
  final Product? initial;

  /// Called after a successful save (e.g. to close the page).
  final VoidCallback onSaved;

  // Stable keys for tests and for focusing fields.
  static const Key nameKey = Key('product-name');
  static const Key sellingPriceKey = Key('product-selling-price');
  static const Key offerPriceKey = Key('product-offer-price');
  static const Key quantityKey = Key('product-quantity');
  static const Key saveKey = Key('product-save');

  @override
  ConsumerState<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends ConsumerState<ProductFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _sellingPrice;
  late final TextEditingController _offerPrice;
  late final TextEditingController _quantity;
  late final TextEditingController _description;
  ProductCategory? _category;
  ProductUnit? _unit;
  late bool _isAvailable;

  /// Newly picked image (not uploaded yet).
  PickedImage? _newImage;

  /// The user removed the stored image.
  bool _removeImage = false;

  /// The user changed something: leaving now asks before discarding it.
  bool _dirty = false;

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  /// Back was pressed with unsaved changes: confirm, then leave.
  Future<void> _confirmDiscard(bool didPop, Object? result) async {
    if (didPop) return;
    final discard = await showConfirmDialog(
      context,
      title: 'Discard changes?',
      message: 'What you entered for this product will be lost.',
      confirmLabel: 'Discard',
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _name = TextEditingController(text: p?.name);
    _sellingPrice = TextEditingController(text: p == null ? null : Formatters.trimNumber(p.sellingPrice));
    _offerPrice = TextEditingController(text: p?.offerPrice == null ? null : Formatters.trimNumber(p!.offerPrice!));
    _quantity = TextEditingController(text: p == null ? null : Formatters.trimNumber(p.quantity));
    _description = TextEditingController(text: p?.description);
    _category = p?.category;
    _unit = p?.unit;
    _isAvailable = p?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _sellingPrice.dispose();
    _offerPrice.dispose();
    _quantity.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    final image = await pickImageOrToast(context, ref, fromCamera: fromCamera);
    if (image != null && mounted) {
      setState(() {
        _newImage = image;
        _dirty = true;
      });
    }
  }

  void _clearImage() => setState(() {
    _newImage = null;
    _removeImage = true;
    _dirty = true;
  });

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final shopId = widget.initial?.shopId ?? ref.read(myShopProvider).value?.id;
    if (shopId == null) {
      AppToast.error(context, 'Your shop is not available right now. Please try again.');
      return;
    }
    final offer = _offerPrice.text.trim();
    final draft = ProductDraft(
      name: _name.text,
      category: _category!,
      sellingPrice: double.parse(_sellingPrice.text.trim()),
      offerPrice: offer.isEmpty ? null : double.parse(offer),
      unit: _unit!,
      quantity: double.parse(_quantity.text.trim()),
      description: _description.text,
      isAvailable: _isAvailable,
    );

    final ok = await ref
        .read(productFormControllerProvider.notifier)
        .save(
          shopId: shopId,
          draft: draft,
          original: widget.initial,
          newImage: _newImage,
          removeImage: _removeImage,
        );
    if (!ok || !mounted) return;
    AppToast.success(context, _isEditing ? 'Product updated' : 'Product added');
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    listenForMutationErrors(ref, context, productFormControllerProvider);
    final isSaving = ref.watch(productFormControllerProvider).isLoading;
    final storedImageUrl = _removeImage ? null : widget.initial?.imageUrl;

    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: _confirmDiscard,
      child: Form(
        key: _formKey,
        onChanged: _markDirty,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ImagePickerField(
                label: 'Product image',
                bytes: _newImage?.bytes,
                imageUrl: storedImageUrl,
                placeholderIcon: _category?.icon ?? Icons.add_photo_alternate_outlined,
                onPickCamera: isSaving ? null : () => _pickImage(fromCamera: true),
                onPickGallery: isSaving ? null : () => _pickImage(fromCamera: false),
                onRemove: isSaving ? null : _clearImage,
              ),
              Gaps.v24,
              AppTextField(
                key: ProductFormView.nameKey,
                label: 'Product name',
                controller: _name,
                hint: 'e.g. Matta Rice',
                isRequired: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: Validators.productName,
              ),
              Gaps.v16,
              AppDropdownField<ProductCategory>(
                label: 'Category',
                hint: 'Choose a category',
                isRequired: true,
                value: _category,
                options: [for (final c in ProductCategory.values) DropdownOption(c, c.label, icon: c.icon)],
                onChanged: (value) => setState(() => _category = value),
                validator: (value) => value == null ? 'Select a category' : null,
              ),
              Gaps.v16,
              AppTextField(
                key: ProductFormView.sellingPriceKey,
                label: 'Selling price',
                controller: _sellingPrice,
                hint: '0.00',
                isRequired: true,
                prefixText: '₹ ',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                inputFormatters: AppInputFormatters.decimal(),
                validator: Validators.sellingPrice,
                // Rebuild so the offer price re-validates against the new value.
                onChanged: (_) => setState(() {}),
              ),
              Gaps.v16,
              AppTextField(
                key: ProductFormView.offerPriceKey,
                label: 'Offer price',
                controller: _offerPrice,
                hint: 'Optional',
                helper: 'Leave empty if there is no discount',
                prefixText: '₹ ',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                inputFormatters: AppInputFormatters.decimal(),
                validator: (value) => Validators.offerPrice(value, sellingPrice: _sellingPrice.text),
              ),
              Gaps.v16,
              AppDropdownField<ProductUnit>(
                label: 'Unit',
                hint: 'Choose a unit',
                isRequired: true,
                value: _unit,
                options: [for (final u in ProductUnit.values) DropdownOption(u, '${u.label} (${u.short})')],
                onChanged: (value) => setState(() => _unit = value),
                validator: (value) => value == null ? 'Select a unit' : null,
              ),
              Gaps.v16,
              AppTextField(
                key: ProductFormView.quantityKey,
                label: 'Stock quantity',
                controller: _quantity,
                hint: '0',
                isRequired: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                inputFormatters: AppInputFormatters.decimal(),
                validator: Validators.quantity,
                suffix: _unit == null ? null : _UnitSuffix(unit: _unit!),
              ),
              Gaps.v16,
              AppTextField(
                label: 'Description',
                controller: _description,
                hint: 'Variety, origin, pack size… (optional)',
                maxLines: 4,
                minLines: 3,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                validator: Validators.description,
              ),
              Gaps.v16,
              AppSwitchTile(
                title: 'Available for sale',
                subtitle: _isAvailable ? 'Customers can order this product' : 'Shown as out of stock',
                icon: Icons.storefront_outlined,
                value: _isAvailable,
                onChanged: isSaving
                    ? null
                    : (value) => setState(() {
                        _isAvailable = value;
                        _dirty = true;
                      }),
              ),
              Gaps.v32,
              AppButton(
                key: ProductFormView.saveKey,
                label: _isEditing ? 'Save changes' : 'Add product',
                icon: Icons.check_rounded,
                size: AppButtonSize.large,
                expand: true,
                isLoading: isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitSuffix extends StatelessWidget {
  const _UnitSuffix({required this.unit});

  final ProductUnit unit;

  @override
  Widget build(BuildContext context) {
    return Center(
      widthFactor: 1,
      child: Padding(
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        child: Text(unit.short, style: AppTypography.label),
      ),
    );
  }
}
