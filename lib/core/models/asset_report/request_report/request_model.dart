import 'package:json_annotation/json_annotation.dart';

part 'request_model.g.dart';

@JsonSerializable(createToJson: false)
class RequestModel {
  RequestModel({
    required this.reportRequest,
  });

  @JsonKey(name: 'report_request')
  final List<ReportRequest>? reportRequest;

  factory RequestModel.fromJson(Map<String, dynamic> json) => _$RequestModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class ReportRequest {
  ReportRequest({
    required this.total,
    required this.result,
    required this.byMaintenanceType,
    required this.organizingLocations,
    required this.organizingUnits,
    required this.systemRegistryId,
    required this.host,
  });

  final int? total;
  final List<ResultRequest>? result;

  @JsonKey(name: 'by_maintenance_type')
  final List<ByMaintenanceType>? byMaintenanceType;

  @JsonKey(name: 'organizing_locations')
  final List<Organizing>? organizingLocations;

  @JsonKey(name: 'organizing_units')
  final List<Organizing>? organizingUnits;

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;
  final String? host;

  factory ReportRequest.fromJson(Map<String, dynamic> json) => _$ReportRequestFromJson(json);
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
class Organizing {
  Organizing({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory Organizing.fromJson(Map<String, dynamic> json) => _$OrganizingFromJson(json);

}

@JsonSerializable(createToJson: false)
class ResultRequest {
  ResultRequest({
    required this.id,
    required this.name,
    required this.amountTotal,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'amount_total')
  final int? amountTotal;

  factory ResultRequest.fromJson(Map<String, dynamic> json) => _$ResultRequestFromJson(json);

}
