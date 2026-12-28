class DispatchHistoryItem {
  final int uniqueId;
  final int subCategoriesId;
  final String subCategoryName;
  final String productName;
  final double oldNos;
  final double nos;
  final double newNos;
  final String dispatchTo;
  final String siteName;
  final String remark;
  final String date;
  final String doi;

  DispatchHistoryItem({
    required this.uniqueId,
    required this.subCategoriesId,
    required this.subCategoryName,
    required this.productName,
    required this.oldNos,
    required this.nos,
    required this.newNos,
    required this.dispatchTo,
    required this.siteName,
    required this.remark,
    required this.date,
    required this.doi,
  });

  bool get isAddOperation => newNos > oldNos || siteName.toLowerCase().contains('add') || remark.toLowerCase().contains('add');
}
