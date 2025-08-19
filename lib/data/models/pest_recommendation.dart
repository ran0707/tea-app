class PestRecommendation {
  final int id;
  final String pestName;
  final String? description;
  final String? symptoms;
  final String? period;
  final String? management;

  PestRecommendation({
    required this.id,
    required this.pestName,
    this.description,
    this.symptoms,
    this.period,
    this.management,
  });

  factory PestRecommendation.fromJson(Map<String, dynamic> json) {
    return PestRecommendation(
      id: (json['id'] as num).toInt(),
      pestName: (json['pest_name'] ?? '') as String,
      description: json['description'] as String?,
      symptoms: json['symptoms'] as String?,
      period: json['period'] as String?,
      management: json['management'] as String?,
    );
  }
}
