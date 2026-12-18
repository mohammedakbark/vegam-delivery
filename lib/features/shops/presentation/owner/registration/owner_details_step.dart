import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/input_formatters.dart';
import 'package:vegham_delivery/core/utils/validators.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/registration/step_intro.dart';

/// Step 1: who owns the shop and how to reach them.
class OwnerDetailsStep extends StatelessWidget {
  const OwnerDetailsStep({
    required this.formKey,
    required this.ownerName,
    required this.mobile,
    required this.email,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController ownerName;

  /// 10-digit national number (the +91 prefix is fixed in the UI).
  final TextEditingController mobile;
  final TextEditingController email;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StepIntro(
              icon: Icons.person_outline_rounded,
              title: 'Tell us about you',
              message: 'We use these details to contact you about your shop.',
            ),
            Gaps.v24,
            AppTextField(
              label: 'Owner name',
              controller: ownerName,
              hint: 'Full name',
              isRequired: true,
              prefixIcon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: (value) => Validators.personName(value, field: 'Owner name'),
            ),
            Gaps.v16,
            AppTextField(
              label: 'Mobile number',
              controller: mobile,
              hint: '98470 12345',
              isRequired: true,
              prefixIcon: Icons.phone_outlined,
              prefixText: '+91 ',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: AppInputFormatters.digits(length: 10),
              autofillHints: const [AutofillHints.telephoneNumberNational],
              validator: Validators.indianMobile,
            ),
            Gaps.v16,
            AppTextField(
              label: 'Email',
              controller: email,
              hint: 'you@example.com',
              isRequired: true,
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
            ),
          ],
        ),
      ),
    );
  }
}
