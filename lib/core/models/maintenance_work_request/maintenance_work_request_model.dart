import 'package:json_annotation/json_annotation.dart';

part 'maintenance_work_request_model.g.dart';

@JsonSerializable(createToJson: true)
class MaintenanceWorkRequest {
  MaintenanceWorkRequest({
    required this.systemRegistryId,
    required this.maintenanceWorkRequestId,
    required this.name,
    required this.state,
    required this.problem,
    required this.cause,
    required this.solution,
    required this.conclusion,
    required this.notes,
    required this.imageBeforeMaintenance,
    required this.imageAfterMaintenance,
  });

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;

  @JsonKey(name: 'maintenance_work_request_id')
  final int? maintenanceWorkRequestId;

  final String name;
  final String state;
  final String problem;
  final String cause;
  final String solution;
  final String conclusion;
  final String notes;

  @JsonKey(name: 'image_before_maintenance')
  final String? imageBeforeMaintenance;

  @JsonKey(name: 'image_after_maintenance')
  final String? imageAfterMaintenance;

  factory MaintenanceWorkRequest.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceWorkRequestFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceWorkRequestToJson(this);
}
