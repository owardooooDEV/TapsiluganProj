import 'inventory_item.dart';

enum InventoryTransactionType {
  orderDeduction('Used in Order'),
  manualAdjustment('Manual Update');

  final String label;
  const InventoryTransactionType(this.label);
}

class InventoryTransaction {
  final String id;
  final DateTime createdAt;
  final String inventoryItemId;
  final String itemName;
  final StockUnit unit;
  final double delta;
  final double previousQuantity;
  final double newQuantity;
  final InventoryTransactionType type;
  final String? orderId;
  final String? note;

  const InventoryTransaction({
    required this.id,
    required this.createdAt,
    required this.inventoryItemId,
    required this.itemName,
    required this.unit,
    required this.delta,
    required this.previousQuantity,
    required this.newQuantity,
    required this.type,
    this.orderId,
    this.note,
  });

  String formatQuantity(double value) {
    final rounded = value.roundToDouble();
    final qtyStr = (value - rounded).abs() < 0.01
        ? rounded.toInt().toString()
        : value.toStringAsFixed(1);
    return '$qtyStr ${unit.label}';
  }

  String get formattedDelta {
    final sign = delta >= 0 ? '+' : '-';
    final absVal = delta.abs();
    final rounded = absVal.roundToDouble();
    final qtyStr = (absVal - rounded).abs() < 0.01
        ? rounded.toInt().toString()
        : absVal.toStringAsFixed(1);
    return '$sign$qtyStr ${unit.label}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'inventoryItemId': inventoryItemId,
        'itemName': itemName,
        'unit': unit.name,
        'delta': delta,
        'previousQuantity': previousQuantity,
        'newQuantity': newQuantity,
        'type': type.name,
        'orderId': orderId,
        'note': note,
      };

  factory InventoryTransaction.fromJson(Map<String, dynamic> json) {
    final unitName = json['unit'] as String;
    final unit = StockUnit.values.firstWhere(
      (u) => u.name == unitName,
      orElse: () => StockUnit.pcs,
    );
    final typeName = json['type'] as String;
    final type = InventoryTransactionType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => InventoryTransactionType.orderDeduction,
    );
    return InventoryTransaction(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      inventoryItemId: json['inventoryItemId'] as String,
      itemName: json['itemName'] as String,
      unit: unit,
      delta: (json['delta'] as num).toDouble(),
      previousQuantity: (json['previousQuantity'] as num).toDouble(),
      newQuantity: (json['newQuantity'] as num).toDouble(),
      type: type,
      orderId: json['orderId'] as String?,
      note: json['note'] as String?,
    );
  }
}
