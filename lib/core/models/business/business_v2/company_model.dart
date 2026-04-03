class Company {
  final int? id;
  final String? name;
  Company({this.id, this.name});
  factory Company.fromJson(Map<String, dynamic> json) => Company(
    id: json['id'] is int ? json['id'] : (json['id'] == false ? null : int.tryParse(json['id']?.toString() ?? '')),
    name: json['name']?.toString(),
  );
}