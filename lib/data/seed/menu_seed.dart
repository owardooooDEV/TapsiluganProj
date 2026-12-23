import '../models/inventory_item.dart';
import '../models/meal.dart';

/// Single source of truth for the real tapsihan menu and inventory items.
/// Edit this file to update categories, prices, photos, or starting stock.
class MenuSeed {
  MenuSeed._();

  static const List<MealCategory> categories = [
    MealCategory.silog,
    MealCategory.noodles,
    MealCategory.riceMeals,
    MealCategory.extras,
  ];

  // Starting stock and low-stock levels are demo values only.
  // The owner will enter her real counts.
  // Cost per unit is intentionally null until set by the owner.
  // Three items (porkchop, sisig, nilagang_baka) start below their low-stock
  // threshold to reflect prior orders and demonstrate low-stock warnings.
  static const List<InventoryItem> inventoryItems = [
    InventoryItem(
      id: 'rice',
      name: 'Rice',
      quantity: 80,
      unit: StockUnit.servings,
      lowStockThreshold: 20,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'egg',
      name: 'Egg',
      quantity: 60,
      unit: StockUnit.pcs,
      lowStockThreshold: 15,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'beef_tapa',
      name: 'Beef Tapa',
      quantity: 20,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'pork_tocino',
      name: 'Pork Tocino',
      quantity: 20,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'longganisa',
      name: 'Longganisa',
      quantity: 20,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'shanghai',
      name: 'Shanghai',
      quantity: 20,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'embutido',
      name: 'Embutido',
      quantity: 15,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'daing_na_bangus',
      name: 'Daing na Bangus',
      quantity: 15,
      unit: StockUnit.pcs,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'ham',
      name: 'Ham',
      quantity: 15,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'pork_slice',
      name: 'Pork Slice',
      quantity: 15,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'fried_chicken',
      name: 'Fried Chicken',
      quantity: 15,
      unit: StockUnit.pcs,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'corned_beef',
      name: 'Corned Beef',
      quantity: 15,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'hotdog',
      name: 'Hotdog',
      quantity: 25,
      unit: StockUnit.pcs,
      lowStockThreshold: 8,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'footlong_hotdog',
      name: 'Footlong Hotdog',
      quantity: 20,
      unit: StockUnit.pcs,
      lowStockThreshold: 6,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'nuggets',
      name: 'Nuggets',
      quantity: 15,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'bihon_noodles',
      name: 'Bihon Noodles',
      quantity: 15,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'canton_noodles',
      name: 'Canton Noodles',
      quantity: 15,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'miki_bihon_noodles',
      name: 'Miki Bihon Noodles',
      quantity: 15,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'lomi_noodles',
      name: 'Lomi Noodles',
      quantity: 15,
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'porkchop',
      name: 'Porkchop',
      quantity: 3, // Low-stock demo (threshold: 4)
      unit: StockUnit.pcs,
      lowStockThreshold: 4,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'steak',
      name: 'Steak',
      quantity: 12,
      unit: StockUnit.servings,
      lowStockThreshold: 4,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'sisig',
      name: 'Sisig',
      quantity: 4, // Low-stock demo (threshold: 5)
      unit: StockUnit.servings,
      lowStockThreshold: 5,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'burger_patty',
      name: 'Burger Patty',
      quantity: 12,
      unit: StockUnit.pcs,
      lowStockThreshold: 4,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'lechon_kawali',
      name: 'Lechon Kawali',
      quantity: 12,
      unit: StockUnit.servings,
      lowStockThreshold: 4,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'nilagang_baka',
      name: 'Nilagang Baka',
      quantity: 2, // Low-stock demo (threshold: 3)
      unit: StockUnit.servings,
      lowStockThreshold: 3,
      costPerUnit: null,
    ),
    InventoryItem(
      id: 'beef_pares',
      name: 'Beef Pares',
      quantity: 12,
      unit: StockUnit.servings,
      lowStockThreshold: 4,
      costPerUnit: null,
    ),
  ];

  static const List<Meal> meals = [
    // Silog
    Meal(
      id: 'tapsilog',
      name: 'Tapsilog',
      price: 130,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/tapsilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'beef_tapa', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'tosilog',
      name: 'Tosilog',
      price: 115,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/tosilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'pork_tocino', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'longsilog',
      name: 'Longsilog',
      price: 90,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/longsilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'longganisa', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'shanghai_silog',
      name: 'Shanghai Silog',
      price: 125,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/shanghai_silog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'shanghai', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'imbosilog',
      name: 'Imbosilog',
      price: 90,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/imbosilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'embutido', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'bangsilog',
      name: 'Bangsilog',
      price: 130,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/bangsilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'daing_na_bangus', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'hamsilog',
      name: 'Hamsilog',
      price: 90,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/hamsilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'ham', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'porksilog',
      name: 'Porksilog',
      price: 118, // VERIFY WITH OWNER
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/porksilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'pork_slice', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'chicksilog',
      name: 'Chicksilog',
      price: 118, // VERIFY WITH OWNER
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/chicksilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'fried_chicken', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'cornsilog',
      name: 'Cornsilog',
      price: 115,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/cornsilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'corned_beef', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'hotsilog',
      name: 'Hotsilog',
      price: 95,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/hotsilog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'hotdog', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'footlong_silog',
      name: 'Footlong Silog',
      price: 95,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/footlong_silog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'footlong_hotdog', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'nugget_silog',
      name: 'Nugget Silog',
      price: 110, // VERIFY WITH OWNER
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/nugget_silog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'nuggets', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'silog',
      name: 'Silog',
      price: 45,
      category: MealCategory.silog,
      photoPath: 'assets/images/menu/silog.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
      ],
    ),

    // Noodles
    Meal(
      id: 'bihon',
      name: 'Bihon',
      price: 100,
      category: MealCategory.noodles,
      photoPath: 'assets/images/menu/bihon.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'bihon_noodles', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'canton',
      name: 'Canton',
      price: 110,
      category: MealCategory.noodles,
      photoPath: 'assets/images/menu/canton.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'canton_noodles', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'miki_bihon',
      name: 'Miki Bihon',
      price: 120,
      category: MealCategory.noodles,
      photoPath: 'assets/images/menu/miki_bihon.jpg',
      ingredients: [
        MealIngredient(
          inventoryItemId: 'miki_bihon_noodles',
          quantityPerMeal: 1,
        ),
      ],
    ),
    Meal(
      id: 'lomi',
      name: 'Lomi',
      price: 110,
      category: MealCategory.noodles,
      photoPath: 'assets/images/menu/lomi.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'lomi_noodles', quantityPerMeal: 1),
      ],
    ),

    // Rice Meals
    Meal(
      id: 'sizzling_porkchop',
      name: 'Sizzling Porkchop w/ Rice',
      price: 130,
      category: MealCategory.riceMeals,
      photoPath: 'assets/images/menu/sizzling_porkchop.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'porkchop', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'sizzling_steak',
      name: 'Sizzling Steak w/ Rice',
      price: 135,
      category: MealCategory.riceMeals,
      photoPath: 'assets/images/menu/sizzling_steak.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'steak', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'sizzling_sisig',
      name: 'Sizzling Sisig w/ Rice',
      price: 118,
      category: MealCategory.riceMeals,
      photoPath: 'assets/images/menu/sizzling_sisig.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'sisig', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'sizzling_sisig_rice_egg',
      name: 'Sizzling Sisig w/ Rice & Egg',
      price: 125,
      category: MealCategory.riceMeals,
      photoPath: 'assets/images/menu/sizzling_sisig_rice_egg.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'sisig', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'sizzling_burger',
      name: 'Sizzling Burger w/ Rice',
      price: 105,
      category: MealCategory.riceMeals,
      photoPath: 'assets/images/menu/sizzling_burger.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'burger_patty', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'lechon_kawali',
      name: 'Lechon Kawali w/ Rice',
      price: 130,
      category: MealCategory.riceMeals,
      photoPath: 'assets/images/menu/lechon_kawali.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'lechon_kawali', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'nilagang_baka',
      name: 'Nilagang Baka w/ Rice',
      price: 145,
      category: MealCategory.riceMeals,
      photoPath: 'assets/images/menu/nilagang_baka.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'nilagang_baka', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'beef_pares',
      name: 'Beef Pares w/ Rice',
      price: 145,
      category: MealCategory.riceMeals,
      photoPath: 'assets/images/menu/beef_pares.jpg',
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
        MealIngredient(inventoryItemId: 'beef_pares', quantityPerMeal: 1),
      ],
    ),

    // Extras
    Meal(
      id: 'extra_egg',
      name: 'Extra Egg',
      price: 25,
      category: MealCategory.extras,
      photoPath: null,
      ingredients: [
        MealIngredient(inventoryItemId: 'egg', quantityPerMeal: 1),
      ],
    ),
    Meal(
      id: 'extra_rice',
      name: 'Extra Rice',
      price: 20,
      category: MealCategory.extras,
      photoPath: null,
      ingredients: [
        MealIngredient(inventoryItemId: 'rice', quantityPerMeal: 1),
      ],
    ),
  ];
}
