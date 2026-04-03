import 'package:json_annotation/json_annotation.dart';

part 'maintenance_request_model.g.dart';


String? stringOrBoolFalseToNullableString(dynamic v) {
  if (v == null) return null;
  if (v is bool) return v == false ? null : v.toString(); // thường chỉ gặp false
  if (v is String) {
    final s = v.trim();
    if (s.isEmpty) return "--";
    if (s.toLowerCase() == 'false') return null;
    return s;
  }
  return v.toString();
}

int? fromJson(dynamic json) {
  if (json == null) return null;
  if (json is int) return json;
  if (json is num) return json.toInt();
  if (json is String) return int.tryParse(json);
  if (json is bool) return json ? 1 : 0;
  return null;
}

@JsonSerializable(createToJson: false)
class MaintenanceRequestModel {
  MaintenanceRequestModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final MaintenanceRequestResult? result;

  factory MaintenanceRequestModel.fromJson(Map<String, dynamic> json) => _$MaintenanceRequestModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class MaintenanceRequestResult {
  MaintenanceRequestResult({
    required this.status,
    required this.data,
    required this.count,
    required this.pagination,
  });

  final String? status;
  final List<MaintenanceRequestDatum>? data;
  final int? count;
  final Pagination? pagination;

  factory MaintenanceRequestResult.fromJson(Map<String, dynamic> json) => _$MaintenanceRequestResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class MaintenanceRequestDatum {
  MaintenanceRequestDatum({
    required this.id,
    required this.name,
    required this.maintenanceType,
    required this.equipmentId,
    required this.requestDate,
    required this.requestDateEnd,
    required this.isManager,
    required this.isWorker,
    required this.state,
  });
  final int? id;
  final String? name;

  @JsonKey(name: 'maintenance_type')
  final String? maintenanceType;

  @JsonKey(name: 'equipment_id')
  final EquipmentId? equipmentId;

  @JsonKey(name: 'request_date', fromJson: stringOrBoolFalseToNullableString)
  final String? requestDate;

  @JsonKey(name: 'request_date_end', fromJson: stringOrBoolFalseToNullableString)
  final String? requestDateEnd;

  @JsonKey(name: 'is_manager')
  final bool? isManager;

  @JsonKey(name: 'is_worker')
  final bool? isWorker;

  final String? state;

  factory MaintenanceRequestDatum.fromJson(Map<String, dynamic> json) => _$MaintenanceRequestDatumFromJson(json);

}

@JsonSerializable(createToJson: false)
class EquipmentId {
  EquipmentId({
    required this.id,
    required this.name,
  });

  @JsonKey(name: 'id', fromJson: fromJson)
  final int? id;
  @JsonKey(name: 'name', fromJson: stringOrBoolFalseToNullableString)
  final String? name;

  factory EquipmentId.fromJson(Map<String, dynamic> json) => _$EquipmentIdFromJson(json);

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
