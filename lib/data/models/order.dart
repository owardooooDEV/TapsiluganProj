enum PaymentMethod {
  cash('Cash'),
  gcash('GCash');

  final String label;
  const PaymentMethod(this.label);
}

/// Records an individual payment or refund against an order.
/// Positive [amount] is a payment; negative [amount] is a refund.
class OrderPayment {
  final PaymentMethod method;
  final double amount;
  final String? gcashReference;
  final DateTime timestamp;

  const OrderPayment({
    required this.method,
    required this.amount,
    this.gcashReference,
    required this.timestamp,
  });

  bool get isRefund => amount < 0;
}

/// Audit log entry recorded whenever a completed order is edited.
class OrderEditEntry {
  final DateTime timestamp;
  final String description;

  const OrderEditEntry({
    required this.timestamp,
    required this.description,
  });
}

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
  final int? orderNumber;
  final DateTime createdAt;
  final List<OrderLineItem> items;
  final List<OrderPayment> payments;
  final List<OrderEditEntry> editLog;
  final double? amountReceived;
  final double? changeGiven;

  const CompletedOrder({
    required this.id,
    this.orderNumber,
    required this.createdAt,
    required this.items,
    required this.payments,
    this.editLog = const [],
    this.amountReceived,
    this.changeGiven,
  });

  /// Friendly display number for headers such as "Editing Order #101".
  String get displayNumber {
    if (orderNumber != null) return orderNumber.toString();
    final digits = id.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return id;
    return digits.length > 4 ? digits.substring(digits.length - 4) : digits;
  }

  double get totalAmount =>
      items.fold<double>(0, (sum, item) => sum + item.lineTotal);

  double get totalCost =>
      items.fold<double>(0, (sum, item) => sum + item.lineCost);

  double get amountPaid =>
      payments.fold<double>(0, (sum, p) => sum + p.amount);

  double get cashPaid => payments
      .where((p) => p.method == PaymentMethod.cash)
      .fold<double>(0, (sum, p) => sum + p.amount);

  double get gcashPaid => payments
      .where((p) => p.method == PaymentMethod.gcash)
      .fold<double>(0, (sum, p) => sum + p.amount);

  /// Primary payment method (the initial payment recorded on the order).
  PaymentMethod get paymentMethod =>
      payments.isNotEmpty ? payments.first.method : PaymentMethod.cash;

  /// First non-empty GCash reference recorded on the order, if any.
  String? get gcashReference {
    for (final payment in payments) {
      if (payment.method == PaymentMethod.gcash &&
          (payment.gcashReference?.isNotEmpty ?? false)) {
        return payment.gcashReference;
      }
    }
    return null;
  }

  /// Unique payment methods used across this order's payments (positive amounts first).
  Set<PaymentMethod> get paymentMethodsUsed {
    final active = payments.where((p) => p.amount != 0).map((p) => p.method).toSet();
    return active.isEmpty ? {paymentMethod} : active;
  }

  bool get isEdited => editLog.isNotEmpty;

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get profit => totalAmount - totalCost;

  CompletedOrder copyWith({
    String? id,
    int? orderNumber,
    DateTime? createdAt,
    List<OrderLineItem>? items,
    List<OrderPayment>? payments,
    List<OrderEditEntry>? editLog,
    double? amountReceived,
    double? changeGiven,
  }) {
    return CompletedOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      payments: payments ?? this.payments,
      editLog: editLog ?? this.editLog,
      amountReceived: amountReceived ?? this.amountReceived,
      changeGiven: changeGiven ?? this.changeGiven,
    );
  }
}
