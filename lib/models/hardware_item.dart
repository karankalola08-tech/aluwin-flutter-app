class HardwareItem {
  final int? id;
  final String category;
  final String subCategory;
  final String itemName;
  final String unit;
  final int quantity;
  final String date;

  HardwareItem({
    this.id,
    required this.category,
    required this.subCategory,
    required this.itemName,
    required this.unit,
    required this.quantity,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'sub_category': subCategory,
      'item_name': itemName,
      'unit': unit,
      'quantity': quantity,
      'date': date,
    };
  }

  factory HardwareItem.fromMap(Map<String, dynamic> map) {
    return HardwareItem(
      id: map['id'],
      category: map['category'] ?? '',
      subCategory: map['sub_category'] ?? '',
      itemName: map['item_name'] ?? '',
      unit: map['unit'] ?? '',
      quantity: map['quantity'] ?? 0,
      date: map['date'] ?? '',
    );
  }
}
