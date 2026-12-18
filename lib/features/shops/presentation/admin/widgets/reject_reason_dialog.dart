import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/validators.dart';

/// Asks for an optional rejection reason, which the owner sees in the shop
/// app. Resolves to the reason ('' when left blank), or null when cancelled.
class RejectReasonDialog extends StatefulWidget {
  const RejectReasonDialog({required this.shopName, super.key});

  final String shopName;

  static Future<String?> show(BuildContext context, {required String shopName}) => showDialog<String>(
    context: context,
    builder: (_) => RejectReasonDialog(shopName: shopName),
  );

  @override
  State<RejectReasonDialog> createState() => _RejectReasonDialogState();
}

class _RejectReasonDialogState extends State<RejectReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_reason.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: 'Reject ${widget.shopName}?',
      subtitle: 'The owner will see this reason in the shop app.',
      content: Form(
        key: _formKey,
        child: AppTextField(
          label: 'Reason (optional)',
          controller: _reason,
          hint: 'e.g. The shop photo is unclear',
          maxLines: 3,
          maxLength: 300,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.rejectionReason,
        ),
      ),
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(label: 'Reject', variant: AppButtonVariant.danger, onPressed: _submit),
      ],
    );
  }
}
