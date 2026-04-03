import 'package:json_annotation/json_annotation.dart';

part 'asset_report_items_model.g.dart';

@JsonSerializable(createToJson: false)
class AssetReport {
  AssetReport({
    required this.allRequests,
  });

  @JsonKey(name: 'all_requests')
  final List<AllRequest>? allRequests;

  factory AssetReport.fromJson(Map<String, dynamic> json) => _$AssetReportFromJson(json);

}

@JsonSerializable(createToJson: false)
class AllRequest {
  AllRequest({
    required this.totalAssets,
    required this.assets,
    required this.assetsType,
    required this.systemRegistryId,
    required this.host,
  });

  @JsonKey(name: 'total_assets')
  final int? totalAssets;

  @JsonKey(name: 'assets')
  final List<AssetReportItems>? assets;

  @JsonKey(name: 'assets_type')
  final List<AssetsType>? assetsType;

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;
  final String? host;

  factory AllRequest.fromJson(Map<String, dynamic> json) => _$AllRequestFromJson(json);

}

@JsonSerializable(createToJson: false)
class AssetReportItems {
  AssetReportItems({
    required this.maintenanceEquipmentCategory,
    required this.maintenanceEquipmentState,

  });

  @JsonKey(name: 'maintenance_equipment_category')
  final MaintenanceEquipmentCategory? maintenanceEquipmentCategory;

  @JsonKey(name: 'maintenance_equipment_state')
  final MaintenanceEquipmentState? maintenanceEquipmentState;

  factory AssetReportItems.fromJson(Map<String, dynamic> json) => _$AssetReportItemsFromJson(json);

}

@JsonSerializable(createToJson: false)
class MaintenanceEquipmentCategory {
  MaintenanceEquipmentCategory({
    required this.id,
    required this.name,
    required this.number,
  });

  final int? id;
  final String? name;
  final int? number;

  factory MaintenanceEquipmentCategory.fromJson(Map<String, dynamic> json) => _$MaintenanceEquipmentCategoryFromJson(json);

}

@JsonSerializable(createToJson: false)
class MaintenanceEquipmentState {
  MaintenanceEquipmentState({
    required this.id,
    required this.label,
    required this.number,
  });

  final int? id;
  final String? label;
  final int? number;

  factory MaintenanceEquipmentState.fromJson(Map<String, dynamic> json) => _$MaintenanceEquipmentStateFromJson(json);

}

@JsonSerializable(createToJson: false)
class AssetsType {
  AssetsType({
    required this.id,
    required this.key,
    required this.value,
  });

  final int? id;
  final String? key;
  final String? value;

  factory AssetsType.fromJson(Map<String, dynamic> json) => _$AssetsTypeFromJson(json);

}
