import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

/// A field in a [FormFieldGrid]; [fullWidth] spans both columns.
class GridField {
  const GridField(this.child, {this.fullWidth = false});

  final Widget child;
  final bool fullWidth;
}

/// Lays form fields out in two columns when there is room, one otherwise.
class FormFieldGrid extends StatelessWidget {
  const FormFieldGrid({required this.fields, super.key});

  final List<GridField> fields;

  /// Content width from which two columns fit comfortably.
  static const double twoColumnMinWidth = 600;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final twoColumns = width >= twoColumnMinWidth;
        final half = (width - AppSpacing.xl) / 2;
        return Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.lg,
          children: [
            for (final field in fields)
              SizedBox(width: twoColumns && !field.fullWidth ? half : width, child: field.child),
          ],
        );
      },
    );
  }
}
