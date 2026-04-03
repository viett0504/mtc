import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'asset_unit_model.g.dart';

/// =======================
/// RESPONSE
/// =======================
@JsonSerializable()
class AssetUnitResponse {
  final String? status;

  /// Danh sách KHỐI / GROUP
  final List<AssetUnitGroup>? data;

  AssetUnitResponse({
    this.status,
    this.data,
  });

  factory AssetUnitResponse.fromJson(Map<String, dynamic> json) => _$AssetUnitResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetUnitResponseToJson(this);
}

/// =======================
/// GROUP (KHỐI)
/// =======================
@JsonSerializable()
class AssetUnitGroup {
  final int id;
  final String name;

  @JsonKey(name: 'total_asset')
  final int? totalAsset;

  /// Danh sách tài sản con
  final List<AssetUnit>? items;

  AssetUnitGroup({
    required this.id,
    required this.name,
    required this.totalAsset,
    required this.items,
  });

  factory AssetUnitGroup.fromJson(Map<String, dynamic> json) => _$AssetUnitGroupFromJson(json);

  Map<String, dynamic> toJson() => _$AssetUnitGroupToJson(this);
}

/// =======================
/// ITEM (TÀI SẢN)
/// =======================
@JsonSerializable()
class AssetUnit {
  final int id;
  final String name;

  @JsonKey(name: 'color_hex', fromJson: _colorFromJson, toJson: _colorToJson)
  final String? colorHex;

  @JsonKey(name: 'asset_count')
  final int assetCount;

  @JsonKey(name: 'percent_unit')
  final double? percentUnit;

  AssetUnit({
    required this.id,
    required this.name,
    this.colorHex,
    required this.assetCount,
    this.percentUnit,
  });

  /// Convert từ hex sang Color (fallback grey)
  Color get color => _hexToColor(colorHex) ?? Colors.grey;

  factory AssetUnit.fromJson(Map<String, dynamic> json) => _$AssetUnitFromJson(json);

  Map<String, dynamic> toJson() => _$AssetUnitToJson(this);

  /// API có thể trả false | null | string
  static String? _colorFromJson(dynamic json) {
    if (json == null || json == false) return null;
    return json as String;
  }

  static dynamic _colorToJson(String? color) => color;

  static Color? _hexToColor(String? hex) {
    if (hex == null || hex.isEmpty) return null;
    final buffer = StringBuffer('ff')..write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}
