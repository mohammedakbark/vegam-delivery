import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/validators.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/step_intro.dart';

/// Step 2: the shop itself (name, category, address, delivery zone).
class ShopDetailsStep extends StatelessWidget {
  const ShopDetailsStep({
    required this.formKey,
    required this.shopName,
    required this.address,
    required this.category,
    required this.zone,
    required this.onCategoryChanged,
    required this.onZoneChanged,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController shopName;
  final TextEditingController address;
  final ShopCategory? category;
  final int? zone;
  final ValueChanged<ShopCategory?> onCategoryChanged;
  final ValueChanged<int?> onZoneChanged;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const StepIntro(
            icon: Icons.storefront_outlined,
            title: 'About your shop',
            message: 'Customers and delivery partners will see these details.',
          ),
          Gaps.v24,
          AppTextField(
            label: 'Shop name',
            controller: shopName,
            hint: 'e.g. FreshMart Supermarket',
            isRequired: true,
            prefixIcon: Icons.storefront_outlined,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: Validators.shopName,
          ),
          Gaps.v16,
          AppDropdownField<ShopCategory>(
            label: 'Category',
            hint: 'Choose a category',
            isRequired: true,
            value: category,
            options: [for (final c in ShopCategory.values) DropdownOption(c, c.label, icon: c.icon)],
            onChanged: onCategoryChanged,
            validator: (value) => value == null ? 'Select a category' : null,
          ),
          Gaps.v16,
          AppTextField(
            label: 'Shop address',
            controller: address,
            hint: 'Building, street, area, city and PIN code',
            isRequired: true,
            maxLines: 3,
            minLines: 2,
            keyboardType: TextInputType.streetAddress,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.address,
          ),
          Gaps.v16,
          AppDropdownField<int>(
            label: 'Delivery zone',
            hint: 'Choose a zone',
            isRequired: true,
            value: zone,
            options: [
              for (final z in DeliveryZone.all)
                DropdownOption(z, DeliveryZone.label(z), icon: Icons.local_shipping_outlined),
            ],
            onChanged: onZoneChanged,
            validator: Validators.zone,
          ),
        ],
      ),
    );
  }
}
