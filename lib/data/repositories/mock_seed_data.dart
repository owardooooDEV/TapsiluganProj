import '../models/inventory_item.dart';
import '../models/meal.dart';
import '../models/order.dart';

/// Realistic mock data for a local Filipino tapsihan.
class MockSeedData {
  MockSeedData._();

  static List<InventoryItem> initialInventory() => const [
        InventoryItem(
          id: 'inv_rice',
          name: 'Kanin / Sinangag',
          quantity: 45,
          unit: StockUnit.servings,
          lowStockThreshold: 15,
          costPerUnit: 8,
        ),
        InventoryItem(
          id: 'inv_egg',
          name: 'Itlog',
          quantity: 36,
          unit: StockUnit.pcs,
          lowStockThreshold: 12,
          costPerUnit: 8,
        ),
        InventoryItem(
          id: 'inv_tapa',
          name: 'Beef Tapa',
          quantity: 24,
          unit: StockUnit.servings,
          lowStockThreshold: 8,
          costPerUnit: 38,
        ),
        InventoryItem(
          id: 'inv_longga',
          name: 'Longganisa',
          quantity: 20,
          unit: StockUnit.servings,
          lowStockThreshold: 8,
          costPerUnit: 32,
        ),
        InventoryItem(
          id: 'inv_tocino',
          name: 'Pork Tocino',
          quantity: 6, // Low stock demo
          unit: StockUnit.servings,
          lowStockThreshold: 8,
          costPerUnit: 32,
        ),
        InventoryItem(
          id: 'inv_bangus',
          name: 'Daing na Bangus',
          quantity: 4, // Low stock demo
          unit: StockUnit.pcs,
          lowStockThreshold: 5,
          costPerUnit: 45,
        ),
        InventoryItem(
          id: 'inv_hotdog',
          name: 'Jumbo Hotdog',
          quantity: 18,
          unit: StockUnit.servings,
          lowStockThreshold: 6,
          costPerUnit: 22,
        ),
        InventoryItem(
          id: 'inv_oil',
          name: 'Cooking Oil',
          quantity: 3.5,
          unit: StockUnit.kg,
          lowStockThreshold: 1.0,
          costPerUnit: 85,
        ),
        InventoryItem(
          id: 'inv_coffee',
          name: 'Kape (3-in-1)',
          quantity: 30,
          unit: StockUnit.servings,
          lowStockThreshold: 10,
          costPerUnit: 7,
        ),
        InventoryItem(
          id: 'inv_softdrinks',
          name: 'Softdrinks (Mismo)',
          quantity: 22,
          unit: StockUnit.pcs,
          lowStockThreshold: 8,
          costPerUnit: 14,
        ),
        InventoryItem(
          id: 'inv_water',
          name: 'Bottled Water',
          quantity: 16,
          unit: StockUnit.pcs,
          lowStockThreshold: 6,
          costPerUnit: 9,
        ),
      ];

  static List<Meal> initialMeals() => const [
        Meal(
          id: 'meal_tapsilog',
          name: 'Tapsilog',
          price: 95,
          category: MealCategory.silog,
          photoPath: 'assets/images/meals/tapsilog.jpg',
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_tapa', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_egg', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_rice', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_longsilog',
          name: 'Longsilog',
          price: 85,
          category: MealCategory.silog,
          photoPath: 'assets/images/meals/longsilog.jpg',
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_longga', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_egg', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_rice', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_tosilog',
          name: 'Tosilog',
          price: 85,
          category: MealCategory.silog,
          photoPath: 'assets/images/meals/tosilog.jpg',
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_tocino', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_egg', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_rice', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_bangsilog',
          name: 'Bangsilog',
          price: 105,
          category: MealCategory.silog,
          photoPath: 'assets/images/meals/bangsilog.jpg',
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_bangus', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_egg', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_rice', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_hotsilog',
          name: 'Hotsilog',
          price: 75,
          category: MealCategory.silog,
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_hotdog', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_egg', quantityPerMeal: 1),
            MealIngredient(inventoryItemId: 'inv_rice', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_extra_tapa',
          name: 'Extra Tapa',
          price: 65,
          category: MealCategory.ulam,
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_tapa', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_extra_bangus',
          name: 'Extra Bangus',
          price: 75,
          category: MealCategory.ulam,
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_bangus', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_kanin',
          name: 'Kanin / Sinangag',
          price: 20,
          category: MealCategory.extras,
          photoPath: 'assets/images/meals/sinangag.jpg',
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_rice', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_itlog',
          name: 'Pritong Itlog',
          price: 18,
          category: MealCategory.extras,
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_egg', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_softdrinks',
          name: 'Softdrinks',
          price: 25,
          category: MealCategory.drinks,
          photoPath: 'assets/images/meals/softdrinks.jpg',
          ingredients: [
            MealIngredient(
              inventoryItemId: 'inv_softdrinks',
              quantityPerMeal: 1,
            ),
          ],
        ),
        Meal(
          id: 'meal_kape',
          name: 'Kape',
          price: 20,
          category: MealCategory.drinks,
          photoPath: 'assets/images/meals/kape.jpg',
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_coffee', quantityPerMeal: 1),
          ],
        ),
        Meal(
          id: 'meal_water',
          name: 'Bottled Water',
          price: 20,
          category: MealCategory.drinks,
          ingredients: [
            MealIngredient(inventoryItemId: 'inv_water', quantityPerMeal: 1),
          ],
        ),
      ];

  /// 3 days of completed orders (Today, Yesterday, 2 days ago).
  /// Includes GCash payments and one already-edited order with an extra payment
  /// and edit log entry.
  static List<CompletedOrder> initialOrders(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    final ord101Time = today.add(const Duration(hours: 7, minutes: 15));
    final ord102Time = today.add(const Duration(hours: 8, minutes: 40));
    final ord103Time = today.add(const Duration(hours: 10, minutes: 5));
    final ord103EditTime = today.add(const Duration(hours: 10, minutes: 18));
    final ord091Time = yesterday.add(const Duration(hours: 7, minutes: 30));
    final ord092Time = yesterday.add(const Duration(hours: 12, minutes: 10));
    final ord081Time = twoDaysAgo.add(const Duration(hours: 8, minutes: 20));

    return [
      // Today — Cash
      CompletedOrder(
        id: 'ord_101',
        orderNumber: 101,
        createdAt: ord101Time,
        items: const [
          OrderLineItem(
            mealId: 'meal_tapsilog',
            mealName: 'Tapsilog',
            unitPrice: 95,
            unitCost: 54,
            quantity: 2,
          ),
          OrderLineItem(
            mealId: 'meal_kape',
            mealName: 'Kape',
            unitPrice: 20,
            unitCost: 7,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.cash,
            amount: 210,
            timestamp: ord101Time,
          ),
        ],
        amountReceived: 500,
        changeGiven: 290,
      ),
      // Today — GCash
      CompletedOrder(
        id: 'ord_102',
        orderNumber: 102,
        createdAt: ord102Time,
        items: const [
          OrderLineItem(
            mealId: 'meal_longsilog',
            mealName: 'Longsilog',
            unitPrice: 85,
            unitCost: 48,
            quantity: 1,
          ),
          OrderLineItem(
            mealId: 'meal_softdrinks',
            mealName: 'Softdrinks',
            unitPrice: 25,
            unitCost: 14,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.gcash,
            amount: 110,
            gcashReference: '3914',
            timestamp: ord102Time,
          ),
        ],
        amountReceived: 110,
        changeGiven: 0,
      ),
      // Today — Edited order (initial Cash + additional GCash payment for extra rice)
      CompletedOrder(
        id: 'ord_103',
        orderNumber: 103,
        createdAt: ord103Time,
        items: const [
          OrderLineItem(
            mealId: 'meal_bangsilog',
            mealName: 'Bangsilog',
            unitPrice: 105,
            unitCost: 61,
            quantity: 1,
          ),
          OrderLineItem(
            mealId: 'meal_kanin',
            mealName: 'Kanin / Sinangag',
            unitPrice: 20,
            unitCost: 8,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.cash,
            amount: 105,
            timestamp: ord103Time,
          ),
          OrderPayment(
            method: PaymentMethod.gcash,
            amount: 20,
            gcashReference: '4821',
            timestamp: ord103EditTime,
          ),
        ],
        editLog: [
          OrderEditEntry(
            timestamp: ord103EditTime,
            description: 'Added Kanin / Sinangag ×1',
          ),
        ],
        amountReceived: 200,
        changeGiven: 95,
      ),

      // Yesterday — Cash
      CompletedOrder(
        id: 'ord_091',
        orderNumber: 91,
        createdAt: ord091Time,
        items: const [
          OrderLineItem(
            mealId: 'meal_tapsilog',
            mealName: 'Tapsilog',
            unitPrice: 95,
            unitCost: 54,
            quantity: 3,
          ),
          OrderLineItem(
            mealId: 'meal_softdrinks',
            mealName: 'Softdrinks',
            unitPrice: 25,
            unitCost: 14,
            quantity: 2,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.cash,
            amount: 335,
            timestamp: ord091Time,
          ),
        ],
        amountReceived: 500,
        changeGiven: 165,
      ),
      // Yesterday — GCash
      CompletedOrder(
        id: 'ord_092',
        orderNumber: 92,
        createdAt: ord092Time,
        items: const [
          OrderLineItem(
            mealId: 'meal_tosilog',
            mealName: 'Tosilog',
            unitPrice: 85,
            unitCost: 48,
            quantity: 2,
          ),
          OrderLineItem(
            mealId: 'meal_itlog',
            mealName: 'Pritong Itlog',
            unitPrice: 18,
            unitCost: 8,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.gcash,
            amount: 188,
            gcashReference: '7720',
            timestamp: ord092Time,
          ),
        ],
        amountReceived: 188,
        changeGiven: 0,
      ),

      // 2 days ago — GCash
      CompletedOrder(
        id: 'ord_081',
        orderNumber: 81,
        createdAt: ord081Time,
        items: const [
          OrderLineItem(
            mealId: 'meal_hotsilog',
            mealName: 'Hotsilog',
            unitPrice: 75,
            unitCost: 38,
            quantity: 2,
          ),
          OrderLineItem(
            mealId: 'meal_kape',
            mealName: 'Kape',
            unitPrice: 20,
            unitCost: 7,
            quantity: 2,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.gcash,
            amount: 190,
            gcashReference: '1509',
            timestamp: ord081Time,
          ),
        ],
        amountReceived: 190,
        changeGiven: 0,
      ),
    ];
  }
}
