class ProductDepartmentListResponse {
  final int count;
  final int? prev;
  final int current;
  final int? next;
  final int totalPages;
  final List<Department> result;

  ProductDepartmentListResponse({
    required this.count,
    required this.prev,
    required this.current,
    required this.next,
    required this.totalPages,
    required this.result,
  });

  factory ProductDepartmentListResponse.fromJson(Map<String, dynamic> json) {
    return ProductDepartmentListResponse(
      count: json['count'] ?? 0,
      prev: json['prev'],
      current: json['current'] ?? 1,
      next: json['next'],
      totalPages: json['total_pages'] ?? 1,
      result: (json['result'] as List<dynamic>?)
          ?.map((e) => Department.fromJson(e))
          .toList() ??
          [],
    );
  }
}

class Department {
  final int id;
  final String name;

  Department({
    required this.id,
    required this.name,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}
