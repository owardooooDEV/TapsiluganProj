import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../models/meal.dart';
import '../models/order.dart';
import 'in_memory_repositories.dart';
import 'inventory_repository.dart';
import 'inventory_transaction_repository.dart';
import 'menu_repository.dart';
import 'order_repository.dart';
import 'supabase_storage_service.dart';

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

final inventoryTransactionRepositoryProvider =
    Provider<InventoryTransactionRepository>(
  (ref) => InMemoryInventoryTransactionRepository(),
);

// ---------------------------------------------------------------------------
// Shared Feature State Notifiers
// ---------------------------------------------------------------------------
class MenuNotifier extends Notifier<List<Meal>> {
  @override
  List<Meal> build() => List.of(_repo.itemsSync);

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
  List<InventoryItem> build() => List.of(_repo.itemsSync);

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
    final before = state.where((i) => i.id == itemId).firstOrNull;
    final updated = await _repo.adjustStock(
      itemId: itemId,
      delta: delta,
      reason: reason,
    );
    state = [
      for (final i in state)
        if (i.id == itemId) updated else i,
    ];
    if (before != null) {
      final actualDelta = updated.quantity - before.quantity;
      if (actualDelta.abs() > 0.0001) {
        final now = DateTime.now();
        await ref.read(inventoryTransactionsProvider.notifier).record([
          InventoryTransaction(
            id: 'invtx_${now.microsecondsSinceEpoch}_$itemId',
            createdAt: now,
            inventoryItemId: itemId,
            itemName: updated.name,
            unit: updated.unit,
            delta: actualDelta,
            previousQuantity: before.quantity,
            newQuantity: updated.quantity,
            type: InventoryTransactionType.manualAdjustment,
            note: reason,
          ),
        ]);
      }
    }
  }

  Future<void> deductForMeals(
    Map<Meal, int> mealQuantities, {
    String? orderId,
  }) async {
    final previousById = {for (final i in state) i.id: i};
    final mealNamesByItemId = <String, List<String>>{};

    for (final entry in mealQuantities.entries) {
      final meal = entry.key;
      final count = entry.value;
      if (count <= 0) continue;
      final label = '${meal.name} ×$count';
      for (final ingredient in meal.ingredients) {
        mealNamesByItemId
            .putIfAbsent(ingredient.inventoryItemId, () => [])
            .add(label);
      }
    }

    final updated = await _repo.deductForMeals(mealQuantities);
    state = List.of(updated);

    final now = DateTime.now();
    final txs = <InventoryTransaction>[];
    var seq = 0;
    for (final nextItem in updated) {
      final prevItem = previousById[nextItem.id];
      if (prevItem == null) continue;
      final delta = nextItem.quantity - prevItem.quantity;
      if (delta.abs() <= 0.0001) continue;
      final usedIn = mealNamesByItemId[nextItem.id]?.join(', ');
      txs.add(
        InventoryTransaction(
          id: 'invtx_${now.microsecondsSinceEpoch}_${seq++}_${nextItem.id}',
          createdAt: now,
          inventoryItemId: nextItem.id,
          itemName: nextItem.name,
          unit: nextItem.unit,
          delta: delta,
          previousQuantity: prevItem.quantity,
          newQuantity: nextItem.quantity,
          type: InventoryTransactionType.orderDeduction,
          orderId: orderId,
          note: usedIn,
        ),
      );
    }

    if (txs.isNotEmpty) {
      await ref.read(inventoryTransactionsProvider.notifier).record(txs);
    }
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
  List<CompletedOrder> build() => List.of(_repo.itemsSync);

  OrderRepository get _repo => ref.read(orderRepositoryProvider);

  Future<CompletedOrder> saveOrder(CompletedOrder order) async {
    final saved = await _repo.saveOrder(order);
    state = [saved, ...state];
    return saved;
  }

  Future<CompletedOrder> updateOrder(CompletedOrder order) async {
    final saved = await _repo.updateOrder(order);
    state = [
      for (final existing in state)
        if (existing.id == saved.id) saved else existing,
    ];
    return saved;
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

/// Initial GCash QR URL loaded from Supabase `app_settings` on startup.
final initialGcashQrPathProvider = Provider<String?>((ref) => null);

/// Uploaded GCash QR image path/URL, persisted to Supabase `app_settings`.
class GcashQrPathNotifier extends Notifier<String?> {
  @override
  String? build() => ref.watch(initialGcashQrPathProvider);

  void setPath(String? path) {
    state = path;
    SupabaseStorageService.saveGcashQrUrl(path);
  }
}

final gcashQrPathProvider = NotifierProvider<GcashQrPathNotifier, String?>(
  GcashQrPathNotifier.new,
);

class InventoryTransactionsNotifier
    extends Notifier<List<InventoryTransaction>> {
  @override
  List<InventoryTransaction> build() => List.of(_repo.itemsSync);

  InventoryTransactionRepository get _repo =>
      ref.read(inventoryTransactionRepositoryProvider);

  Future<void> record(List<InventoryTransaction> transactions) async {
    if (transactions.isEmpty) return;
    await _repo.recordTransactions(transactions);
    state = List.of(_repo.itemsSync);
  }
}

final inventoryTransactionsProvider = NotifierProvider<
    InventoryTransactionsNotifier, List<InventoryTransaction>>(
  InventoryTransactionsNotifier.new,
);
