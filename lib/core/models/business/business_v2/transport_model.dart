class TransportModel {
  final String tag;
  final String name;

  TransportModel({required this.tag, required this.name});

  factory TransportModel.fromJson(Map<String, dynamic> json) {
    return TransportModel(
      tag: json['tag']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}
