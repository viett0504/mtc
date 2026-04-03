import 'package:json_annotation/json_annotation.dart';

part 'regular_maintenance_model.g.dart';

@JsonSerializable(createToJson: false)
class RegularMaintenanceModel {
  RegularMaintenanceModel({
    required this.regularMaintenance,
  });

  @JsonKey(name: 'regular_maintenance')
  final List<RegularMaintenance>? regularMaintenance;

  factory RegularMaintenanceModel.fromJson(Map<String, dynamic> json) => _$RegularMaintenanceModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class RegularMaintenance {
  RegularMaintenance({
    required this.total,
    required this.result,
    required this.byMaintenanceType,
    required this.organizingLocations,
    required this.systemRegistryId,
    required this.host,
  });

  final int? total;
  final List<Result>? result;

  @JsonKey(name: 'by_maintenance_type')
  final List<ByMaintenanceType>? byMaintenanceType;

  @JsonKey(name: 'organizing_locations')
  final List<OrganizingLocation>? organizingLocations;

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;
  final String? host;

  factory RegularMaintenance.fromJson(Map<String, dynamic> json) => _$RegularMaintenanceFromJson(json);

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
class OrganizingLocation {
  OrganizingLocation({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory OrganizingLocation.fromJson(Map<String, dynamic> json) => _$OrganizingLocationFromJson(json);

}

@JsonSerializable(createToJson: false)
class Result {
  Result({
    required this.id,
    required this.name,
    required this.amountTotal,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'amount_total')
  final int? amountTotal;

  factory Result.fromJson(Map<String, dynamic> json) => _$ResultFromJson(json);

}
