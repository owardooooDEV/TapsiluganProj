import '../models/order.dart';

/// Abstract contract for completed orders history.
abstract class OrderRepository {
  Future<List<CompletedOrder>> getOrders();
  Future<CompletedOrder> saveOrder(CompletedOrder order);
}
