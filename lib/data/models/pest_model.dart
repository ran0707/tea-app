class Pest {
  final String id; // Change this from int to String
  final String name;
  final String description;
  final String imageUrl;
  final String period;
  final String? symptoms;

  Pest({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.period,
    required this.symptoms,
  });

  factory Pest.fromJson(Map<String, dynamic> json) {
    return Pest(
      id: json['id'] as String, // Cast this as a String
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      period: json['period'] ?? '',
      symptoms: json['symptoms'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'period': period,
      'symptoms': symptoms,
    };
  }
}
