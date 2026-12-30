class AluReportItem {
  final int sectionId;
  final String seriesName;
  final String sectionCode;
  final String sectionName;
  final double weight;
  final double totalPerimeter;
  final double coatedPerimeter;
  final String doi;
  final int sizeId;
  final double sizeValue;
  final int qty;

  AluReportItem({
    required this.sectionId,
    required this.seriesName,
    required this.sectionCode,
    required this.sectionName,
    required this.weight,
    required this.totalPerimeter,
    required this.coatedPerimeter,
    required this.doi,
    required this.sizeId,
    required this.sizeValue,
    required this.qty,
  });

  double get totalQtyInKgs {
    if (sizeValue <= 0 || weight <= 0 || qty <= 0) return 0.0;
    return (sizeValue / 1000.0) * weight * qty;
  }
}
