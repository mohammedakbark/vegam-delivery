import 'package:meta/meta.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';

/// The editable fields of a shop: input for registration (owner) and
/// create/edit (admin). Workflow fields (status, is_active, owner) are NOT
/// here on purpose; they are set by dedicated admin actions and guarded in SQL.
@immutable
class ShopDraft {
  const ShopDraft({
    required this.ownerName,
    required this.shopName,
    required this.mobile,
    required this.email,
    required this.category,
    required this.address,
    required this.zone,
    required this.latitude,
    required this.longitude,
    this.photoUrl,
  });

  factory ShopDraft.fromShop(Shop shop) => ShopDraft(
    ownerName: shop.ownerName,
    shopName: shop.shopName,
    mobile: shop.mobile,
    email: shop.email,
    category: shop.category,
    address: shop.address,
    zone: shop.zone,
    latitude: shop.latitude,
    longitude: shop.longitude,
    photoUrl: shop.photoUrl,
  );

  final String ownerName;
  final String shopName;

  /// E.164 (`+91XXXXXXXXXX`).
  final String mobile;
  final String email;
  final ShopCategory category;
  final String address;
  final int zone;
  final double latitude;
  final double longitude;
  final String? photoUrl;

  Map<String, dynamic> toJson() => {
    'owner_name': ownerName.trim(),
    'shop_name': shopName.trim(),
    'mobile': mobile,
    'email': email.trim().toLowerCase(),
    'category': category.value,
    'address': address.trim(),
    'zone': zone,
    'latitude': latitude,
    'longitude': longitude,
    'photo_url': photoUrl,
  };

  ShopDraft copyWith({String? photoUrl}) => ShopDraft(
    ownerName: ownerName,
    shopName: shopName,
    mobile: mobile,
    email: email,
    category: category,
    address: address,
    zone: zone,
    latitude: latitude,
    longitude: longitude,
    photoUrl: photoUrl ?? this.photoUrl,
  );
}
