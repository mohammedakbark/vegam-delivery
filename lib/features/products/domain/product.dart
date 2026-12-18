import 'package:meta/meta.dart';
import 'package:vegham_delivery/core/constants/product_category.dart';
import 'package:vegham_delivery/core/constants/product_unit.dart';

/// A product listed by a shop. Immutable; mirrors a row of `public.products`.
@immutable
class Product {
  const Product({
    required this.id,
    required this.shopId,
    required this.name,
    required this.category,
    required this.sellingPrice,
    required this.unit,
    required this.quantity,
    required this.isAvailable,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
    this.offerPrice,
    this.description,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    shopId: json['shop_id'] as String,
    name: json['name'] as String,
    imageUrl: json['image_url'] as String?,
    category: ProductCategory.fromValue(json['category'] as String),
    sellingPrice: (json['selling_price'] as num).toDouble(),
    offerPrice: (json['offer_price'] as num?)?.toDouble(),
    unit: ProductUnit.fromValue(json['unit'] as String),
    quantity: (json['quantity'] as num).toDouble(),
    description: json['description'] as String?,
    isAvailable: json['is_available'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
  );

  final String id;
  final String shopId;
  final String name;
  final String? imageUrl;
  final ProductCategory category;
  final double sellingPrice;

  /// Optional discounted price (≤ [sellingPrice]).
  final double? offerPrice;
  final ProductUnit unit;
  final double quantity;
  final String? description;

  /// Owner-controlled "available / out of stock" flag.
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasOffer => offerPrice != null && offerPrice! < sellingPrice;

  /// Price the customer pays.
  double get effectivePrice => hasOffer ? offerPrice! : sellingPrice;

  /// Whole-number discount, e.g. 9 for 9 % off. 0 when there is no offer.
  int get discountPercent => hasOffer ? (((sellingPrice - offerPrice!) / sellingPrice) * 100).round() : 0;

  /// Sellable right now: flagged available AND has stock.
  bool get isInStock => isAvailable && quantity > 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'shop_id': shopId,
    'name': name,
    'image_url': imageUrl,
    'category': category.value,
    'selling_price': sellingPrice,
    'offer_price': offerPrice,
    'unit': unit.value,
    'quantity': quantity,
    'description': description,
    'is_available': isAvailable,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  Product copyWith({bool? isAvailable}) => Product(
    id: id,
    shopId: shopId,
    name: name,
    imageUrl: imageUrl,
    category: category,
    sellingPrice: sellingPrice,
    offerPrice: offerPrice,
    unit: unit,
    quantity: quantity,
    description: description,
    isAvailable: isAvailable ?? this.isAvailable,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          other.id == id &&
          other.shopId == shopId &&
          other.name == name &&
          other.imageUrl == imageUrl &&
          other.category == category &&
          other.sellingPrice == sellingPrice &&
          other.offerPrice == offerPrice &&
          other.unit == unit &&
          other.quantity == quantity &&
          other.description == description &&
          other.isAvailable == isAvailable &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    shopId,
    name,
    imageUrl,
    category,
    sellingPrice,
    offerPrice,
    unit,
    quantity,
    description,
    isAvailable,
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'Product($name, ${effectivePrice.toStringAsFixed(2)}/${unit.value})';
}
