class Employee {
  final int? id;
  final String? name;
  final String? code;
  Employee({this.id, this.name, this.code});
  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
    id: json['id'] is int ? json['id'] : (json['id'] == false ? null : int.tryParse(json['id']?.toString() ?? '')),
    name: json['name']?.toString(),
    code: json['code']?.toString(),
  );
}