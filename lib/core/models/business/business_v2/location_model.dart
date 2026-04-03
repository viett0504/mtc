class LocationModel {
  final int id;
  final String name;
  final String loaiTinhCong;

  LocationModel({
    required this.id,
    required this.name,
    required this.loaiTinhCong,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      loaiTinhCong: json['loai_tinh_cong']?.toString() ?? '',
    );
  }
}
