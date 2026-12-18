import 'package:meta/meta.dart';
import 'package:vegham_delivery/core/constants/product_category.dart';
import 'package:vegham_delivery/core/constants/product_unit.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';

/// Editable fields of a product (create / edit form output).
@immutable
class ProductDraft {
  const ProductDraft({
    required this.name,
    required this.category,
    required this.sellingPrice,
    required this.unit,
    required this.quantity,
    required this.isAvailable,
    this.offerPrice,
    this.description,
    this.imageUrl,
  });

  factory ProductDraft.fromProduct(Product p) => ProductDraft(
    name: p.name,
    category: p.category,
    sellingPrice: p.sellingPrice,
    offerPrice: p.offerPrice,
    unit: p.unit,
    quantity: p.quantity,
    description: p.description,
    isAvailable: p.isAvailable,
    imageUrl: p.imageUrl,
  );

  final String name;
  final ProductCategory category;
  final double sellingPrice;
  final double? offerPrice;
  final ProductUnit unit;
  final double quantity;
  final String? description;
  final bool isAvailable;
  final String? imageUrl;

  Map<String, dynamic> toJson() {
    final desc = description?.trim();
    return {
      'name': name.trim(),
      'category': category.value,
      'selling_price': sellingPrice,
      'offer_price': offerPrice,
      'unit': unit.value,
      'quantity': quantity,
      'description': (desc == null || desc.isEmpty) ? null : desc,
      'is_available': isAvailable,
      'image_url': imageUrl,
    };
  }

  ProductDraft copyWith({String? imageUrl}) => ProductDraft(
    name: name,
    category: category,
    sellingPrice: sellingPrice,
    offerPrice: offerPrice,
    unit: unit,
    quantity: quantity,
    description: description,
    isAvailable: isAvailable,
    imageUrl: imageUrl ?? this.imageUrl,
  );
}
