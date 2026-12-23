import '../models/inventory_transaction.dart';

/// Abstract contract for inventory movement / stock transaction history.
abstract class InventoryTransactionRepository {
  List<InventoryTransaction> get itemsSync;
  Future<List<InventoryTransaction>> getTransactions();
  Future<void> recordTransactions(List<InventoryTransaction> transactions);
}
