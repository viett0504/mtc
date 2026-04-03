import 'package:json_annotation/json_annotation.dart';

part 'update_asset_time.g.dart';

@JsonSerializable(createToJson: false)
class AssetTimeDetail {
  AssetTimeDetail({
    required this.operatingDate,
    required this.operatingHours,
  });

  @JsonKey(name: 'operating_date')
  final DateTime? operatingDate;

  @JsonKey(name: 'operating_hours')
  final double? operatingHours;

  factory AssetTimeDetail.fromJson(Map<String, dynamic> json) => _$AssetTimeDetailFromJson(json);

}
