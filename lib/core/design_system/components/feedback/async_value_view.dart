import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/design_system/components/feedback/error_state.dart';
import 'package:vegham_delivery/core/design_system/components/feedback/skeleton.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';

/// Renders an [AsyncValue] consistently: skeleton while loading, error with
/// retry on failure, [data] otherwise. Keeps showing previous data while a
/// refresh is in flight (no flicker on realtime updates).
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    required this.value,
    required this.data,
    super.key,
    this.loading,
    this.onRetry,
    this.compact = false,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget? loading;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return data(value.requireValue);
    if (value.hasError) {
      return ErrorState(message: messageFor(value.error!), onRetry: onRetry, compact: compact);
    }
    return loading ?? const SkeletonList();
  }

  /// User-safe message for any error (AppFailure carries one already).
  static String messageFor(Object error) =>
      error is AppFailure ? error.message : 'Something went wrong. Please try again.';
}
