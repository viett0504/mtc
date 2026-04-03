import 'package:json_annotation/json_annotation.dart';

part 'list_assets_model.g.dart';

@JsonSerializable(createToJson: false)
class ListAssetsModel {
  ListAssetsModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final Result? result;

  factory ListAssetsModel.fromJson(Map<String, dynamic> json) => _$ListAssetsModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class Result {
  Result({
    required this.status,
    required this.userIs,
    required this.data,
    required this.count,
    required this.pagination,
  });

  final String? status;

  @JsonKey(name: 'user_is')
  final String? userIs;
  final List<Datum>? data;
  final int? count;
  final Pagination? pagination;

  factory Result.fromJson(Map<String, dynamic> json) => _$ResultFromJson(json);
}

@JsonSerializable(createToJson: false)
class Datum {
  Datum({
    required this.id,
    this.assetCode,
    this.name,
    this.categoryId,
    this.donViSoHuuId,
    this.donViSoHuuName,
    this.categoryName,
    this.status,
    this.qrCode,
    this.locationId,
    this.locationName,
    this.avatar,
  });

  final int? id;

  @JsonKey(name: 'asset_code')
  final String? assetCode;
  final String? name;

  @JsonKey(name: 'category_id')
  final String? categoryId;

  @JsonKey(name: 'don_vi_so_huu_id')
  final String? donViSoHuuId;

  @JsonKey(name: 'don_vi_so_huu_name')
  final String? donViSoHuuName;

  @JsonKey(name: 'category_name')
  final String? categoryName;
  final dynamic status;

  @JsonKey(name: 'qr_code')
  final dynamic qrCode;

  @JsonKey(name: 'location_id')
  final int? locationId;

  @JsonKey(name: 'location_name')
  final String? locationName;

  @JsonKey(name: 'avatar')
  final String? avatar;

  factory Datum.fromJson(Map<String, dynamic> json) => _$DatumFromJson(json);
}

@JsonSerializable(createToJson: false)
class Pagination {
  Pagination({
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
  });

  @JsonKey(name: 'total_records')
  final int? totalRecords;

  @JsonKey(name: 'total_pages')
  final int? totalPages;

  @JsonKey(name: 'current_page')
  final int? currentPage;

  @JsonKey(name: 'page_size')
  final int? pageSize;

  factory Pagination.fromJson(Map<String, dynamic> json) => _$PaginationFromJson(json);
}
