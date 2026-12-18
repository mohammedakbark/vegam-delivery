import 'package:vegham_delivery/core/models/paged_result.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/domain/shop_filter.dart';

/// Shop data access. Implementations throw `AppFailure` on error.
///
/// Authorisation is enforced by the database (RLS + guard trigger); these
/// methods simply fail with a `PermissionFailure` when called by the wrong role.
abstract interface class ShopRepository {
  // ---- Shop owner -----------------------------------------------------------

  /// Live view of the signed-in owner's shop (null until registered).
  Stream<Shop?> watchMyShop();

  /// Registers the signed-in owner's shop. The server forces status = pending.
  Future<Shop> registerShop(ShopDraft draft);

  // ---- Admin ----------------------------------------------------------------

  /// Live, filtered, paginated shop list.
  Stream<PagedResult<Shop>> watchShops(ShopFilter filter);

  /// Live single shop.
  Stream<Shop> watchShop(String shopId);

  /// Live list of the most recent shops awaiting approval.
  Stream<List<Shop>> watchPendingShops({int limit = 5});

  /// Admin-onboarded shop (no owner login). Created as approved + active.
  Future<Shop> createShop(ShopDraft draft);

  Future<Shop> updateShop(String shopId, ShopDraft draft);

  /// Approves and activates the shop.
  Future<void> approveShop(String shopId);

  Future<void> rejectShop(String shopId, {String? reason});

  /// Activate/deactivate an approved shop.
  Future<void> setShopActive(String shopId, {required bool isActive});
}
