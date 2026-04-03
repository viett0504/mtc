class HolidayStatus {
  final int id;
  final String name;

  HolidayStatus({required this.id, required this.name});

  factory HolidayStatus.fromJson(Map<String, dynamic> json) {
    return HolidayStatus(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
    );
  }

  factory HolidayStatus.empty() => HolidayStatus(id: 0, name: '');

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };
}