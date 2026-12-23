import '../models/order.dart';

/// Abstract contract for completed orders history.
/// Each order includes payment method details (`cash` / `gcash`, optional
/// `gcashReference`), full `payments` list (including edit payments/refunds),
/// and `editLog`.
abstract class OrderRepository {
  List<CompletedOrder> get itemsSync;
  Future<List<CompletedOrder>> getOrders();
  Future<CompletedOrder> saveOrder(CompletedOrder order);
  Future<CompletedOrder> updateOrder(CompletedOrder order);
}
