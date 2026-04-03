import 'package:json_annotation/json_annotation.dart';

part 'asset_model.g.dart';

@JsonSerializable()
class AssetModel {
  final int id;
  final String name;
  @JsonKey(name: 'asset_code')
  final String? assetCode;

  AssetModel({
    required this.id,
    required this.name,
    this.assetCode,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) =>
      _$AssetModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssetModelToJson(this);
}
