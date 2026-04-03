import 'package:json_annotation/json_annotation.dart';

part 'asset_time_model.g.dart';

@JsonSerializable(createToJson: false)
class AssetTimeDetail {
  AssetTimeDetail({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final Result? result;

  factory AssetTimeDetail.fromJson(Map<String, dynamic> json) =>
      _$AssetTimeDetailFromJson(json);
}

@JsonSerializable(createToJson: false)
class Result {
  Result({
    required this.status,
    required this.data,
  });

  final String? status;
  final List<Datum>? data;

  factory Result.fromJson(Map<String, dynamic> json) => _$ResultFromJson(json);
}

@JsonSerializable(createToJson: false)
class Datum {
  Datum({
    this.id,
    this.assetCode,
    this.name,
    this.categoryId,
    this.categoryName,
    this.donViSoHuuId,
    this.donViSoHuuName,
    this.status,
    this.qrCode,
    this.locationId,
    this.locationName,
    this.lastMaintenance,
    this.lastOperatingUpdate,
    this.totalOperatingHours,
    this.operatingHistory,
    this.operatingIndex,
    this.operatingUpdate,
  });

  final int? id;

  @JsonKey(name: 'asset_code')
  final String? assetCode;
  final String? name;

  @JsonKey(name: 'category_id')
  final int? categoryId;

  @JsonKey(name: 'category_name')
  final String? categoryName;

  @JsonKey(name: 'don_vi_so_huu_id')
  final int? donViSoHuuId;

  @JsonKey(name: 'don_vi_so_huu_name')
  final String? donViSoHuuName;
  final String? status;

  @JsonKey(name: 'qr_code')
  final String? qrCode;

  @JsonKey(name: 'location_id')
  final int? locationId;

  @JsonKey(name: 'location_name')
  final String? locationName;

  @JsonKey(name: 'last_maintenance')
  final String? lastMaintenance;

  @JsonKey(name: 'last_operating_update')
  final String? lastOperatingUpdate;

  @JsonKey(name: 'total_operating_hours')
  final int? totalOperatingHours;

  @JsonKey(name: 'operating_history')
  final List<OperatingHistory>? operatingHistory;

  @JsonKey(name: 'operating_index')
  final OperatingIndex? operatingIndex;

  @JsonKey(name: 'operating_update')
  final OperatingUpdate? operatingUpdate;

  factory Datum.fromJson(Map<String, dynamic> json) => _$DatumFromJson(json);
}

@JsonSerializable(createToJson: false)
class OperatingIndex {
  OperatingIndex({
    required this.id,
    required this.name,
    required this.uomUnit,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'uom_unit')
  final String? uomUnit;

  factory OperatingIndex.fromJson(Map<String, dynamic> json) =>
      _$OperatingIndexFromJson(json);
}

@JsonSerializable(createToJson: false)
class OperatingHistory {
  OperatingHistory({
    required this.date,
    required this.hours,
    required this.user,
    required this.purpose,
    required this.note,
    required this.headValue,
    required this.accumulatedValue,
    required this.lastValue,
  });

  final String? date;
  final int? hours;
  final String? user;
  final dynamic purpose;
  final dynamic note;

  @JsonKey(name: 'last_value')
  final int? lastValue;

  @JsonKey(name: 'head_value')
  final int? headValue;

  @JsonKey(name: 'accumulated_value')
  final int? accumulatedValue;

  factory OperatingHistory.fromJson(Map<String, dynamic> json) =>
      _$OperatingHistoryFromJson(json);
}

@JsonSerializable(createToJson: false)
class OperatingUpdate {
  OperatingUpdate({
    required this.operatingDate,
    required this.headValue,
    required this.operatingHours,
    required this.hours,
    required this.accumulatedValue,
  });

  @JsonKey(name: 'operating_date')
  final String? operatingDate;

  @JsonKey(name: 'head_value')
  final int? headValue;

  @JsonKey(name: 'operating_hours')
  final int? operatingHours;

  final int? hours;

  @JsonKey(name: 'accumulated_value')
  final int? accumulatedValue;

  factory OperatingUpdate.fromJson(Map<String, dynamic> json) =>
      _$OperatingUpdateFromJson(json);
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

  factory Pagination.fromJson(Map<String, dynamic> json) =>
      _$PaginationFromJson(json);
}
