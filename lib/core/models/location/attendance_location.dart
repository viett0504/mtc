class AttendanceLocation {
  final int id;
  final String name;
  final double lat;
  final double long;
  final double epsilon;

  AttendanceLocation({
    required this.id,
    required this.name,
    required this.lat,
    required this.long,
    required this.epsilon,
  });
  factory AttendanceLocation.fromJson(Map<String, dynamic> json) {
    double? toDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    return AttendanceLocation(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      lat: toDouble(json['lat']) ?? 0,
      long: toDouble(json['long']) ?? 0,
      epsilon: toDouble(json['epsilon']) ?? 0,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lat': lat,
      'long': long,
      'epsilon': epsilon,
    };
  }
}
