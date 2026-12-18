import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/registration_step.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/step_intro.dart';

/// Step 4: everything the owner entered, with a jump back to each section.
class ReviewStep extends StatelessWidget {
  const ReviewStep({
    required this.draft,
    required this.photo,
    required this.onEdit,
    super.key,
    this.onOpenMap,
  });

  final ShopDraft draft;
  final PickedImage photo;
  final ValueChanged<RegistrationStep> onEdit;
  final VoidCallback? onOpenMap;

  static const double _photoAspectRatio = 16 / 9;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepIntro(
          icon: Icons.fact_check_outlined,
          title: 'Review and submit',
          message: 'Check your details before sending them for approval.',
        ),
        Gaps.v24,
        ClipRRect(
          borderRadius: AppRadii.lgAll,
          child: AspectRatio(
            aspectRatio: _photoAspectRatio,
            child: Image.memory(photo.bytes, fit: BoxFit.cover, gaplessPlayback: true),
          ),
        ),
        Gaps.v16,
        _ReviewSection(
          title: 'Owner',
          onEdit: () => onEdit(RegistrationStep.owner),
          children: [
            InfoRow(icon: Icons.person_outline_rounded, label: 'Owner name', value: draft.ownerName.trim()),
            InfoRow(icon: Icons.phone_outlined, label: 'Mobile', value: Formatters.mobile(draft.mobile)),
            InfoRow(icon: Icons.mail_outline_rounded, label: 'Email', value: draft.email.trim()),
          ],
        ),
        Gaps.v16,
        _ReviewSection(
          title: 'Shop',
          onEdit: () => onEdit(RegistrationStep.shop),
          children: [
            InfoRow(icon: Icons.storefront_outlined, label: 'Shop name', value: draft.shopName.trim()),
            InfoRow(icon: draft.category.icon, label: 'Category', value: draft.category.label),
            InfoRow(
              icon: Icons.local_shipping_outlined,
              label: 'Delivery zone',
              value: DeliveryZone.label(draft.zone),
            ),
            InfoRow(icon: Icons.place_outlined, label: 'Address', value: draft.address.trim()),
          ],
        ),
        Gaps.v16,
        _ReviewSection(
          title: 'Location',
          onEdit: () => onEdit(RegistrationStep.media),
          children: [
            InfoRow(
              icon: Icons.my_location_rounded,
              label: 'GPS',
              value: Formatters.coordinates(draft.latitude, draft.longitude),
              trailing: onOpenMap == null
                  ? null
                  : AppIconButton(icon: Icons.map_outlined, tooltip: 'View on map', onPressed: onOpenMap),
            ),
          ],
        ),
        Gaps.v16,
        const _ApprovalNotice(),
      ],
    );
  }
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.title, required this.onEdit, required this.children});

  final String title;
  final VoidCallback onEdit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.headline)),
              AppButton(
                label: 'Edit',
                icon: Icons.edit_outlined,
                variant: AppButtonVariant.ghost,
                size: AppButtonSize.small,
                onPressed: onEdit,
              ),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}

class _ApprovalNotice extends StatelessWidget {
  const _ApprovalNotice();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      color: AppColors.primaryTint,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, color: AppColors.primary),
          Gaps.h12,
          Expanded(
            child: Text(
              'After you submit, your shop stays pending until an admin approves it. '
              'You can add products as soon as it is approved.',
              style: AppTypography.label,
            ),
          ),
        ],
      ),
    );
  }
}
