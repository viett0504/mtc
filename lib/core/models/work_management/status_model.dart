class StatusModel {
  final int id;
  final String? name;

  StatusModel({
    required this.id,
    this.name,
  });

  factory StatusModel.fromJson(Map<String, dynamic> json) {
    return StatusModel(
      id: json['id'],
      name: json['name'], // sẽ là null nếu json['name'] là null
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };
}
