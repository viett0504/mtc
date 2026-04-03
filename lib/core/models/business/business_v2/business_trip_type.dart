class BusinessTripType {
  final int id;
  final String name;

  BusinessTripType({
    required this.id,
    required this.name,
  });

  factory BusinessTripType.fromJson(Map<String, dynamic> json) {
    return BusinessTripType(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}
