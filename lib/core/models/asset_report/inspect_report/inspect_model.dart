import 'package:json_annotation/json_annotation.dart';

part 'inspect_model.g.dart';

@JsonSerializable(createToJson: false)
class InspectModel {
  InspectModel({
    required this.maintenanceCheck,
  });

  @JsonKey(name: 'maintenance_check')
  final List<MaintenanceCheck>? maintenanceCheck;

  factory InspectModel.fromJson(Map<String, dynamic> json) => _$InspectModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class MaintenanceCheck {
  MaintenanceCheck({
    required this.total,
    required this.result,
    required this.byMaintenanceType,
    required this.organizingUnits,
    required this.systemRegistryId,
    required this.host,
  });

  final int? total;
  final List<InspectResult>? result;

  @JsonKey(name: 'by_maintenance_type')
  final List<ByMaintenanceType>? byMaintenanceType;

  @JsonKey(name: 'organizing_units')
  final List<OrganizingUnit>? organizingUnits;

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;
  final String? host;

  factory MaintenanceCheck.fromJson(Map<String, dynamic> json) => _$MaintenanceCheckFromJson(json);

}

@JsonSerializable(createToJson: false)
class ByMaintenanceType {
  ByMaintenanceType({
    required this.key,
    required this.name,
    required this.count,
  });

  final String? key;
  final String? name;
  final int? count;

  factory ByMaintenanceType.fromJson(Map<String, dynamic> json) => _$ByMaintenanceTypeFromJson(json);

}

@JsonSerializable(createToJson: false)
class OrganizingUnit {
  OrganizingUnit({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory OrganizingUnit.fromJson(Map<String, dynamic> json) => _$OrganizingUnitFromJson(json);

}

@JsonSerializable(createToJson: false)
class InspectResult {
  InspectResult({
    required this.id,
    required this.name,
    required this.amountTotal,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'amount_total')
  final int? amountTotal;

  factory InspectResult.fromJson(Map<String, dynamic> json) => _$InspectResultFromJson(json);

}
