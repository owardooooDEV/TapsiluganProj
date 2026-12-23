import 'dart:convert';
import 'dart:io';

import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../models/meal.dart';
import '../models/order.dart';
import 'inventory_repository.dart';
import 'inventory_transaction_repository.dart';
import 'menu_repository.dart';
import 'mock_seed_data.dart';
import 'order_repository.dart';

/// Shared JSON file persistence helper for local repositories.
class _JsonListStore<T> {
  final File file;
  final T Function(Map<String, dynamic>) fromJson;
  final Map<String, dynamic> Function(T) toJson;

  _JsonListStore({
    required Directory directory,
    required String fileName,
    required this.fromJson,
    required this.toJson,
  }) : file = File('${directory.path}${Platform.pathSeparator}$fileName');

  Future<List<T>> loadOrSeed(List<T> Function() seed) async {
    if (await file.exists()) {
      try {
        final raw = await file.readAsString();
        final decoded = jsonDecode(raw) as List<dynamic>;
        return decoded
            .map((e) => fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        // Fall back to seed if the file is corrupted or unreadable.
      }
    }
    final initial = List.of(seed());
    await save(initial);
    return initial;
  }

  Future<void> save(List<T> items) async {
    await file.parent.create(recursive: true);
    final payload = jsonEncode(items.map(toJson).toList());
    await file.writeAsString(payload, flush: true);
  }
}

class LocalMenuRepository implements MenuRepository {
  final _JsonListStore<Meal> _store;
  final List<Meal> _meals;

  LocalMenuRepository._(this._store, this._meals);

  static Future<LocalMenuRepository> create(Directory directory) async {
    final store = _JsonListStore<Meal>(
      directory: directory,
      fileName: 'meals.json',
      fromJson: Meal.fromJson,
      toJson: (m) => m.toJson(),
    );
    final meals = await store.loadOrSeed(MockSeedData.initialMeals);
    return LocalMenuRepository._(store, meals);
  }

  @override
  List<Meal> get itemsSync => List.unmodifiable(_meals);

  @override
  Future<List<Meal>> getMeals() async => itemsSync;

  @override
  Future<Meal> addMeal(Meal meal) async {
    _meals.add(meal);
    await _store.save(_meals);
    return meal;
  }

  @override
  Future<Meal> updateMeal(Meal meal) async {
    final index = _meals.indexWhere((m) => m.id == meal.id);
    if (index != -1) {
      _meals[index] = meal;
      await _store.save(_meals);
    }
    return meal;
  }

  @override
  Future<void> deleteMeal(String mealId) async {
    _meals.removeWhere((m) => m.id == mealId);
    await _store.save(_meals);
  }
}

class LocalInventoryRepository implements InventoryRepository {
  final _JsonListStore<InventoryItem> _store;
  final List<InventoryItem> _items;

  LocalInventoryRepository._(this._store, this._items);

  static Future<LocalInventoryRepository> create(Directory directory) async {
    final store = _JsonListStore<InventoryItem>(
      directory: directory,
      fileName: 'inventory.json',
      fromJson: InventoryItem.fromJson,
      toJson: (i) => i.toJson(),
    );
    final items = await store.loadOrSeed(MockSeedData.initialInventory);
    return LocalInventoryRepository._(store, items);
  }

  @override
  List<InventoryItem> get itemsSync => List.unmodifiable(_items);

  @override
  Future<List<InventoryItem>> getItems() async => itemsSync;

  @override
  Future<InventoryItem> addItem(InventoryItem item) async {
    _items.add(item);
    await _store.save(_items);
    return item;
  }

  @override
  Future<InventoryItem> updateItem(InventoryItem item) async {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
      await _store.save(_items);
    }
    return item;
  }

  @override
  Future<void> deleteItem(String itemId) async {
    _items.removeWhere((i) => i.id == itemId);
    await _store.save(_items);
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
    await _store.save(_items);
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
    await _store.save(_items);
    return itemsSync;
  }
}

class LocalOrderRepository implements OrderRepository {
  final _JsonListStore<CompletedOrder> _store;
  final List<CompletedOrder> _orders;

  LocalOrderRepository._(this._store, this._orders);

  static Future<LocalOrderRepository> create(Directory directory) async {
    final store = _JsonListStore<CompletedOrder>(
      directory: directory,
      fileName: 'orders.json',
      fromJson: CompletedOrder.fromJson,
      toJson: (o) => o.toJson(),
    );
    final orders = await store.loadOrSeed(
      () => MockSeedData.initialOrders(DateTime.now()),
    );
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return LocalOrderRepository._(store, orders);
  }

  @override
  List<CompletedOrder> get itemsSync => List.unmodifiable(_orders);

  @override
  Future<List<CompletedOrder>> getOrders() async => itemsSync;

  @override
  Future<CompletedOrder> saveOrder(CompletedOrder order) async {
    _orders.insert(0, order);
    await _store.save(_orders);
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
    await _store.save(_orders);
    return order;
  }
}

class LocalInventoryTransactionRepository
    implements InventoryTransactionRepository {
  final _JsonListStore<InventoryTransaction> _store;
  final List<InventoryTransaction> _transactions;

  LocalInventoryTransactionRepository._(this._store, this._transactions);

  static Future<LocalInventoryTransactionRepository> create(
    Directory directory,
  ) async {
    final store = _JsonListStore<InventoryTransaction>(
      directory: directory,
      fileName: 'inventory_transactions.json',
      fromJson: InventoryTransaction.fromJson,
      toJson: (t) => t.toJson(),
    );
    final txs = await store.loadOrSeed(() => const []);
    txs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return LocalInventoryTransactionRepository._(store, txs);
  }

  @override
  List<InventoryTransaction> get itemsSync => List.unmodifiable(_transactions);

  @override
  Future<List<InventoryTransaction>> getTransactions() async => itemsSync;

  @override
  Future<void> recordTransactions(
    List<InventoryTransaction> transactions,
  ) async {
    if (transactions.isEmpty) return;
    _transactions.insertAll(0, transactions);
    await _store.save(_transactions);
  }
}
