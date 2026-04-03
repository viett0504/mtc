import 'package:json_annotation/json_annotation.dart';

part 'asset_statistic_maintenance.g.dart';

@JsonSerializable()
class AssetStatisticMaintenanceResponse {
  final String? status;
  final AssetStatisticMaintenance? data;

  AssetStatisticMaintenanceResponse({
    this.status,
    this.data,
  });

  factory AssetStatisticMaintenanceResponse.fromJson(Map<String, dynamic> json) =>
      _$AssetStatisticMaintenanceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetStatisticMaintenanceResponseToJson(this);
}

@JsonSerializable()
class AssetStatisticMaintenance {
  @JsonKey(name: 'total_maintenance_request')
  final int? totalMaintenanceRequest;

  @JsonKey(name: 'total_maintenance_request_corrective')
  final int? totalMaintenanceRequestCorrective;

  @JsonKey(name: 'total_maintenance_request_preventive')
  final int? totalMaintenanceRequestPreventive;

  AssetStatisticMaintenance({
    this.totalMaintenanceRequest,
    this.totalMaintenanceRequestCorrective,
    this.totalMaintenanceRequestPreventive,
  });

  factory AssetStatisticMaintenance.fromJson(Map<String, dynamic> json) => _$AssetStatisticMaintenanceFromJson(json);

  Map<String, dynamic> toJson() => _$AssetStatisticMaintenanceToJson(this);
}
