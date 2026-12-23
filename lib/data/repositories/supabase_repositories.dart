import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../models/meal.dart';
import '../models/order.dart';
import 'inventory_repository.dart';
import 'inventory_transaction_repository.dart';
import 'menu_repository.dart';
import 'order_repository.dart';

String _mealCategoryToDb(MealCategory category) {
  return switch (category) {
    MealCategory.silog => 'silog',
    MealCategory.noodles => 'noodles',
    MealCategory.riceMeals => 'rice_meals',
    MealCategory.extras => 'extras',
  };
}

MealCategory _mealCategoryFromDb(String? raw) {
  return switch (raw) {
    'silog' => MealCategory.silog,
    'noodles' => MealCategory.noodles,
    'rice_meals' => MealCategory.riceMeals,
    'extras' => MealCategory.extras,
    _ => MealCategory.silog,
  };
}

StockUnit _stockUnitFromDb(String? raw) {
  return switch (raw) {
    'pcs' => StockUnit.pcs,
    'kg' => StockUnit.kg,
    'servings' => StockUnit.servings,
    _ => StockUnit.pcs,
  };
}

PaymentMethod _paymentMethodFromDb(String? raw) {
  return raw == 'gcash' ? PaymentMethod.gcash : PaymentMethod.cash;
}

InventoryTransactionType _txTypeFromDb(String? raw) {
  return raw == 'manual_adjustment'
      ? InventoryTransactionType.manualAdjustment
      : InventoryTransactionType.orderDeduction;
}

class SupabaseMenuRepository implements MenuRepository {
  final SupabaseClient _client;
  List<Meal> _cache;

  SupabaseMenuRepository._(this._client, this._cache);

  static Future<SupabaseMenuRepository> create(SupabaseClient client) async {
    final repo = SupabaseMenuRepository._(client, []);
    await repo.getMeals();
    return repo;
  }

  @override
  List<Meal> get itemsSync => List.unmodifiable(_cache);

  @override
  Future<List<Meal>> getMeals() async {
    final rows = await _client
        .from('meals')
        .select('*, meal_ingredients(inventory_item_id, qty_per_meal)')
        .isFilter('archived_at', null)
        .order('sort_order', ascending: true)
        .order('name', ascending: true);

    _cache = (rows as List<dynamic>).map((raw) {
      final map = raw as Map<String, dynamic>;
      final rawIngs = map['meal_ingredients'] as List<dynamic>? ?? const [];
      return Meal(
        id: map['id'] as String,
        name: map['name'] as String,
        price: (map['price'] as num).toDouble(),
        category: _mealCategoryFromDb(map['category'] as String?),
        photoPath: map['photo_path'] as String?,
        isManuallyOutOfStock: map['sold_out'] as bool? ?? false,
        ingredients: rawIngs.map((i) {
          final ing = i as Map<String, dynamic>;
          return MealIngredient(
            inventoryItemId: ing['inventory_item_id'] as String,
            quantityPerMeal: (ing['qty_per_meal'] as num).toDouble(),
          );
        }).toList(),
      );
    }).toList();

    return itemsSync;
  }

  @override
  Future<Meal> addMeal(Meal meal) async {
    await _client.from('meals').insert({
      'id': meal.id,
      'name': meal.name,
      'price': meal.price,
      'category': _mealCategoryToDb(meal.category),
      'photo_path': meal.photoPath,
      'sold_out': meal.isManuallyOutOfStock,
      'sort_order': _cache.length + 1,
    });
    await _replaceIngredients(meal);
    _cache = [..._cache, meal];
    return meal;
  }

  @override
  Future<Meal> updateMeal(Meal meal) async {
    await _client.from('meals').update({
      'name': meal.name,
      'price': meal.price,
      'category': _mealCategoryToDb(meal.category),
      'photo_path': meal.photoPath,
      'sold_out': meal.isManuallyOutOfStock,
    }).eq('id', meal.id);
    await _replaceIngredients(meal);
    _cache = [
      for (final m in _cache)
        if (m.id == meal.id) meal else m,
    ];
    return meal;
  }

  @override
  Future<void> deleteMeal(String mealId) async {
    // Archive instead of hard-delete so historical orders stay intact.
    await _client.from('meals').update({
      'archived_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', mealId);
    _cache = _cache.where((m) => m.id != mealId).toList();
  }

  Future<void> _replaceIngredients(Meal meal) async {
    await _client.from('meal_ingredients').delete().eq('meal_id', meal.id);
    if (meal.ingredients.isEmpty) return;
    await _client.from('meal_ingredients').insert([
      for (final ing in meal.ingredients)
        {
          'meal_id': meal.id,
          'inventory_item_id': ing.inventoryItemId,
          'qty_per_meal': ing.quantityPerMeal,
        },
    ]);
  }
}

class SupabaseInventoryRepository implements InventoryRepository {
  final SupabaseClient _client;
  List<InventoryItem> _cache;

  SupabaseInventoryRepository._(this._client, this._cache);

  static Future<SupabaseInventoryRepository> create(
    SupabaseClient client,
  ) async {
    final repo = SupabaseInventoryRepository._(client, []);
    await repo.getItems();
    return repo;
  }

  @override
  List<InventoryItem> get itemsSync => List.unmodifiable(_cache);

  InventoryItem _fromRow(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'] as String,
      name: map['name'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: _stockUnitFromDb(map['unit'] as String?),
      lowStockThreshold: (map['low_stock_threshold'] as num).toDouble(),
      costPerUnit: (map['cost_per_unit'] as num?)?.toDouble(),
    );
  }

  @override
  Future<List<InventoryItem>> getItems() async {
    final rows = await _client
        .from('inventory_items')
        .select()
        .isFilter('archived_at', null)
        .order('name', ascending: true);

    _cache = (rows as List<dynamic>)
        .map((r) => _fromRow(r as Map<String, dynamic>))
        .toList();
    return itemsSync;
  }

  @override
  Future<InventoryItem> addItem(InventoryItem item) async {
    await _client.from('inventory_items').insert({
      'id': item.id,
      'name': item.name,
      'unit': item.unit.name,
      'quantity': item.quantity,
      'low_stock_threshold': item.lowStockThreshold,
      'cost_per_unit': item.costPerUnit,
    });
    _cache = [..._cache, item];
    return item;
  }

  @override
  Future<InventoryItem> updateItem(InventoryItem item) async {
    await _client.from('inventory_items').update({
      'name': item.name,
      'unit': item.unit.name,
      'quantity': item.quantity,
      'low_stock_threshold': item.lowStockThreshold,
      'cost_per_unit': item.costPerUnit,
    }).eq('id', item.id);
    _cache = [
      for (final i in _cache)
        if (i.id == item.id) item else i,
    ];
    return item;
  }

  @override
  Future<void> deleteItem(String itemId) async {
    // Archive instead of hard-delete so historical logs stay intact.
    await _client.from('inventory_items').update({
      'archived_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', itemId);
    _cache = _cache.where((i) => i.id != itemId).toList();
  }

  @override
  Future<InventoryItem> adjustStock({
    required String itemId,
    required double delta,
    String? reason,
  }) async {
    final row = await _client.rpc(
      'adjust_stock',
      params: {
        'p_item_id': itemId,
        'p_delta': delta,
        'p_reason': reason,
      },
    );
    final updated = _fromRow(row as Map<String, dynamic>);
    _cache = [
      for (final i in _cache)
        if (i.id == itemId) updated else i,
    ];
    return updated;
  }

  /// Stock deduction is handled atomically inside Postgres `complete_order`.
  /// Calling this refreshes the local cache from the server.
  @override
  Future<List<InventoryItem>> deductForMeals(
    Map<Meal, int> mealQuantities,
  ) =>
      getItems();

  /// Stock delta is handled atomically inside Postgres `edit_order`.
  /// Calling this refreshes the local cache from the server.
  @override
  Future<List<InventoryItem>> applyMealDeltas(Map<Meal, int> mealDeltas) =>
      getItems();
}

class SupabaseOrderRepository implements OrderRepository {
  final SupabaseClient _client;
  List<CompletedOrder> _cache;

  SupabaseOrderRepository._(this._client, this._cache);

  static Future<SupabaseOrderRepository> create(SupabaseClient client) async {
    final repo = SupabaseOrderRepository._(client, []);
    await repo.getOrders();
    return repo;
  }

  @override
  List<CompletedOrder> get itemsSync => List.unmodifiable(_cache);

  CompletedOrder _fromRow(Map<String, dynamic> map) {
    final rawItems = map['order_items'] as List<dynamic>? ?? const [];
    final rawPayments = map['order_payments'] as List<dynamic>? ?? const [];
    final rawEdits = map['order_edit_log'] as List<dynamic>? ?? const [];

    final payments = rawPayments.map((p) {
      final pm = p as Map<String, dynamic>;
      return OrderPayment(
        method: _paymentMethodFromDb(pm['method'] as String?),
        amount: (pm['amount'] as num).toDouble(),
        gcashReference: pm['gcash_reference'] as String?,
        timestamp: DateTime.parse(pm['created_at'] as String).toLocal(),
      );
    }).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final editLog = rawEdits.map((e) {
      final em = e as Map<String, dynamic>;
      return OrderEditEntry(
        timestamp: DateTime.parse(em['created_at'] as String).toLocal(),
        description: em['description'] as String,
      );
    }).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return CompletedOrder(
      id: map['id'] as String,
      orderNumber: (map['order_number'] as num?)?.toInt(),
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
      orderType: map['order_type'] == 'take_out'
          ? OrderType.takeOut
          : OrderType.dineIn,
      items: rawItems.map((i) {
        final im = i as Map<String, dynamic>;
        return OrderLineItem(
          mealId: im['meal_id'] as String,
          mealName: im['meal_name'] as String,
          unitPrice: (im['unit_price'] as num).toDouble(),
          unitCost: (im['unit_cost'] as num).toDouble(),
          quantity: (im['quantity'] as num).toInt(),
        );
      }).toList(),
      payments: payments,
      editLog: editLog,
      amountReceived: (map['amount_received'] as num?)?.toDouble(),
      changeGiven: (map['change_given'] as num?)?.toDouble(),
    );
  }

  @override
  Future<List<CompletedOrder>> getOrders() async {
    final rows = await _client
        .from('orders')
        .select('*, order_items(*), order_payments(*), order_edit_log(*)')
        .order('created_at', ascending: false);

    _cache = (rows as List<dynamic>)
        .map((r) => _fromRow(r as Map<String, dynamic>))
        .toList();
    return itemsSync;
  }

  Future<CompletedOrder> _fetchOrderById(String orderId) async {
    final row = await _client
        .from('orders')
        .select('*, order_items(*), order_payments(*), order_edit_log(*)')
        .eq('id', orderId)
        .single();
    return _fromRow(row);
  }

  @override
  Future<CompletedOrder> saveOrder(CompletedOrder order) async {
    final primaryPayment = order.payments.isNotEmpty
        ? order.payments.first
        : OrderPayment(
            method: PaymentMethod.cash,
            amount: order.totalAmount,
            timestamp: order.createdAt,
          );

    final orderId = await _client.rpc(
      'complete_order',
      params: {
        'p_items': [
          for (final item in order.items)
            {'meal_id': item.mealId, 'quantity': item.quantity},
        ],
        'p_method': primaryPayment.method.name,
        'p_amount_received': order.amountReceived,
        'p_gcash_reference': primaryPayment.gcashReference,
        'p_order_type': order.orderType == OrderType.takeOut
            ? 'take_out'
            : 'dine_in',
      },
    ) as String;

    final saved = await _fetchOrderById(orderId);
    _cache = [saved, ..._cache];
    return saved;
  }

  @override
  Future<CompletedOrder> updateOrder(CompletedOrder order) async {
    final existing = _cache.where((o) => o.id == order.id).firstOrNull;
    final previousCount = existing?.payments.length ?? 0;
    final newPayment = order.payments.length > previousCount
        ? order.payments.last
        : null;

    await _client.rpc(
      'edit_order',
      params: {
        'p_order_id': order.id,
        'p_items': [
          for (final item in order.items)
            {'meal_id': item.mealId, 'quantity': item.quantity},
        ],
        'p_method': newPayment?.method.name,
        'p_payment_amount': newPayment?.amount,
        'p_gcash_reference': newPayment?.gcashReference,
      },
    );

    final updated = await _fetchOrderById(order.id);
    _cache = [
      for (final o in _cache)
        if (o.id == updated.id) updated else o,
    ];
    return updated;
  }
}

class SupabaseInventoryTransactionRepository
    implements InventoryTransactionRepository {
  final SupabaseClient _client;
  List<InventoryTransaction> _cache;

  SupabaseInventoryTransactionRepository._(this._client, this._cache);

  static Future<SupabaseInventoryTransactionRepository> create(
    SupabaseClient client,
  ) async {
    final repo = SupabaseInventoryTransactionRepository._(client, []);
    await repo.getTransactions();
    return repo;
  }

  @override
  List<InventoryTransaction> get itemsSync => List.unmodifiable(_cache);

  @override
  Future<List<InventoryTransaction>> getTransactions() async {
    final rows = await _client
        .from('inventory_transactions')
        .select()
        .order('created_at', ascending: false)
        .limit(200);

    _cache = (rows as List<dynamic>).map((raw) {
      final map = raw as Map<String, dynamic>;
      return InventoryTransaction(
        id: map['id'] as String,
        createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
        inventoryItemId: map['inventory_item_id'] as String,
        itemName: map['item_name'] as String,
        unit: _stockUnitFromDb(map['unit'] as String?),
        delta: (map['delta'] as num).toDouble(),
        previousQuantity: (map['previous_quantity'] as num).toDouble(),
        newQuantity: (map['new_quantity'] as num).toDouble(),
        type: _txTypeFromDb(map['type'] as String?),
        orderId: map['order_id'] as String?,
        note: map['note'] as String?,
      );
    }).toList();

    return itemsSync;
  }

  /// Transactions are written atomically by Postgres RPCs (`complete_order`,
  /// `edit_order`, `adjust_stock`). Refresh the cache from Supabase.
  @override
  Future<void> recordTransactions(
    List<InventoryTransaction> transactions,
  ) async {
    await getTransactions();
  }
}
