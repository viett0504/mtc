import 'package:json_annotation/json_annotation.dart';

part 'creat_maintenance_model.g.dart';

@JsonSerializable(createToJson: false)
class ListAssetDetail {
  ListAssetDetail({
    required this.name,
    required this.maintenanceType,
    required this.equipment,
    required this.scheduleDate,
    required this.systemRegistryId,
    required this.description,
    required this.works,
  });

  final String? name;

  @JsonKey(name: 'maintenance_type')
  final String? maintenanceType;
  final int? equipment;

  @JsonKey(name: 'schedule_date')
  final DateTime? scheduleDate;

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;
  final String? description;
  final List<Work>? works;

  factory ListAssetDetail.fromJson(Map<String, dynamic> json) => _$ListAssetDetailFromJson(json);

}

@JsonSerializable(createToJson: false)
class Work {
  Work({
    required this.name,
    required this.description,
    required this.userId,
  });

  final String? name;
  final String? description;

  @JsonKey(name: 'user_id')
  final int? userId;

  factory Work.fromJson(Map<String, dynamic> json) => _$WorkFromJson(json);

}
