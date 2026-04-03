import 'package:json_annotation/json_annotation.dart';

part 'maintenance_request_detail_model.g.dart';

String? stringOrBoolFalseToNullableString(dynamic v) {
  if (v == null || v == false) return "--";
  if (v is String) {
    final s = v.trim();
    if (s.isEmpty || s.toLowerCase() == 'false') return "--";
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

// Xử lý trường hợp Id có thể là false
Id? idFromJson(dynamic json) {
  if (json == null || json == false) return null;
  if (json is Map<String, dynamic>) {
    return Id.fromJson(json);
  }
  return null;
}

@JsonSerializable(createToJson: false)
class MaintenanceRequestDetailModel {
  MaintenanceRequestDetailModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final MaintenanceRequestDetailResult? result;

  factory MaintenanceRequestDetailModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceRequestDetailModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class MaintenanceRequestDetailResult {
  MaintenanceRequestDetailResult({
    required this.status,
    required this.data,
  });

  final String? status;
  final MaintenanceRequestDetailData? data;

  factory MaintenanceRequestDetailResult.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceRequestDetailResultFromJson(json);
}

@JsonSerializable(createToJson: false)
class MaintenanceRequestDetailData {
  MaintenanceRequestDetailData({
    required this.name,
    required this.equipmentId,
    required this.scheduleId,
    required this.requestDate,
    required this.requestDateEnd,
    required this.maintenanceType,
    required this.maintenanceTeamId,
    required this.userId,
    required this.scheduleDate,
    required this.duration,
    required this.priority,
    required this.companyId,
    required this.description,
    required this.workIds,
    this.categoryId,
  });

  final String? name;

  @JsonKey(name: 'equipment_id', fromJson: idFromJson)
  final Id? equipmentId;

  @JsonKey(name: 'schedule_id', fromJson: idFromJson)
  final Id? scheduleId;

  @JsonKey(name: 'category_id', fromJson: idFromJson)
  final Id? categoryId;

  @JsonKey(name: 'request_date', fromJson: stringOrBoolFalseToNullableString)
  final String? requestDate;

  @JsonKey(
      name: 'request_date_end', fromJson: stringOrBoolFalseToNullableString)
  final String? requestDateEnd;

  @JsonKey(name: 'maintenance_type')
  final String? maintenanceType;

  @JsonKey(name: 'maintenance_team_id', fromJson: idFromJson)
  final Id? maintenanceTeamId;

  @JsonKey(name: 'user_id', fromJson: idFromJson)
  final Id? userId;

  @JsonKey(name: 'schedule_date', fromJson: stringOrBoolFalseToNullableString)
  final String? scheduleDate;
  @JsonKey(name: 'duration', fromJson: fromJson)
  final int? duration;
  @JsonKey(name: 'priority', fromJson: fromJson)
  final int? priority;

  @JsonKey(name: 'company_id', fromJson: idFromJson)
  final Id? companyId;

  @JsonKey(name: 'description', fromJson: stringOrBoolFalseToNullableString)
  final String? description;

  @JsonKey(name: 'work_ids')
  final List<WorkId>? workIds;

  factory MaintenanceRequestDetailData.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceRequestDetailDataFromJson(json);
}

@JsonSerializable(createToJson: false)
class Id {
  Id({
    required this.id,
    required this.name,
  });

  @JsonKey(name: 'id', fromJson: fromJson)
  final int? id;
  @JsonKey(name: 'name', fromJson: stringOrBoolFalseToNullableString)
  final String? name;

  factory Id.fromJson(Map<String, dynamic> json) => _$IdFromJson(json);
}

@JsonSerializable(createToJson: false)
class WorkId {
  WorkId({
    this.id,
    required this.name,
    required this.userId,
    required this.state,
    required this.description,
    required this.problem,
    required this.cause,
    required this.solution,
    required this.conclusion,
    required this.notes,
    required this.imageBeforeMaintenance,
    required this.imageAfterMaintenance,
  });

  @JsonKey(name: 'id', fromJson: fromJson)
  final int? id;
  final String? name;

  @JsonKey(name: 'user_id', fromJson: idFromJson)
  final Id? userId;
  final String? state;

  @JsonKey(name: 'description', fromJson: stringOrBoolFalseToNullableString)
  final String? description;
  @JsonKey(name: 'problem', fromJson: stringOrBoolFalseToNullableString)
  final String? problem;
  @JsonKey(name: 'cause', fromJson: stringOrBoolFalseToNullableString)
  final String? cause;
  @JsonKey(name: 'solution', fromJson: stringOrBoolFalseToNullableString)
  final String? solution;
  @JsonKey(name: 'conclusion', fromJson: stringOrBoolFalseToNullableString)
  final String? conclusion;
  @JsonKey(name: 'notes', fromJson: stringOrBoolFalseToNullableString)
  final String? notes;

  @JsonKey(name: 'image_before_maintenance')
  final dynamic imageBeforeMaintenance;

  @JsonKey(name: 'image_after_maintenance')
  final dynamic imageAfterMaintenance;

  factory WorkId.fromJson(Map<String, dynamic> json) => _$WorkIdFromJson(json);
}
