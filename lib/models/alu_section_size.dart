class AluSectionSize {
  final int id;
  final int sectionId;
  final double sizeValue;
  int qty;
  final String createdAt;

  AluSectionSize({
    required this.id,
    required this.sectionId,
    required this.sizeValue,
    required this.qty,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'section_id': sectionId,
      'size_value': sizeValue,
      'qty': qty,
      'created_at': createdAt,
    };
  }

  factory AluSectionSize.fromMap(Map<String, dynamic> map) {
    return AluSectionSize(
      id: map['id'] ?? 0,
      sectionId: map['section_id'] ?? 0,
      sizeValue: (map['size_value'] ?? 0.0).toDouble(),
      qty: map['qty'] ?? 0,
      createdAt: map['created_at'] ?? '',
    );
  }
}
