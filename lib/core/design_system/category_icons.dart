import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/constants/product_category.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';

/// Icons live in the presentation layer, so the enums stay pure Dart.
extension ShopCategoryIcon on ShopCategory {
  IconData get icon => switch (this) {
    ShopCategory.grocery => Icons.local_grocery_store_rounded,
    ShopCategory.fruitsVegetables => Icons.eco_rounded,
    ShopCategory.meatFish => Icons.set_meal_rounded,
    ShopCategory.bakery => Icons.bakery_dining_rounded,
    ShopCategory.dairy => Icons.egg_alt_rounded,
    ShopCategory.restaurant => Icons.restaurant_rounded,
    ShopCategory.pharmacy => Icons.local_pharmacy_rounded,
    ShopCategory.generalStore => Icons.storefront_rounded,
  };
}

extension ProductCategoryIcon on ProductCategory {
  IconData get icon => switch (this) {
    ProductCategory.vegetables => Icons.eco_rounded,
    ProductCategory.fruits => Icons.apple_rounded,
    ProductCategory.dairyEggs => Icons.egg_alt_rounded,
    ProductCategory.meatFish => Icons.set_meal_rounded,
    ProductCategory.bakery => Icons.bakery_dining_rounded,
    ProductCategory.beverages => Icons.local_cafe_rounded,
    ProductCategory.snacks => Icons.cookie_rounded,
    ProductCategory.staples => Icons.rice_bowl_rounded,
    ProductCategory.personalCare => Icons.spa_rounded,
    ProductCategory.household => Icons.cleaning_services_rounded,
    ProductCategory.medicines => Icons.medication_rounded,
    ProductCategory.other => Icons.category_rounded,
  };
}
