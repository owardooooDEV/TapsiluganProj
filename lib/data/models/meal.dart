import 'package:material_ui/material_ui.dart';

enum MealCategory {
  silog('Silog', Icons.egg_alt_outlined),
  noodles('Noodles', Icons.ramen_dining_outlined),
  riceMeals('Rice Meals', Icons.restaurant_outlined),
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

  Map<String, dynamic> toJson() => {
        'inventoryItemId': inventoryItemId,
        'quantityPerMeal': quantityPerMeal,
      };

  factory MealIngredient.fromJson(Map<String, dynamic> json) {
    return MealIngredient(
      inventoryItemId: json['inventoryItemId'] as String,
      quantityPerMeal: (json['quantityPerMeal'] as num).toDouble(),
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'category': category.name,
        'photoPath': photoPath,
        'isManuallyOutOfStock': isManuallyOutOfStock,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
      };

  factory Meal.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String;
    final category = MealCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => MealCategory.silog,
    );
    final rawIngredients = json['ingredients'] as List<dynamic>? ?? const [];
    return Meal(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      category: category,
      photoPath: json['photoPath'] as String?,
      isManuallyOutOfStock: json['isManuallyOutOfStock'] as bool? ?? false,
      ingredients: rawIngredients
          .map((e) => MealIngredient.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
