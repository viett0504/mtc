import 'package:json_annotation/json_annotation.dart';

part 'list_filter_asset_model.g.dart';

@JsonSerializable(createToJson: false)
class ListFilterAssetModel {
  ListFilterAssetModel({
    required this.status,
    required this.data,
  });

  final String? status;
  final List<FilterModel>? data;

  factory ListFilterAssetModel.fromJson(Map<String, dynamic> json) => _$ListFilterAssetModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FilterModel {
  FilterModel({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory FilterModel.fromJson(Map<String, dynamic> json) => _$FilterModelFromJson(json);
}
