class InventoryItem {
  final int? id;
  final String name;
  double quantity;
  final String unit;
  final String category; // planta, fertilizante, pesticida

  InventoryItem({
    this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'category': category,
    };
  }

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      category: map['category'] as String,
    );
  }
}