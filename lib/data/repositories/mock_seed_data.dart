import '../models/inventory_item.dart';
import '../models/meal.dart';
import '../models/order.dart';
import '../seed/menu_seed.dart';

/// Provides initial seed data from [MenuSeed] and 3 days of mock order history.
class MockSeedData {
  MockSeedData._();

  static List<InventoryItem> initialInventory() => MenuSeed.inventoryItems;

  static List<Meal> initialMeals() => MenuSeed.meals;

  /// 3 days of completed orders (Today, Yesterday, 2 days ago) using only
  /// meals from [MenuSeed.meals] with exact real prices and unitCost = 0
  /// (until the owner sets ingredient costs).
  static List<CompletedOrder> initialOrders(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    return [
      // Today — Order #103 (Cash, includes Extra Rice)
      CompletedOrder(
        id: 'ord_103',
        orderNumber: 103,
        createdAt: today.add(const Duration(hours: 10, minutes: 5)),
        items: const [
          OrderLineItem(
            mealId: 'bangsilog',
            mealName: 'Bangsilog',
            unitPrice: 130,
            unitCost: 0,
            quantity: 1,
          ),
          OrderLineItem(
            mealId: 'extra_rice',
            mealName: 'Extra Rice',
            unitPrice: 20,
            unitCost: 0,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.cash,
            amount: 150,
            timestamp: today.add(const Duration(hours: 10, minutes: 5)),
          ),
        ],
        amountReceived: 200,
        changeGiven: 50,
      ),

      // Today — Order #102 (GCash)
      CompletedOrder(
        id: 'ord_102',
        orderNumber: 102,
        createdAt: today.add(const Duration(hours: 8, minutes: 40)),
        items: const [
          OrderLineItem(
            mealId: 'longsilog',
            mealName: 'Longsilog',
            unitPrice: 90,
            unitCost: 0,
            quantity: 1,
          ),
          OrderLineItem(
            mealId: 'sizzling_sisig_rice_egg',
            mealName: 'Sizzling Sisig w/ Rice & Egg',
            unitPrice: 125,
            unitCost: 0,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.gcash,
            amount: 215,
            gcashReference: '4829',
            timestamp: today.add(const Duration(hours: 8, minutes: 40)),
          ),
        ],
        amountReceived: 215,
        changeGiven: 0,
      ),

      // Today — Order #101 (Edited order: added 1 Extra Egg, paid Cash)
      CompletedOrder(
        id: 'ord_101',
        orderNumber: 101,
        createdAt: today.add(const Duration(hours: 7, minutes: 15)),
        items: const [
          OrderLineItem(
            mealId: 'tapsilog',
            mealName: 'Tapsilog',
            unitPrice: 130,
            unitCost: 0,
            quantity: 2,
          ),
          OrderLineItem(
            mealId: 'extra_egg',
            mealName: 'Extra Egg',
            unitPrice: 25,
            unitCost: 0,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.cash,
            amount: 260,
            timestamp: today.add(const Duration(hours: 7, minutes: 15)),
          ),
          OrderPayment(
            method: PaymentMethod.cash,
            amount: 25,
            timestamp: today.add(const Duration(hours: 7, minutes: 20)),
          ),
        ],
        editLog: [
          OrderEditEntry(
            timestamp: today.add(const Duration(hours: 7, minutes: 20)),
            description: 'Added 1× Extra Egg (+₱25)',
          ),
        ],
        amountReceived: 300,
        changeGiven: 15,
      ),

      // Yesterday — Order #92 (GCash)
      CompletedOrder(
        id: 'ord_092',
        orderNumber: 92,
        createdAt: yesterday.add(const Duration(hours: 12, minutes: 10)),
        items: const [
          OrderLineItem(
            mealId: 'tosilog',
            mealName: 'Tosilog',
            unitPrice: 115,
            unitCost: 0,
            quantity: 2,
          ),
          OrderLineItem(
            mealId: 'extra_egg',
            mealName: 'Extra Egg',
            unitPrice: 25,
            unitCost: 0,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.gcash,
            amount: 255,
            gcashReference: '1094',
            timestamp: yesterday.add(const Duration(hours: 12, minutes: 10)),
          ),
        ],
        amountReceived: 255,
        changeGiven: 0,
      ),

      // Yesterday — Order #91 (Cash)
      CompletedOrder(
        id: 'ord_091',
        orderNumber: 91,
        createdAt: yesterday.add(const Duration(hours: 7, minutes: 30)),
        items: const [
          OrderLineItem(
            mealId: 'tapsilog',
            mealName: 'Tapsilog',
            unitPrice: 130,
            unitCost: 0,
            quantity: 2,
          ),
          OrderLineItem(
            mealId: 'bihon',
            mealName: 'Bihon',
            unitPrice: 100,
            unitCost: 0,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.cash,
            amount: 360,
            timestamp: yesterday.add(const Duration(hours: 7, minutes: 30)),
          ),
        ],
        amountReceived: 500,
        changeGiven: 140,
      ),

      // 2 days ago — Order #81 (Cash, includes Extra Rice)
      CompletedOrder(
        id: 'ord_081',
        orderNumber: 81,
        createdAt: twoDaysAgo.add(const Duration(hours: 8, minutes: 20)),
        items: const [
          OrderLineItem(
            mealId: 'beef_pares',
            mealName: 'Beef Pares w/ Rice',
            unitPrice: 145,
            unitCost: 0,
            quantity: 1,
          ),
          OrderLineItem(
            mealId: 'silog',
            mealName: 'Silog',
            unitPrice: 45,
            unitCost: 0,
            quantity: 1,
          ),
          OrderLineItem(
            mealId: 'extra_rice',
            mealName: 'Extra Rice',
            unitPrice: 20,
            unitCost: 0,
            quantity: 1,
          ),
        ],
        payments: [
          OrderPayment(
            method: PaymentMethod.cash,
            amount: 210,
            timestamp: twoDaysAgo.add(const Duration(hours: 8, minutes: 20)),
          ),
        ],
        amountReceived: 500,
        changeGiven: 290,
      ),
    ];
  }
}
