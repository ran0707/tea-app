class AdvisoryCenter {
  final int id;
  final String regionName;
  final String centerName;
  final String? scientistName;
  final String? phone;
  final String? email;
  final String? address;

  AdvisoryCenter({
    required this.id,
    required this.regionName,
    required this.centerName,
    this.scientistName,
    this.phone,
    this.email,
    this.address,
  });

  factory AdvisoryCenter.fromJson(Map<String, dynamic> json) {
    return AdvisoryCenter(
      id: json['id'] as int,
      regionName: (json['region_name'] ?? '') as String,
      centerName: (json['center_name'] ?? '') as String,
      scientistName: json['scientist_name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
    );
  }
}
