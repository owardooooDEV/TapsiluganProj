import 'package:material_ui/material_ui.dart';

enum MealCategory {
  silog('Silog', Icons.egg_alt_outlined),
  ulam('Ulam', Icons.restaurant_outlined),
  drinks('Drinks', Icons.local_cafe_outlined),
  extras('Extras', Icons.rice_bowl_outlined);

  final String label;
  final IconData icon;

  const MealCategory(this.label, this.icon);
}

/// Links a meal to an inventory item and the quantity consumed per 1 serving sold.
class MealIngredient {
  final String inventoryItemId;
  final double quantityPerMeal;

  const MealIngredient({
    required this.inventoryItemId,
    required this.quantityPerMeal,
  });

  MealIngredient copyWith({
    String? inventoryItemId,
    double? quantityPerMeal,
  }) {
    return MealIngredient(
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      quantityPerMeal: quantityPerMeal ?? this.quantityPerMeal,
    );
  }
}

class Meal {
  final String id;
  final String name;
  final double price;
  final MealCategory category;
  final String? photoPath;
  final bool isManuallyOutOfStock;
  final List<MealIngredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.photoPath,
    this.isManuallyOutOfStock = false,
    this.ingredients = const [],
  });

  Meal copyWith({
    String? id,
    String? name,
    double? price,
    MealCategory? category,
    String? photoPath,
    bool? isManuallyOutOfStock,
    List<MealIngredient>? ingredients,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      photoPath: photoPath ?? this.photoPath,
      isManuallyOutOfStock: isManuallyOutOfStock ?? this.isManuallyOutOfStock,
      ingredients: ingredients ?? this.ingredients,
    );
  }
}
