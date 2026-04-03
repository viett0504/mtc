import 'package:json_annotation/json_annotation.dart';

part 'dashboard_activity.g.dart';

/// ===============================
/// JSON RPC
/// ===============================
@JsonSerializable(genericArgumentFactories: true)
class JsonRpcResponse<T> {
  final String? jsonrpc;
  final dynamic id;
  final T? result;

  JsonRpcResponse({this.jsonrpc, this.id, this.result});

  factory JsonRpcResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$JsonRpcResponseFromJson(json, fromJsonT);
}

/// ===============================
/// Dashboard Hoạt động tài sản
/// ===============================
@JsonSerializable()
class AssetActivityDashboardResult {
  final String status;

  @JsonKey(name: 'data')
  final List<AssetActivityGroup> groups;

  AssetActivityDashboardResult({
    required this.status,
    required this.groups,
  });

  factory AssetActivityDashboardResult.fromJson(Map<String, dynamic> json) =>
      _$AssetActivityDashboardResultFromJson(json);
}

@JsonSerializable()
class AssetActivityGroup {
  final int id;
  final String name;

  @JsonKey(name: 'total_request')
  final int totalRequests;

  @JsonKey(name: 'items')
  final List<AssetActivityUnit> units;

  AssetActivityGroup({
    required this.id,
    required this.name,
    required this.totalRequests,
    required this.units,
  });

  factory AssetActivityGroup.fromJson(Map<String, dynamic> json) => _$AssetActivityGroupFromJson(json);
}

@JsonSerializable()
class AssetActivityUnit {
  final int id;
  final String name;

  @JsonKey(name: 'allocation_count')
  final int allocationCount;

  @JsonKey(name: 'transfer_count')
  final int transferCount;

  @JsonKey(name: 'equipment_count')
  final int equipmentCount;

  @JsonKey(name: 'present_allocation')
  final double allocationPercent;

  @JsonKey(name: 'present_transfer')
  final double transferPercent;

  @JsonKey(name: 'present_equipment')
  final double equipmentPercent;

  @JsonKey(name: 'total_request')
  final int totalRequests;

  AssetActivityUnit({
    required this.id,
    required this.name,
    required this.allocationCount,
    required this.transferCount,
    required this.equipmentCount,
    required this.allocationPercent,
    required this.transferPercent,
    required this.equipmentPercent,
    required this.totalRequests,
  });

  factory AssetActivityUnit.fromJson(Map<String, dynamic> json) => _$AssetActivityUnitFromJson(json);
}
