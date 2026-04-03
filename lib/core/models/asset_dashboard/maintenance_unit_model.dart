import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'maintenance_unit_model.g.dart';

/// =======================
/// RESPONSE
/// =======================
@JsonSerializable()
class MaintenanceResponse {
  final String? status;
  final List<MaintenanceGroup>? data;

  MaintenanceResponse({
    this.status,
    this.data,
  });

  factory MaintenanceResponse.fromJson(Map<String, dynamic> json) => _$MaintenanceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceResponseToJson(this);
}

/// =======================
/// GROUP (KHỐI BẢO TRÌ)
/// =======================
@JsonSerializable()
class MaintenanceGroup {
  final int id;
  final String name;

  @JsonKey(name: 'total_asset')
  final int? totalAsset;

  final List<MaintenanceUnit>? items;

  MaintenanceGroup({
    required this.id,
    required this.name,
    this.totalAsset,
    this.items,
  });

  factory MaintenanceGroup.fromJson(Map<String, dynamic> json) => _$MaintenanceGroupFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceGroupToJson(this);
}

/// =======================
/// ITEM (ĐƠN VỊ BẢO TRÌ)
/// =======================
@JsonSerializable()
class MaintenanceUnit {
  final int id;
  final String name;

  @JsonKey(
    name: 'color_hex',
    fromJson: _colorFromJson,
    toJson: _colorToJson,
  )
  final String? colorHex;

  /// Số lượng bảo trì định kỳ
  @JsonKey(name: 'preventive_count')
  final int preventiveCount;

  /// Số lượng sửa chữa
  @JsonKey(name: 'corrective_count')
  final int correctiveCount;

  /// % bảo trì định kỳ
  @JsonKey(name: 'present_preventive')
  final double preventivePercent;

  /// % sửa chữa
  @JsonKey(name: 'present_corrective')
  final double correctivePercent;

  /// Tổng tài sản
  @JsonKey(name: 'total_asset')
  final int totalAsset;

  MaintenanceUnit({
    required this.id,
    required this.name,
    this.colorHex,
    required this.preventiveCount,
    required this.correctiveCount,
    required this.preventivePercent,
    required this.correctivePercent,
    required this.totalAsset,
  });

  /// Color dùng cho chart / UI
  Color get color => _hexToColor(colorHex) ?? Colors.grey;

  factory MaintenanceUnit.fromJson(Map<String, dynamic> json) => _$MaintenanceUnitFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceUnitToJson(this);

  /// API có thể trả: false | null | string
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
