import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inventory_item.dart';
import '../models/meal.dart';
import '../models/order.dart';
import 'in_memory_repositories.dart';
import 'inventory_repository.dart';
import 'menu_repository.dart';
import 'mock_seed_data.dart';
import 'order_repository.dart';

// ---------------------------------------------------------------------------
// Repository Bindings (Swap implementations here when adding a backend)
// ---------------------------------------------------------------------------
final menuRepositoryProvider = Provider<MenuRepository>(
  (ref) => InMemoryMenuRepository(),
);

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InMemoryInventoryRepository(),
);

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => InMemoryOrderRepository(),
);

// ---------------------------------------------------------------------------
// Shared Feature State Notifiers
// ---------------------------------------------------------------------------
class MenuNotifier extends Notifier<List<Meal>> {
  @override
  List<Meal> build() => List.of(MockSeedData.initialMeals());

  MenuRepository get _repo => ref.read(menuRepositoryProvider);

  Future<void> addMeal(Meal meal) async {
    await _repo.addMeal(meal);
    state = [...state, meal];
  }

  Future<void> updateMeal(Meal meal) async {
    await _repo.updateMeal(meal);
    state = [
      for (final m in state)
        if (m.id == meal.id) meal else m,
    ];
  }

  Future<void> deleteMeal(String mealId) async {
    await _repo.deleteMeal(mealId);
    state = state.where((m) => m.id != mealId).toList();
  }
}

final menuProvider = NotifierProvider<MenuNotifier, List<Meal>>(
  MenuNotifier.new,
);

class InventoryNotifier extends Notifier<List<InventoryItem>> {
  @override
  List<InventoryItem> build() => List.of(MockSeedData.initialInventory());

  InventoryRepository get _repo => ref.read(inventoryRepositoryProvider);

  Future<void> addItem(InventoryItem item) async {
    await _repo.addItem(item);
    state = [...state, item];
  }

  Future<void> updateItem(InventoryItem item) async {
    await _repo.updateItem(item);
    state = [
      for (final i in state)
        if (i.id == item.id) item else i,
    ];
  }

  Future<void> deleteItem(String itemId) async {
    await _repo.deleteItem(itemId);
    state = state.where((i) => i.id != itemId).toList();
  }

  Future<void> adjustStock({
    required String itemId,
    required double delta,
    String? reason,
  }) async {
    final updated = await _repo.adjustStock(
      itemId: itemId,
      delta: delta,
      reason: reason,
    );
    state = [
      for (final i in state)
        if (i.id == itemId) updated else i,
    ];
  }

  Future<void> deductForMeals(Map<Meal, int> mealQuantities) async {
    final updated = await _repo.deductForMeals(mealQuantities);
    state = List.of(updated);
  }

  Future<void> applyMealDeltas(Map<Meal, int> mealDeltas) async {
    final updated = await _repo.applyMealDeltas(mealDeltas);
    state = List.of(updated);
  }
}

final inventoryProvider =
    NotifierProvider<InventoryNotifier, List<InventoryItem>>(
  InventoryNotifier.new,
);

class OrdersNotifier extends Notifier<List<CompletedOrder>> {
  @override
  List<CompletedOrder> build() =>
      List.of(MockSeedData.initialOrders(DateTime.now()));

  OrderRepository get _repo => ref.read(orderRepositoryProvider);

  Future<void> saveOrder(CompletedOrder order) async {
    await _repo.saveOrder(order);
    state = [order, ...state];
  }

  Future<void> updateOrder(CompletedOrder order) async {
    await _repo.updateOrder(order);
    state = [
      for (final existing in state)
        if (existing.id == order.id) order else existing,
    ];
  }

  int nextOrderNumber() {
    var maxNum = 100;
    for (final order in state) {
      final parsed = order.orderNumber ?? int.tryParse(order.displayNumber);
      if (parsed != null && parsed > maxNum) {
        maxNum = parsed;
      }
    }
    return maxNum + 1;
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<CompletedOrder>>(
  OrdersNotifier.new,
);

/// Optional uploaded GCash QR image path (stored in memory for this UI phase).
class GcashQrPathNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setPath(String? path) => state = path;
}

final gcashQrPathProvider = NotifierProvider<GcashQrPathNotifier, String?>(
  GcashQrPathNotifier.new,
);
