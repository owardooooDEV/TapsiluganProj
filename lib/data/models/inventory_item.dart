enum StockUnit {
  pcs('pcs'),
  kg('kg'),
  servings('servings');

  final String label;
  const StockUnit(this.label);
}

class InventoryItem {
  final String id;
  final String name;
  final double quantity;
  final StockUnit unit;
  final double lowStockThreshold;
  final double? costPerUnit;

  const InventoryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.lowStockThreshold,
    this.costPerUnit,
  });

  bool get isOutOfStock => quantity <= 0;
  bool get isLowStock => quantity > 0 && quantity <= lowStockThreshold;

  String get formattedQuantity {
    final rounded = quantity.roundToDouble();
    final qtyStr = (quantity - rounded).abs() < 0.01
        ? rounded.toInt().toString()
        : quantity.toStringAsFixed(1);
    return '$qtyStr ${unit.label}';
  }

  InventoryItem copyWith({
    String? id,
    String? name,
    double? quantity,
    StockUnit? unit,
    double? lowStockThreshold,
    double? costPerUnit,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      costPerUnit: costPerUnit ?? this.costPerUnit,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'unit': unit.name,
        'lowStockThreshold': lowStockThreshold,
        'costPerUnit': costPerUnit,
      };

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    final unitName = json['unit'] as String;
    final unit = StockUnit.values.firstWhere(
      (u) => u.name == unitName,
      orElse: () => StockUnit.pcs,
    );
    return InventoryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: unit,
      lowStockThreshold: (json['lowStockThreshold'] as num).toDouble(),
      costPerUnit: (json['costPerUnit'] as num?)?.toDouble(),
    );
  }
}
