import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/inventory_item.dart';
import '../../data/models/meal.dart';
import '../../data/models/order.dart';
import '../../data/repositories/repository_providers.dart';
import 'payment_sheet.dart';

class PosState {
  /// Maps mealId -> quantity in current order.
  final Map<String, int> cart;
  final MealCategory? selectedCategory;
  final OrderType orderType;

  /// Non-null when editing an existing completed order from today.
  final CompletedOrder? editingOrder;

  /// Snapshot of item quantities before editing started (for diff/inventory).
  final Map<String, int> originalCart;

  /// Preserves any in-progress new order while editing a past order.
  final Map<String, int>? savedDraftCart;

  const PosState({
    this.cart = const {},
    this.selectedCategory,
    this.orderType = OrderType.dineIn,
    this.editingOrder,
    this.originalCart = const {},
    this.savedDraftCart,
  });

  bool get isEmpty => cart.isEmpty;
  bool get isEditing => editingOrder != null;

  int get totalItemCount =>
      cart.values.fold<int>(0, (sum, qty) => sum + qty);

  /// True if the edited cart differs from the original order's items.
  bool get hasEditChanges {
    if (!isEditing) return false;
    final keys = {...originalCart.keys, ...cart.keys};
    for (final key in keys) {
      if ((originalCart[key] ?? 0) != (cart[key] ?? 0)) return true;
    }
    return false;
  }

  PosState copyWith({
    Map<String, int>? cart,
    MealCategory? selectedCategory,
    bool clearCategory = false,
    OrderType? orderType,
    CompletedOrder? editingOrder,
    bool clearEditingOrder = false,
    Map<String, int>? originalCart,
    Map<String, int>? savedDraftCart,
    bool clearSavedDraftCart = false,
  }) {
    return PosState(
      cart: cart ?? this.cart,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      orderType: orderType ?? this.orderType,
      editingOrder:
          clearEditingOrder ? null : (editingOrder ?? this.editingOrder),
      originalCart: originalCart ?? this.originalCart,
      savedDraftCart:
          clearSavedDraftCart ? null : (savedDraftCart ?? this.savedDraftCart),
    );
  }
}

enum AddMealResult {
  added,
  outOfStock,
  insufficientIngredients,
}

class PosController extends Notifier<PosState> {
  @override
  PosState build() => const PosState();

  void selectCategory(MealCategory? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  /// Enters edit mode for an existing order while preserving any draft cart.
  void beginEditing(CompletedOrder order) {
    final origCart = <String, int>{};
    for (final item in order.items) {
      origCart[item.mealId] = (origCart[item.mealId] ?? 0) + item.quantity;
    }

    final draftToKeep =
        state.isEditing ? state.savedDraftCart : Map<String, int>.from(state.cart);

    state = PosState(
      cart: Map<String, int>.from(origCart),
      selectedCategory: null,
      editingOrder: order,
      originalCart: Map<String, int>.unmodifiable(origCart),
      savedDraftCart: draftToKeep,
    );
  }

  /// Exits edit mode and restores the previous draft new-order cart.
  void cancelEditing() {
    state = PosState(
      cart: state.savedDraftCart ?? const {},
      selectedCategory: null,
    );
  }

  /// Checks whether [meal] is out of stock before adding any servings,
  /// considering manual override, current inventory, and (when editing)
  /// ingredients already allocated to the original order.
  bool isMealOutOfStock(
    Meal meal,
    List<InventoryItem> inventory, {
    List<Meal>? allMeals,
  }) {
    if (meal.isManuallyOutOfStock) return true;
    final originalUsed = state.isEditing
        ? _sumIngredientsForMap(state.originalCart, allMeals ?? ref.read(menuProvider))
        : const <String, double>{};

    for (final req in meal.ingredients) {
      final inv = _findInventory(inventory, req.inventoryItemId);
      final available = (inv?.quantity ?? 0) + (originalUsed[req.inventoryItemId] ?? 0);
      if (inv == null || available < req.quantityPerMeal) {
        return true;
      }
    }
    return false;
  }

  /// Checks whether 1 more serving of [meal] can be added given what is
  /// already reserved by items in the current cart (and returned from original
  /// order when editing).
  bool canAddOneMore(
    Meal meal,
    List<Meal> allMeals,
    List<InventoryItem> inventory,
  ) {
    if (meal.isManuallyOutOfStock) return false;

    final originalUsed = state.isEditing
        ? _sumIngredientsForMap(state.originalCart, allMeals)
        : const <String, double>{};
    final reservedByCart = _sumIngredientsForMap(state.cart, allMeals);

    for (final req in meal.ingredients) {
      final inv = _findInventory(inventory, req.inventoryItemId);
      if (inv == null) return false;
      final available = inv.quantity + (originalUsed[req.inventoryItemId] ?? 0);
      final alreadyUsed = reservedByCart[req.inventoryItemId] ?? 0;
      if (available - alreadyUsed < req.quantityPerMeal) {
        return false;
      }
    }
    return true;
  }

  AddMealResult addMeal(Meal meal) {
    final allMeals = ref.read(menuProvider);
    final inventory = ref.read(inventoryProvider);

    if (isMealOutOfStock(meal, inventory, allMeals: allMeals)) {
      return AddMealResult.outOfStock;
    }
    if (!canAddOneMore(meal, allMeals, inventory)) {
      return AddMealResult.insufficientIngredients;
    }

    final nextCart = Map<String, int>.from(state.cart);
    nextCart[meal.id] = (nextCart[meal.id] ?? 0) + 1;
    state = state.copyWith(cart: nextCart);
    return AddMealResult.added;
  }

  void decrementMeal(String mealId) {
    final currentQty = state.cart[mealId] ?? 0;
    if (currentQty <= 0) return;

    final nextCart = Map<String, int>.from(state.cart);
    if (currentQty == 1) {
      nextCart.remove(mealId);
    } else {
      nextCart[mealId] = currentQty - 1;
    }
    state = state.copyWith(cart: nextCart);
  }

  void removeMeal(String mealId) {
    if (!state.cart.containsKey(mealId)) return;
    final nextCart = Map<String, int>.from(state.cart)..remove(mealId);
    state = state.copyWith(cart: nextCart);
  }

  void setOrderType(OrderType type) {
    state = state.copyWith(orderType: type);
  }

  void clearOrder() {
    state = state.copyWith(cart: const {}, orderType: OrderType.dineIn);
  }

  double unitPriceForMeal(Meal meal) {
    final editing = state.editingOrder;
    if (editing != null) {
      for (final item in editing.items) {
        if (item.mealId == meal.id) return item.unitPrice;
      }
    }
    return meal.price;
  }

  double calculateCartTotal(List<Meal> allMeals) {
    double total = 0;
    for (final entry in state.cart.entries) {
      final meal = _findMeal(allMeals, entry.key);
      if (meal != null) {
        total += unitPriceForMeal(meal) * entry.value;
      } else if (state.editingOrder != null) {
        final origItem = state.editingOrder!.items
            .where((i) => i.mealId == entry.key)
            .firstOrNull;
        if (origItem != null) {
          total += origItem.unitPrice * entry.value;
        }
      }
    }
    return total;
  }

  Future<CompletedOrder> completeOrder({required PaymentResult payment}) async {
    final allMeals = ref.read(menuProvider);
    final inventory = ref.read(inventoryProvider);
    final now = DateTime.now();

    final lineItems = <OrderLineItem>[];
    final mealQuantities = <Meal, int>{};
    double totalAmount = 0;

    for (final entry in state.cart.entries) {
      final meal = _findMeal(allMeals, entry.key);
      if (meal == null || entry.value <= 0) continue;

      final unitCost = _calculateMealUnitCost(meal, inventory);
      final lineItem = OrderLineItem(
        mealId: meal.id,
        mealName: meal.name,
        unitPrice: meal.price,
        unitCost: unitCost,
        quantity: entry.value,
      );
      lineItems.add(lineItem);
      mealQuantities[meal] = entry.value;
      totalAmount += lineItem.lineTotal;
    }

    final orderNumber = ref.read(ordersProvider.notifier).nextOrderNumber();
    final order = CompletedOrder(
      id: 'ord_${now.millisecondsSinceEpoch}',
      orderNumber: orderNumber,
      createdAt: now,
      orderType: state.orderType,
      items: lineItems,
      payments: [
        OrderPayment(
          method: payment.method,
          amount: totalAmount,
          gcashReference: payment.gcashReference,
          timestamp: now,
        ),
      ],
      amountReceived: payment.amountReceived,
      changeGiven: payment.method == PaymentMethod.gcash
          ? 0
          : payment.changeGiven,
    );

    final savedOrder = await ref.read(ordersProvider.notifier).saveOrder(order);
    await ref
        .read(inventoryProvider.notifier)
        .deductForMeals(mealQuantities, orderId: savedOrder.id);
    clearOrder();

    return savedOrder;
  }

  /// Saves edits to the currently opened order, applying ONLY the inventory
  /// delta and appending payment/refund + edit log entries.
  Future<CompletedOrder> saveOrderEdit({
    PaymentResult? extraPayment,
    PaymentMethod? refundMethod,
  }) async {
    final originalOrder = state.editingOrder;
    if (originalOrder == null) {
      throw StateError('No order is currently being edited.');
    }

    final allMeals = ref.read(menuProvider);
    final inventory = ref.read(inventoryProvider);
    final now = DateTime.now();

    final origItemByMeal = <String, OrderLineItem>{
      for (final item in originalOrder.items) item.mealId: item,
    };

    // Build updated line items, keeping historical price/cost for existing lines.
    final updatedItems = <OrderLineItem>[];
    for (final entry in state.cart.entries) {
      if (entry.value <= 0) continue;
      final origItem = origItemByMeal[entry.key];
      final meal = _findMeal(allMeals, entry.key);
      if (origItem != null) {
        updatedItems.add(origItem.copyWith(quantity: entry.value));
      } else if (meal != null) {
        updatedItems.add(
          OrderLineItem(
            mealId: meal.id,
            mealName: meal.name,
            unitPrice: meal.price,
            unitCost: _calculateMealUnitCost(meal, inventory),
            quantity: entry.value,
          ),
        );
      }
    }

    // Build signed meal deltas & human-readable edit log entries.
    final mealDeltas = <Meal, int>{};
    final newEntries = <OrderEditEntry>[];
    final allKeys = {...state.originalCart.keys, ...state.cart.keys};

    for (final mealId in allKeys) {
      final origQty = state.originalCart[mealId] ?? 0;
      final newQty = state.cart[mealId] ?? 0;
      final delta = newQty - origQty;
      if (delta == 0) continue;

      final meal = _findMeal(allMeals, mealId);
      final name = meal?.name ?? origItemByMeal[mealId]?.mealName ?? mealId;
      if (meal != null) {
        mealDeltas[meal] = delta;
      }

      if (delta > 0) {
        newEntries.add(
          OrderEditEntry(
            timestamp: now,
            description: 'Added $name ×$delta',
          ),
        );
      } else {
        newEntries.add(
          OrderEditEntry(
            timestamp: now,
            description: 'Removed $name ×${delta.abs()}',
          ),
        );
      }
    }

    final newTotal =
        updatedItems.fold<double>(0, (sum, i) => sum + i.lineTotal);
    final diff = newTotal - originalOrder.totalAmount;

    final updatedPayments = List<OrderPayment>.from(originalOrder.payments);
    if (diff > 0.005 && extraPayment != null) {
      updatedPayments.add(
        OrderPayment(
          method: extraPayment.method,
          amount: diff,
          gcashReference: extraPayment.gcashReference,
          timestamp: now,
        ),
      );
    } else if (diff < -0.005 && refundMethod != null) {
      updatedPayments.add(
        OrderPayment(
          method: refundMethod,
          amount: diff, // negative payment records refund
          timestamp: now,
        ),
      );
    }

    final updatedOrder = originalOrder.copyWith(
      items: updatedItems,
      payments: updatedPayments,
      editLog: [...originalOrder.editLog, ...newEntries],
    );

    final savedOrder =
        await ref.read(ordersProvider.notifier).updateOrder(updatedOrder);
    if (mealDeltas.isNotEmpty) {
      await ref.read(inventoryProvider.notifier).applyMealDeltas(mealDeltas);
    }
    cancelEditing();

    return savedOrder;
  }

  Map<String, double> _sumIngredientsForMap(
    Map<String, int> mealMap,
    List<Meal> allMeals,
  ) {
    final totals = <String, double>{};
    for (final entry in mealMap.entries) {
      final meal = _findMeal(allMeals, entry.key);
      if (meal == null) continue;
      for (final req in meal.ingredients) {
        totals[req.inventoryItemId] =
            (totals[req.inventoryItemId] ?? 0) +
                (req.quantityPerMeal * entry.value);
      }
    }
    return totals;
  }

  double _calculateMealUnitCost(Meal meal, List<InventoryItem> inventory) {
    double cost = 0;
    for (final req in meal.ingredients) {
      final inv = _findInventory(inventory, req.inventoryItemId);
      if (inv?.costPerUnit != null) {
        cost += inv!.costPerUnit! * req.quantityPerMeal;
      }
    }
    return cost;
  }

  Meal? _findMeal(List<Meal> meals, String id) {
    for (final m in meals) {
      if (m.id == id) return m;
    }
    return null;
  }

  InventoryItem? _findInventory(List<InventoryItem> items, String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }
}

final posControllerProvider = NotifierProvider<PosController, PosState>(
  PosController.new,
);
