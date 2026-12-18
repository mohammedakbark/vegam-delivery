import 'package:meta/meta.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';

/// A registered shop. Immutable; mirrors a row of `public.shops`.
@immutable
class Shop {
  const Shop({
    required this.id,
    required this.ownerName,
    required this.shopName,
    required this.mobile,
    required this.email,
    required this.category,
    required this.address,
    required this.zone,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.ownerId,
    this.photoUrl,
    this.rejectionReason,
    this.reviewedAt,
  });

  factory Shop.fromJson(Map<String, dynamic> json) => Shop(
    id: json['id'] as String,
    ownerId: json['owner_id'] as String?,
    ownerName: json['owner_name'] as String,
    shopName: json['shop_name'] as String,
    mobile: json['mobile'] as String,
    email: json['email'] as String,
    category: ShopCategory.fromValue(json['category'] as String),
    address: json['address'] as String,
    zone: (json['zone'] as num).toInt(),
    photoUrl: json['photo_url'] as String?,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    status: ShopStatus.fromValue(json['status'] as String),
    isActive: json['is_active'] as bool,
    rejectionReason: json['rejection_reason'] as String?,
    reviewedAt: _parseDate(json['reviewed_at']),
    createdAt: _parseDate(json['created_at'])!,
    updatedAt: _parseDate(json['updated_at'])!,
  );

  final String id;

  /// Null when the shop was created by an admin (no owner login).
  final String? ownerId;
  final String ownerName;
  final String shopName;

  /// E.164, e.g. `+919847012345`.
  final String mobile;
  final String email;
  final ShopCategory category;
  final String address;

  /// Delivery zone 1–6.
  final int zone;
  final String? photoUrl;
  final double latitude;
  final double longitude;
  final ShopStatus status;

  /// Admin on/off switch; only meaningful when [status] is approved.
  final bool isActive;
  final String? rejectionReason;
  final DateTime? reviewedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Approved and switched on: the shop can trade and manage products.
  bool get isLive => status == ShopStatus.approved && isActive;

  bool get isPending => status == ShopStatus.pending;
  bool get isRejected => status == ShopStatus.rejected;

  /// Approved by an admin but currently switched off.
  bool get isDeactivated => status == ShopStatus.approved && !isActive;

  Map<String, dynamic> toJson() => {
    'id': id,
    'owner_id': ownerId,
    'owner_name': ownerName,
    'shop_name': shopName,
    'mobile': mobile,
    'email': email,
    'category': category.value,
    'address': address,
    'zone': zone,
    'photo_url': photoUrl,
    'latitude': latitude,
    'longitude': longitude,
    'status': status.value,
    'is_active': isActive,
    'rejection_reason': rejectionReason,
    'reviewed_at': reviewedAt?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  Shop copyWith({
    String? ownerName,
    String? shopName,
    String? mobile,
    String? email,
    ShopCategory? category,
    String? address,
    int? zone,
    String? photoUrl,
    double? latitude,
    double? longitude,
    ShopStatus? status,
    bool? isActive,
    String? rejectionReason,
  }) => Shop(
    id: id,
    ownerId: ownerId,
    ownerName: ownerName ?? this.ownerName,
    shopName: shopName ?? this.shopName,
    mobile: mobile ?? this.mobile,
    email: email ?? this.email,
    category: category ?? this.category,
    address: address ?? this.address,
    zone: zone ?? this.zone,
    photoUrl: photoUrl ?? this.photoUrl,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    status: status ?? this.status,
    isActive: isActive ?? this.isActive,
    rejectionReason: rejectionReason ?? this.rejectionReason,
    reviewedAt: reviewedAt,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Shop &&
          other.id == id &&
          other.ownerId == ownerId &&
          other.ownerName == ownerName &&
          other.shopName == shopName &&
          other.mobile == mobile &&
          other.email == email &&
          other.category == category &&
          other.address == address &&
          other.zone == zone &&
          other.photoUrl == photoUrl &&
          other.latitude == latitude &&
          other.longitude == longitude &&
          other.status == status &&
          other.isActive == isActive &&
          other.rejectionReason == rejectionReason &&
          other.reviewedAt == reviewedAt &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hashAll([
    id,
    ownerId,
    ownerName,
    shopName,
    mobile,
    email,
    category,
    address,
    zone,
    photoUrl,
    latitude,
    longitude,
    status,
    isActive,
    rejectionReason,
    reviewedAt,
    createdAt,
    updatedAt,
  ]);

  @override
  String toString() => 'Shop($shopName, ${status.value}, active: $isActive)';
}

DateTime? _parseDate(Object? value) => value == null ? null : DateTime.parse(value as String).toLocal();
