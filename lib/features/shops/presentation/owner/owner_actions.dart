import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/location/domain/geo_point.dart';
import 'package:vegham_delivery/features/media/data/media_providers.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';

// Small UI actions shared by the owner screens (registration, status, home,
// products, profile). Each one reports problems with a toast, never a crash.

/// Asks for confirmation, then signs out. The router moves the user to login.
/// Errors surface through `listenForMutationErrors(…, authControllerProvider)`.
Future<void> confirmSignOut(
  BuildContext context,
  WidgetRef ref, {
  String message = 'You will need to sign in again to manage your shop.',
}) async {
  final confirmed = await showConfirmDialog(context, title: 'Sign out?', message: message, confirmLabel: 'Sign out');
  if (!confirmed || !context.mounted) return;
  await ref.read(authControllerProvider.notifier).signOut();
}

/// Opens the camera or the gallery. Null when cancelled or when picking failed
/// (the failure is shown as a toast).
Future<PickedImage?> pickImageOrToast(BuildContext context, WidgetRef ref, {required bool fromCamera}) async {
  try {
    return await ref.read(imageRepositoryProvider).pick(fromCamera: fromCamera);
  } on AppFailure catch (failure) {
    if (context.mounted) AppToast.error(context, failure.message);
    return null;
  }
}

/// Opens [point] in the maps app (or the browser when there is none).
Future<void> openInMaps(BuildContext context, GeoPoint point) async {
  var opened = false;
  try {
    opened = await launchUrl(point.mapsUri, mode: LaunchMode.externalApplication);
  } on Object catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) AppToast.error(context, "Couldn't open maps on this device.");
}
