import '../models/inventory_item.dart';
import '../models/meal.dart';

/// Abstract contract for inventory & stock adjustments.
abstract class InventoryRepository {
  List<InventoryItem> get itemsSync;
  Future<List<InventoryItem>> getItems();
  Future<InventoryItem> addItem(InventoryItem item);
  Future<InventoryItem> updateItem(InventoryItem item);
  Future<void> deleteItem(String itemId);

  /// Adjusts an item's quantity by [delta] (positive or negative),
  /// clamped at 0. [reason] is optional (e.g. "spoiled", "restock").
  Future<InventoryItem> adjustStock({
    required String itemId,
    required double delta,
    String? reason,
  });

  /// Deducts all linked ingredients for a completed order.
  Future<List<InventoryItem>> deductForMeals(Map<Meal, int> mealQuantities);

  /// Applies signed meal quantity deltas to inventory:
  /// positive deducts ingredients, negative returns them to stock.
  Future<List<InventoryItem>> applyMealDeltas(Map<Meal, int> mealDeltas);
}
