import '../models/inventory_item.dart';
import '../models/meal.dart';
import '../models/order.dart';
import 'inventory_repository.dart';
import 'menu_repository.dart';
import 'mock_seed_data.dart';
import 'order_repository.dart';

class InMemoryMenuRepository implements MenuRepository {
  final List<Meal> _meals = List.of(MockSeedData.initialMeals());

  @override
  Future<List<Meal>> getMeals() async => List.unmodifiable(_meals);

  @override
  Future<Meal> addMeal(Meal meal) async {
    _meals.add(meal);
    return meal;
  }

  @override
  Future<Meal> updateMeal(Meal meal) async {
    final index = _meals.indexWhere((m) => m.id == meal.id);
    if (index != -1) {
      _meals[index] = meal;
    }
    return meal;
  }

  @override
  Future<void> deleteMeal(String mealId) async {
    _meals.removeWhere((m) => m.id == mealId);
  }
}

class InMemoryInventoryRepository implements InventoryRepository {
  final List<InventoryItem> _items = List.of(MockSeedData.initialInventory());

  @override
  Future<List<InventoryItem>> getItems() async => List.unmodifiable(_items);

  @override
  Future<InventoryItem> addItem(InventoryItem item) async {
    _items.add(item);
    return item;
  }

  @override
  Future<InventoryItem> updateItem(InventoryItem item) async {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
    return item;
  }

  @override
  Future<void> deleteItem(String itemId) async {
    _items.removeWhere((i) => i.id == itemId);
  }

  @override
  Future<InventoryItem> adjustStock({
    required String itemId,
    required double delta,
    String? reason,
  }) async {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index == -1) {
      throw StateError('Inventory item $itemId not found');
    }
    final current = _items[index];
    final nextQty = (current.quantity + delta).clamp(0.0, double.infinity);
    final updated = current.copyWith(quantity: nextQty);
    _items[index] = updated;
    return updated;
  }

  @override
  Future<List<InventoryItem>> deductForMeals(
    Map<Meal, int> mealQuantities,
  ) =>
      applyMealDeltas(mealQuantities);

  @override
  Future<List<InventoryItem>> applyMealDeltas(
    Map<Meal, int> mealDeltas,
  ) async {
    for (final entry in mealDeltas.entries) {
      final meal = entry.key;
      final count = entry.value;
      if (count == 0) continue;
      for (final ingredient in meal.ingredients) {
        final index = _items.indexWhere(
          (i) => i.id == ingredient.inventoryItemId,
        );
        if (index != -1) {
          final current = _items[index];
          final used = ingredient.quantityPerMeal * count;
          final nextQty = (current.quantity - used).clamp(0.0, double.infinity);
          _items[index] = current.copyWith(quantity: nextQty);
        }
      }
    }
    return List.unmodifiable(_items);
  }
}

class InMemoryOrderRepository implements OrderRepository {
  final List<CompletedOrder> _orders = List.of(
    MockSeedData.initialOrders(DateTime.now()),
  );

  @override
  Future<List<CompletedOrder>> getOrders() async {
    final sorted = List.of(_orders)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  @override
  Future<CompletedOrder> saveOrder(CompletedOrder order) async {
    _orders.insert(0, order);
    return order;
  }

  @override
  Future<CompletedOrder> updateOrder(CompletedOrder order) async {
    final index = _orders.indexWhere((o) => o.id == order.id);
    if (index != -1) {
      _orders[index] = order;
    } else {
      _orders.insert(0, order);
    }
    return order;
  }
}
