import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/location/data/location_providers.dart';
import 'package:vegham_delivery/features/location/domain/geo_point.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/owner_actions.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/owner_details_step.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/photo_location_step.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/registration_nav_bar.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/registration_step.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/review_step.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/shop_details_step.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/shop_registration_controller.dart';

/// Owner onboarding wizard: owner → shop → photo & GPS → review.
///
/// Each step validates before moving on. Submitting uploads the photo and
/// creates the shop as *pending*; the router then shows the status screen.
/// The entered values live here, so moving back and forth keeps them.
class ShopRegistrationPage extends ConsumerStatefulWidget {
  const ShopRegistrationPage({super.key});

  @override
  ConsumerState<ShopRegistrationPage> createState() => _ShopRegistrationPageState();
}

class _ShopRegistrationPageState extends ConsumerState<ShopRegistrationPage> {
  final _ownerFormKey = GlobalKey<FormState>();
  final _shopFormKey = GlobalKey<FormState>();
  final _ownerName = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _shopName = TextEditingController();
  final _address = TextEditingController();

  RegistrationStep _step = RegistrationStep.owner;
  ShopCategory? _category;
  int? _zone;
  PickedImage? _photo;
  GeoPoint? _location;
  bool _isLocating = false;
  LocationFailure? _locationFailure;

  /// Show "required" errors on the photo/location step after a Continue attempt.
  bool _showMediaErrors = false;

  /// Set after a successful submit: keeps the button busy until the router moves on.
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    // Prefill the contact email with the account email (still editable).
    ref.listenManual(currentUserProvider, (_, next) {
      final email = next.value?.email;
      if (email != null && _email.text.isEmpty) _email.text = email;
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _ownerName.dispose();
    _mobile.dispose();
    _email.dispose();
    _shopName.dispose();
    _address.dispose();
    super.dispose();
  }

  // ---- Navigation -----------------------------------------------------------

  void _continue() {
    FocusScope.of(context).unfocus();
    switch (_step) {
      case RegistrationStep.owner:
        if (!_ownerFormKey.currentState!.validate()) return;
      case RegistrationStep.shop:
        if (!_shopFormKey.currentState!.validate()) return;
      case RegistrationStep.media:
        if (_photo == null || _location == null) {
          setState(() => _showMediaErrors = true);
          return;
        }
      case RegistrationStep.review:
        unawaited(_submit());
        return;
    }
    setState(() => _step = _step.next);
  }

  void _back() {
    FocusScope.of(context).unfocus();
    setState(() => _step = _step.previous);
  }

  void _goTo(RegistrationStep step) => setState(() => _step = step);

  // ---- Photo & location -----------------------------------------------------

  Future<void> _pickPhoto({required bool fromCamera}) async {
    final image = await pickImageOrToast(context, ref, fromCamera: fromCamera);
    if (image != null && mounted) setState(() => _photo = image);
  }

  Future<void> _captureLocation() async {
    setState(() {
      _isLocating = true;
      _locationFailure = null;
    });
    try {
      final point = await ref.read(locationRepositoryProvider).currentPosition();
      if (mounted) setState(() => _location = point);
    } on LocationFailure catch (failure) {
      if (mounted) setState(() => _locationFailure = failure);
    } on AppFailure catch (failure) {
      if (mounted) AppToast.error(context, failure.message);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  /// A fix-it action for location errors the user can resolve in settings.
  (String, VoidCallback)? _locationFix() {
    final repo = ref.read(locationRepositoryProvider);
    return switch (_locationFailure?.reason) {
      LocationFailureReason.deniedForever => ('Open settings', () => unawaited(repo.openAppSettings())),
      LocationFailureReason.serviceDisabled => ('Turn on GPS', () => unawaited(repo.openLocationSettings())),
      _ => null,
    };
  }

  String? get _locationError {
    if (_locationFailure != null) return _locationFailure!.message;
    if (_showMediaErrors && _location == null) return 'Capture your shop location to continue';
    return null;
  }

  // ---- Submit ---------------------------------------------------------------

  /// Null until every step has its required values.
  ShopDraft? _draft() {
    final category = _category;
    final zone = _zone;
    final location = _location;
    if (category == null || zone == null || location == null) return null;
    return ShopDraft(
      ownerName: _ownerName.text,
      shopName: _shopName.text,
      mobile: Formatters.toE164(_mobile.text),
      email: _email.text,
      category: category,
      address: _address.text,
      zone: zone,
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }

  Future<void> _submit() async {
    final draft = _draft();
    final photo = _photo;
    if (draft == null || photo == null) return;
    final ok = await ref.read(shopRegistrationControllerProvider.notifier).submit(draft: draft, photo: photo);
    if (!ok || !mounted) return;
    setState(() => _submitted = true);
    AppToast.success(context, 'Shop submitted for approval');
  }

  // ---- UI -------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    listenForMutationErrors(ref, context, shopRegistrationControllerProvider);
    listenForMutationErrors(ref, context, authControllerProvider);
    final isSubmitting = ref.watch(shopRegistrationControllerProvider).isLoading || _submitted;
    final stepCount = RegistrationStep.values.length;

    return PopScope(
      canPop: _step.isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !isSubmitting) _back();
      },
      child: GreenHeaderScaffold(
        headerActions: [
          AppIconButton(
            icon: Icons.logout_rounded,
            tooltip: 'Sign out',
            variant: AppIconButtonVariant.onDark,
            onPressed: isSubmitting
                ? null
                : () => confirmSignOut(context, ref, message: 'The details you entered will not be saved.'),
          ),
        ],
        pageTitle: 'Register your shop',
        pageSubtitle: 'Step ${_step.number} of $stepCount · ${_step.title}',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, 0),
              child: StepProgressBar(stepCount: stepCount, currentStep: _step.index),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [...previous, ?current],
                ),
                child: SingleChildScrollView(
                  key: ValueKey(_step),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.xxl),
                  child: _buildStep(),
                ),
              ),
            ),
            RegistrationNavBar(
              showBack: !_step.isFirst,
              primaryLabel: _step.isLast ? 'Submit for approval' : 'Continue',
              primaryIcon: _step.isLast ? Icons.send_rounded : null,
              isLoading: isSubmitting,
              onBack: _back,
              onPrimary: _continue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case RegistrationStep.owner:
        return OwnerDetailsStep(formKey: _ownerFormKey, ownerName: _ownerName, mobile: _mobile, email: _email);
      case RegistrationStep.shop:
        return ShopDetailsStep(
          formKey: _shopFormKey,
          shopName: _shopName,
          address: _address,
          category: _category,
          zone: _zone,
          onCategoryChanged: (value) => setState(() => _category = value),
          onZoneChanged: (value) => setState(() => _zone = value),
        );
      case RegistrationStep.media:
        final fix = _locationFix();
        final location = _location;
        return PhotoLocationStep(
          photo: _photo,
          photoError: _showMediaErrors && _photo == null ? 'Add a photo of your shop to continue' : null,
          onPickCamera: () => _pickPhoto(fromCamera: true),
          onPickGallery: () => _pickPhoto(fromCamera: false),
          onRemovePhoto: () => setState(() => _photo = null),
          location: location,
          isLocating: _isLocating,
          locationError: _locationError,
          locationActionLabel: fix?.$1,
          onLocationAction: fix?.$2,
          onCaptureLocation: _captureLocation,
          onOpenMap: location == null ? null : () => openInMaps(context, location),
        );
      case RegistrationStep.review:
        final draft = _draft();
        final photo = _photo;
        // Unreachable in practice: earlier steps guarantee both.
        if (draft == null || photo == null) return const SizedBox.shrink();
        return ReviewStep(
          draft: draft,
          photo: photo,
          onEdit: _goTo,
          onOpenMap: () => openInMaps(context, GeoPoint(draft.latitude, draft.longitude)),
        );
    }
  }
}
