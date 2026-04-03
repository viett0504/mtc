import 'package:json_annotation/json_annotation.dart';

part 'maintenance_assets_model.g.dart';

@JsonSerializable(createToJson: false)
class MaintenanceModel {
  MaintenanceModel({
    required this.allMaintenances,
  });

  @JsonKey(name: 'all_maintenances')
  final List<AllMaintenance>? allMaintenances;

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class AllMaintenance {
  AllMaintenance({
    required this.userIs,
    required this.maintenanceRequest,
    required this.status,
    required this.childStatus,
    required this.listMaintenanceType,
    required this.systemRegistryId,
    required this.host,
  });

  @JsonKey(name: 'user_is')
  final String? userIs;

  @JsonKey(name: 'maintenance_request')
  final List<MaintenanceRequest>? maintenanceRequest;
  final List<Status>? status;

  @JsonKey(name: 'child_status')
  final List<ChildStatus>? childStatus;

  @JsonKey(name: 'list_maintenance_type')
  final List<ChildStatus>? listMaintenanceType;

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;
  final String? host;

  factory AllMaintenance.fromJson(Map<String, dynamic> json) =>
      _$AllMaintenanceFromJson(json);
}

@JsonSerializable(createToJson: false)
class ChildStatus {
  ChildStatus({
    required this.key,
    required this.value,
  });

  final String? key;
  final String? value;

  factory ChildStatus.fromJson(Map<String, dynamic> json) =>
      _$ChildStatusFromJson(json);
}

@JsonSerializable(createToJson: false)
class MaintenanceRequest {
  MaintenanceRequest({
    required this.id,
    required this.name,
    required this.maintenanceType,
    required this.stage,
    required this.state,
    required this.equipment,
    required this.maintenanceTeam,
    required this.scheduleDate,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'maintenance_type')
  final ChildStatus? maintenanceType;

  final Status? stage;

  @JsonKey(name: 'state')
  final ChildStatus? state;

  final Equipment? equipment;

  @JsonKey(name: 'maintenance_team')
  final Status? maintenanceTeam;

  @JsonKey(name: 'schedule_date')
  final DateTime? scheduleDate;

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceRequestFromJson(json);
}

@JsonSerializable(createToJson: false)
class Equipment {
  Equipment({
    required this.id,
    required this.name,
    required this.code,
  });

  final dynamic? id;
  final dynamic? name;
  final dynamic? code;

  factory Equipment.fromJson(Map<String, dynamic> json) =>
      _$EquipmentFromJson(json);
}

@JsonSerializable(createToJson: false)
class Status {
  Status({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory Status.fromJson(Map<String, dynamic> json) => _$StatusFromJson(json);
}
