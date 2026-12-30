class AluSection {
  final int id;
  final int seriesId;
  final String seriesName;
  final String code;
  final String name;
  final double weight;
  final double totalPerimeter;
  final double coatedPerimeter;
  final String doi;

  AluSection({
    required this.id,
    required this.seriesId,
    required this.seriesName,
    required this.code,
    required this.name,
    required this.weight,
    required this.totalPerimeter,
    required this.coatedPerimeter,
    required this.doi,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'series_id': seriesId,
      'series_name': seriesName,
      'code': code,
      'name': name,
      'weight': weight,
      'total_perimeter': totalPerimeter,
      'coated_perimeter': coatedPerimeter,
      'doi': doi,
    };
  }

  factory AluSection.fromMap(Map<String, dynamic> map) {
    return AluSection(
      id: map['id'] ?? 0,
      seriesId: map['series_id'] ?? 1,
      seriesName: map['series_name'] ?? 'General Series',
      code: map['code'] ?? '',
      name: map['name'] ?? '',
      weight: (map['weight'] ?? 0.0).toDouble(),
      totalPerimeter: (map['total_perimeter'] ?? 0.0).toDouble(),
      coatedPerimeter: (map['coated_perimeter'] ?? 0.0).toDouble(),
      doi: map['doi'] ?? '',
    );
  }
}
