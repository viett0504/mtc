class Department {
  final int? id;
  final String? name;

  Department({this.id, this.name});

  factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json['id'] is int
            ? json['id']
            : (json['id'] == false
                ? null
                : int.tryParse(json['id']?.toString() ?? '')),
        name: json['name']?.toString(),
      );
}
