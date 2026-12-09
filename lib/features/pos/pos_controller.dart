import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/inventory_item.dart';
import '../../data/models/meal.dart';
import '../../data/models/order.dart';
import '../../data/repositories/repository_providers.dart';

class PosState {
  /// Maps mealId -> quantity in current order.
  final Map<String, int> cart;
  final MealCategory? selectedCategory;

  const PosState({
    this.cart = const {},
    this.selectedCategory,
  });

  bool get isEmpty => cart.isEmpty;

  int get totalItemCount =>
      cart.values.fold<int>(0, (sum, qty) => sum + qty);

  PosState copyWith({
    Map<String, int>? cart,
    MealCategory? selectedCategory,
    bool clearCategory = false,
  }) {
    return PosState(
      cart: cart ?? this.cart,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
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

  /// Checks whether [meal] is out of stock before adding any servings,
  /// considering manual override and current inventory quantities.
  bool isMealOutOfStock(Meal meal, List<InventoryItem> inventory) {
    if (meal.isManuallyOutOfStock) return true;
    for (final req in meal.ingredients) {
      final inv = _findInventory(inventory, req.inventoryItemId);
      if (inv == null || inv.quantity < req.quantityPerMeal) {
        return true;
      }
    }
    return false;
  }

  /// Checks whether 1 more serving of [meal] can be added given what is
  /// already reserved by items in the current cart.
  bool canAddOneMore(
    Meal meal,
    List<Meal> allMeals,
    List<InventoryItem> inventory,
  ) {
    if (meal.isManuallyOutOfStock) return false;

    final reservedByCart = <String, double>{};
    for (final entry in state.cart.entries) {
      final cartMeal = _findMeal(allMeals, entry.key);
      if (cartMeal == null) continue;
      for (final req in cartMeal.ingredients) {
        reservedByCart[req.inventoryItemId] =
            (reservedByCart[req.inventoryItemId] ?? 0) +
                (req.quantityPerMeal * entry.value);
      }
    }

    for (final req in meal.ingredients) {
      final inv = _findInventory(inventory, req.inventoryItemId);
      if (inv == null) return false;
      final alreadyUsed = reservedByCart[req.inventoryItemId] ?? 0;
      if (inv.quantity - alreadyUsed < req.quantityPerMeal) {
        return false;
      }
    }
    return true;
  }

  AddMealResult addMeal(Meal meal) {
    final allMeals = ref.read(menuProvider);
    final inventory = ref.read(inventoryProvider);

    if (isMealOutOfStock(meal, inventory)) {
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

  void clearOrder() {
    state = state.copyWith(cart: const {});
  }

  double calculateCartTotal(List<Meal> allMeals) {
    double total = 0;
    for (final entry in state.cart.entries) {
      final meal = _findMeal(allMeals, entry.key);
      if (meal != null) {
        total += meal.price * entry.value;
      }
    }
    return total;
  }

  Future<CompletedOrder> completeOrder({double? amountReceived}) async {
    final allMeals = ref.read(menuProvider);
    final inventory = ref.read(inventoryProvider);

    final lineItems = <OrderLineItem>[];
    final mealQuantities = <Meal, int>{};
    double totalAmount = 0;
    double totalCost = 0;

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
      totalCost += lineItem.lineCost;
    }

    final double? changeGiven =
        amountReceived != null ? (amountReceived - totalAmount) : null;

    final order = CompletedOrder(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      items: lineItems,
      totalAmount: totalAmount,
      totalCost: totalCost,
      amountReceived: amountReceived,
      changeGiven: changeGiven,
    );

    await ref.read(inventoryProvider.notifier).deductForMeals(mealQuantities);
    await ref.read(ordersProvider.notifier).saveOrder(order);
    clearOrder();

    return order;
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
