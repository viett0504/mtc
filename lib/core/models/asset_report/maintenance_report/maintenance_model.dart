import 'package:json_annotation/json_annotation.dart';

part 'maintenance_model.g.dart';

@JsonSerializable(createToJson: false)
class MaintenanceModel {
  MaintenanceModel({
    required this.allRequests,
  });

  @JsonKey(name: 'all_requests')
  final List<MaintenanceRequest>? allRequests;

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) => _$MaintenanceModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class MaintenanceRequest {
  MaintenanceRequest({
    required this.requestsAll,
    required this.requestsAllSchedule,
    required this.requestsSchedule,
    required this.requestsNoSchedule,
    required this.organizingUnits,
    required this.systemRegistryId,
    required this.host,
  });

  @JsonKey(name: 'requests_all')
  final int? requestsAll;

  @JsonKey(name: 'requests_all_schedule')
  final int? requestsAllSchedule;

  @JsonKey(name: 'requests_schedule')
  final int? requestsSchedule;

  @JsonKey(name: 'requests_no_schedule')
  final int? requestsNoSchedule;

  @JsonKey(name: 'organizing_units')
  final List<OrganizingUnitMaintenance>? organizingUnits;

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;
  final String? host;

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) => _$MaintenanceRequestFromJson(json);

}

@JsonSerializable(createToJson: false)
class OrganizingUnitMaintenance {
  OrganizingUnitMaintenance({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory OrganizingUnitMaintenance.fromJson(Map<String, dynamic> json) => _$OrganizingUnitMaintenanceFromJson(json);

}
