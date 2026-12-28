class HardwareItem {
  final int id;
  final String productName;
  final String categories;
  final String subCategories;
  final String unit;
  int qty;
  final int isActive;
  final String code;
  final int minQty;
  final double rate;
  final int hsn;
  final double gmPerMtr;
  final String dateOfUpdate;

  HardwareItem({
    required this.id,
    required this.productName,
    required this.categories,
    required this.subCategories,
    required this.unit,
    required this.qty,
    required this.isActive,
    required this.code,
    required this.minQty,
    required this.rate,
    required this.hsn,
    required this.gmPerMtr,
    required this.dateOfUpdate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_name': productName,
      'categories': categories,
      'sub_categories': subCategories,
      'unit': unit,
      'qty': qty,
      'is_active': isActive,
      'code': code,
      'min_qty': minQty,
      'rate': rate,
      'hsn': hsn,
      'gm_per_mtr': gmPerMtr,
      'date_of_update': dateOfUpdate,
    };
  }

  factory HardwareItem.fromMap(Map<String, dynamic> map) {
    return HardwareItem(
      id: map['id'] ?? 0,
      productName: map['product_name'] ?? 'Hardware',
      categories: map['categories'] ?? 'General',
      subCategories: map['sub_categories'] ?? '',
      unit: map['unit'] ?? 'pcs',
      qty: map['qty'] ?? 0,
      isActive: map['is_active'] ?? 1,
      code: map['code'] ?? '',
      minQty: map['min_qty'] ?? 10,
      rate: (map['rate'] ?? 0.0).toDouble(),
      hsn: map['hsn'] ?? 0,
      gmPerMtr: (map['gm_per_mtr'] ?? 0.0).toDouble(),
      dateOfUpdate: map['date_of_update'] ?? '',
    );
  }
}
