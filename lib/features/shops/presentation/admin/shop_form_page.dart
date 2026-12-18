import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/core/utils/input_formatters.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/core/utils/validators.dart';
import 'package:vegham_delivery/features/location/data/location_providers.dart';
import 'package:vegham_delivery/features/media/data/media_providers.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/admin_shop_providers.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_admin_controllers.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/form_field_grid.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/form_section_card.dart';

/// Add a shop (approved + active, no owner login) or edit an existing one.
class ShopFormPage extends ConsumerWidget {
  const ShopFormPage({this.shopId, super.key});

  /// Null = create; otherwise edit this shop.
  final String? shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = shopId;
    if (id == null) return const _ShopFormView();

    final shop = ref.watch(adminShopProvider(id));
    // Prefilled once: later realtime updates don't overwrite the admin's edits.
    if (shop.hasValue) return _ShopFormView(key: ValueKey(id), initial: shop.requireValue);
    return AdminPage(
      title: 'Edit shop',
      onBack: () => context.go(AdminRoutes.shop(id)),
      child: AsyncValueView<Shop>(
        value: shop,
        onRetry: () => ref.invalidate(adminShopProvider(id)),
        loading: const Skeleton(height: 480, radius: AppRadii.lgAll),
        data: (_) => const SizedBox.shrink(),
      ),
    );
  }
}

class _ShopFormView extends ConsumerStatefulWidget {
  const _ShopFormView({super.key, this.initial});

  final Shop? initial;

  @override
  ConsumerState<_ShopFormView> createState() => _ShopFormViewState();
}

class _ShopFormViewState extends ConsumerState<_ShopFormView> {
  final _formKey = GlobalKey<FormState>();

  /// Latest server copy (id, current photo). Fields are prefilled from it once.
  Shop? get _initial => widget.initial;

  late final TextEditingController _ownerName;
  late final TextEditingController _mobile;
  late final TextEditingController _email;
  late final TextEditingController _shopName;
  late final TextEditingController _address;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  ShopCategory? _category;
  int? _zone;

  PickedImage? _photo;
  bool _photoRemoved = false;
  bool _locating = false;
  String? _locationError;

  bool get _isEdit => _initial != null;

  @override
  void initState() {
    super.initState();
    final shop = _initial;
    _ownerName = TextEditingController(text: shop?.ownerName);
    _mobile = TextEditingController(text: shop == null ? null : Formatters.toNational(shop.mobile));
    _email = TextEditingController(text: shop?.email);
    _shopName = TextEditingController(text: shop?.shopName);
    _address = TextEditingController(text: shop?.address);
    _latitude = TextEditingController(text: shop?.latitude.toString());
    _longitude = TextEditingController(text: shop?.longitude.toString());
    _category = shop?.category;
    _zone = shop?.zone;
  }

  @override
  void dispose() {
    for (final c in [_ownerName, _mobile, _email, _shopName, _address, _latitude, _longitude]) {
      c.dispose();
    }
    super.dispose();
  }

  void _back() => context.go(_isEdit ? AdminRoutes.shop(_initial!.id) : AdminRoutes.shops);

  Future<void> _pickPhoto() async {
    try {
      final picked = await ref.read(imageRepositoryProvider).pick();
      if (picked == null || !mounted) return;
      setState(() {
        _photo = picked;
        _photoRemoved = false;
      });
    } on AppFailure catch (error) {
      if (mounted) AppToast.error(context, error.message);
    }
  }

  void _removePhoto() => setState(() {
    _photo = null;
    _photoRemoved = true;
  });

  Future<void> _useMyLocation() async {
    setState(() {
      _locating = true;
      _locationError = null;
    });
    try {
      final point = await ref.read(locationRepositoryProvider).currentPosition();
      if (!mounted) return;
      _latitude.text = point.latitude.toStringAsFixed(6);
      _longitude.text = point.longitude.toStringAsFixed(6);
    } on AppFailure catch (error) {
      if (mounted) setState(() => _locationError = error.message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      AppToast.error(context, 'Please fix the highlighted fields.');
      return;
    }
    final draft = ShopDraft(
      ownerName: _ownerName.text,
      shopName: _shopName.text,
      mobile: Formatters.toE164(_mobile.text),
      email: _email.text,
      category: _category!,
      address: _address.text,
      zone: _zone!,
      latitude: double.parse(_latitude.text.trim()),
      longitude: double.parse(_longitude.text.trim()),
    );
    final editor = ref.read(shopEditorProvider.notifier);
    final initial = _initial;
    final saved = initial == null
        ? await editor.create(draft, photo: _photo)
        : await editor.edit(
            initial.id,
            draft,
            photo: _photo,
            removePhoto: _photoRemoved,
            currentPhotoUrl: initial.photoUrl,
          );
    if (saved == null || !mounted) return;
    AppToast.success(context, initial == null ? '${saved.shopName} was added and is live' : 'Changes saved');
    context.go(AdminRoutes.shop(saved.id));
  }

  @override
  Widget build(BuildContext context) {
    listenForMutationErrors(ref, context, shopEditorProvider);
    final saving = ref.watch(shopEditorProvider.select((s) => s.isLoading));

    return AdminPage(
      title: _isEdit ? 'Edit shop' : 'Add shop',
      subtitle: _isEdit ? _initial!.shopName : 'Onboard a shop on behalf of its owner',
      onBack: _back,
      maxWidth: 960,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_isEdit) ...[
              const _InfoBanner('Shops added here are approved and active immediately, and have no owner login.'),
              Gaps.v20,
            ],
            FormSectionCard(
              title: 'Owner',
              icon: Icons.person_outline_rounded,
              child: FormFieldGrid(
                fields: [
                  GridField(
                    AppTextField(
                      label: 'Owner name',
                      controller: _ownerName,
                      isRequired: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      validator: (v) => Validators.personName(v, field: 'Owner name'),
                    ),
                  ),
                  GridField(
                    AppTextField(
                      label: 'Mobile number',
                      controller: _mobile,
                      isRequired: true,
                      prefixText: '+91 ',
                      hint: '98470 12345',
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: AppInputFormatters.digits(length: 10),
                      autofillHints: const [AutofillHints.telephoneNumberNational],
                      validator: Validators.indianMobile,
                    ),
                  ),
                  GridField(
                    AppTextField(
                      label: 'Email',
                      controller: _email,
                      isRequired: true,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: Validators.email,
                    ),
                  ),
                ],
              ),
            ),
            Gaps.v20,
            FormSectionCard(
              title: 'Shop',
              icon: Icons.storefront_outlined,
              child: FormFieldGrid(
                fields: [
                  GridField(
                    AppTextField(
                      label: 'Shop name',
                      controller: _shopName,
                      isRequired: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: Validators.shopName,
                    ),
                  ),
                  GridField(
                    AppDropdownField<ShopCategory>(
                      label: 'Category',
                      hint: 'Select a category',
                      isRequired: true,
                      value: _category,
                      onChanged: (v) => setState(() => _category = v),
                      validator: (v) => v == null ? 'Select a category' : null,
                      options: [for (final c in ShopCategory.values) DropdownOption(c, c.label, icon: c.icon)],
                    ),
                  ),
                  GridField(
                    AppDropdownField<int>(
                      label: 'Delivery zone',
                      hint: 'Select a zone',
                      isRequired: true,
                      value: _zone,
                      onChanged: (v) => setState(() => _zone = v),
                      validator: Validators.zone,
                      options: [for (final z in DeliveryZone.all) DropdownOption(z, DeliveryZone.label(z))],
                    ),
                  ),
                  GridField(
                    AppTextField(
                      label: 'Address',
                      controller: _address,
                      isRequired: true,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      autofillHints: const [AutofillHints.fullStreetAddress],
                      validator: Validators.address,
                    ),
                    fullWidth: true,
                  ),
                ],
              ),
            ),
            Gaps.v20,
            FormSectionCard(
              title: 'Location',
              subtitle: 'GPS coordinates in decimal degrees.',
              icon: Icons.my_location_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FormFieldGrid(
                    fields: [
                      GridField(_coordinateField('Latitude', _latitude, '9.981600', Validators.latitude)),
                      GridField(_coordinateField('Longitude', _longitude, '76.280800', Validators.longitude)),
                    ],
                  ),
                  Gaps.v16,
                  AppButton(
                    label: 'Use my current location',
                    icon: Icons.gps_fixed_rounded,
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.small,
                    isLoading: _locating,
                    onPressed: saving ? null : _useMyLocation,
                  ),
                  if (_locationError != null) ...[
                    Gaps.v8,
                    Text(_locationError!, style: AppTypography.caption.copyWith(color: AppColors.danger)),
                  ],
                ],
              ),
            ),
            Gaps.v20,
            FormSectionCard(
              title: 'Shop photo',
              subtitle: 'Optional. JPG, PNG or WebP up to 5 MB.',
              icon: Icons.photo_outlined,
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: ImagePickerField(
                    label: 'Photo',
                    bytes: _photo?.bytes,
                    imageUrl: _photoRemoved ? null : _initial?.photoUrl,
                    placeholderIcon: _category?.icon ?? Icons.add_photo_alternate_outlined,
                    onPickGallery: saving ? null : _pickPhoto,
                    onRemove: saving ? null : _removePhoto,
                  ),
                ),
              ),
            ),
            Gaps.v24,
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                AppButton(
                  label: 'Cancel',
                  variant: AppButtonVariant.secondary,
                  onPressed: saving ? null : _back,
                ),
                AppButton(
                  label: _isEdit ? 'Save changes' : 'Add shop',
                  icon: Icons.check_rounded,
                  isLoading: saving,
                  onPressed: _save,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _coordinateField(
    String label,
    TextEditingController controller,
    String hint,
    FormFieldValidator<String> validator,
  ) => AppTextField(
    label: label,
    controller: controller,
    hint: hint,
    isRequired: true,
    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
    inputFormatters: AppInputFormatters.coordinate(),
    validator: validator,
  );
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(color: AppColors.infoBg, borderRadius: AppRadii.mdAll),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 20, color: AppColors.info),
          Gaps.h12,
          Expanded(
            child: Text(text, style: AppTypography.label.copyWith(color: AppColors.info)),
          ),
        ],
      ),
    );
  }
}
