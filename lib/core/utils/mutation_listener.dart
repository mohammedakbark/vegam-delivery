import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:vegham_delivery/core/design_system/components/feedback/app_toast.dart';
import 'package:vegham_delivery/core/design_system/components/feedback/async_value_view.dart';

/// Shows a toast whenever a mutation provider (AsyncNotifier) moves into an
/// error state. Call from `build` of a ConsumerWidget/ConsumerState.
void listenForMutationErrors<T>(WidgetRef ref, BuildContext context, ProviderListenable<AsyncValue<T>> provider) {
  ref.listen<AsyncValue<T>>(provider, (previous, next) {
    if (next is AsyncError<T> && previous is! AsyncError<T>) {
      AppToast.error(context, AsyncValueView.messageFor(next.error));
    }
  });
}
