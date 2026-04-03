class ListDataCommon<T> {
  final List<T> results;
  final Pagination? pagination;

  ListDataCommon({
    required this.results,
    this.pagination,
  });

  factory ListDataCommon.fromJson(
      Map<String, dynamic> json,
      T Function(Map<String, dynamic>) fromJsonT,
      ) {
    final data = json['data'];
    return ListDataCommon(
      results: (data['results'] as List<dynamic>?)
          ?.map((e) => fromJsonT(e as Map<String, dynamic>))
          .toList() ??
          [],
      pagination: data['pagination'] != null
          ? Pagination.fromJson(data['pagination'])
          : null,
    );
  }
}

class Pagination {
  final int page;
  final int pageSize;
  final int totalRecords;
  final int totalPages;

  Pagination({
    required this.page,
    required this.pageSize,
    required this.totalRecords,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'] ?? 1,
      pageSize: json['page_size'] ?? 10,
      totalRecords: json['total_records'] ?? 0,
      totalPages: json['total_pages'] ?? 1,
    );
  }
}
