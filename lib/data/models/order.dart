enum PaymentMethod {
  cash('Cash'),
  gcash('GCash');

  final String label;
  const PaymentMethod(this.label);
}

enum OrderType {
  dineIn('Dine-In'),
  takeOut('Take-Out');

  final String label;
  const OrderType(this.label);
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

  Map<String, dynamic> toJson() => {
        'method': method.name,
        'amount': amount,
        'gcashReference': gcashReference,
        'timestamp': timestamp.toIso8601String(),
      };

  factory OrderPayment.fromJson(Map<String, dynamic> json) {
    final methodName = json['method'] as String? ?? 'cash';
    final method = PaymentMethod.values.firstWhere(
      (m) => m.name == methodName,
      orElse: () => PaymentMethod.cash,
    );
    return OrderPayment(
      method: method,
      amount: (json['amount'] as num).toDouble(),
      gcashReference: json['gcashReference'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

/// Audit log entry recorded whenever a completed order is edited.
class OrderEditEntry {
  final DateTime timestamp;
  final String description;

  const OrderEditEntry({
    required this.timestamp,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'description': description,
      };

  factory OrderEditEntry.fromJson(Map<String, dynamic> json) {
    return OrderEditEntry(
      timestamp: DateTime.parse(json['timestamp'] as String),
      description: json['description'] as String,
    );
  }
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

  Map<String, dynamic> toJson() => {
        'mealId': mealId,
        'mealName': mealName,
        'unitPrice': unitPrice,
        'unitCost': unitCost,
        'quantity': quantity,
      };

  factory OrderLineItem.fromJson(Map<String, dynamic> json) {
    return OrderLineItem(
      mealId: json['mealId'] as String,
      mealName: json['mealName'] as String,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      unitCost: (json['unitCost'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}

class CompletedOrder {
  final String id;
  final int? orderNumber;
  final DateTime createdAt;
  final OrderType orderType;
  final List<OrderLineItem> items;
  final List<OrderPayment> payments;
  final List<OrderEditEntry> editLog;
  final double? amountReceived;
  final double? changeGiven;

  const CompletedOrder({
    required this.id,
    this.orderNumber,
    required this.createdAt,
    this.orderType = OrderType.dineIn,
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
    OrderType? orderType,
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
      orderType: orderType ?? this.orderType,
      items: items ?? this.items,
      payments: payments ?? this.payments,
      editLog: editLog ?? this.editLog,
      amountReceived: amountReceived ?? this.amountReceived,
      changeGiven: changeGiven ?? this.changeGiven,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderNumber': orderNumber,
        'createdAt': createdAt.toIso8601String(),
        'orderType': orderType.name,
        'items': items.map((e) => e.toJson()).toList(),
        'payments': payments.map((e) => e.toJson()).toList(),
        'editLog': editLog.map((e) => e.toJson()).toList(),
        'amountReceived': amountReceived,
        'changeGiven': changeGiven,
      };

  factory CompletedOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final rawPayments = json['payments'] as List<dynamic>?;
    final rawEditLog = json['editLog'] as List<dynamic>? ?? const [];
    final createdAt = DateTime.parse(json['createdAt'] as String);
    final rawOrderType = json['orderType'] as String?;
    final orderType = rawOrderType == 'takeOut' || rawOrderType == 'take_out'
        ? OrderType.takeOut
        : OrderType.dineIn;
    final items = rawItems
        .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
        .toList();
    final fallbackTotal =
        items.fold<double>(0, (sum, item) => sum + item.lineTotal);
    final payments = rawPayments != null
        ? rawPayments
            .map((e) => OrderPayment.fromJson(e as Map<String, dynamic>))
            .toList()
        : [
            OrderPayment(
              method: PaymentMethod.cash,
              amount: (json['totalAmount'] as num?)?.toDouble() ?? fallbackTotal,
              timestamp: createdAt,
            ),
          ];

    return CompletedOrder(
      id: json['id'] as String,
      orderNumber: (json['orderNumber'] as num?)?.toInt(),
      createdAt: createdAt,
      orderType: orderType,
      items: items,
      payments: payments,
      editLog: rawEditLog
          .map((e) => OrderEditEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      amountReceived: (json['amountReceived'] as num?)?.toDouble(),
      changeGiven: (json['changeGiven'] as num?)?.toDouble(),
    );
  }
}
