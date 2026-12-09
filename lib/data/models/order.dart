class OrderLineItem {
  final String mealId;
  final String mealName;
  final double unitPrice;
  final double unitCost;
  final int quantity;

  const OrderLineItem({
    required this.mealId,
    required this.mealName,
    required this.unitPrice,
    required this.unitCost,
    required this.quantity,
  });

  double get lineTotal => unitPrice * quantity;
  double get lineCost => unitCost * quantity;

  OrderLineItem copyWith({
    String? mealId,
    String? mealName,
    double? unitPrice,
    double? unitCost,
    int? quantity,
  }) {
    return OrderLineItem(
      mealId: mealId ?? this.mealId,
      mealName: mealName ?? this.mealName,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCost: unitCost ?? this.unitCost,
      quantity: quantity ?? this.quantity,
    );
  }
}

class CompletedOrder {
  final String id;
  final DateTime createdAt;
  final List<OrderLineItem> items;
  final double totalAmount;
  final double totalCost;
  final double? amountReceived;
  final double? changeGiven;

  const CompletedOrder({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.totalAmount,
    required this.totalCost,
    this.amountReceived,
    this.changeGiven,
  });

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get profit => totalAmount - totalCost;
}
