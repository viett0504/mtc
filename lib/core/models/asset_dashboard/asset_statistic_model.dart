import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'asset_statistic_model.g.dart';

/// =======================
/// RESPONSE
/// =======================
@JsonSerializable()
class AssetStatisticResponse {
  final String status;
  final AssetStatistic data;

  AssetStatisticResponse({
    required this.status,
    required this.data,
  });

  factory AssetStatisticResponse.fromJson(Map<String, dynamic> json) => _$AssetStatisticResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetStatisticResponseToJson(this);
}

@JsonSerializable()
class AssetStatistic {
  @JsonKey(name: 'total_equipment', fromJson: _intFromJson)
  final int? totalEquipment;

  final List<AssetStatisticItem>? items;

  AssetStatistic({
    this.totalEquipment,
    this.items,
  });

  factory AssetStatistic.fromJson(Map<String, dynamic> json) => _$AssetStatisticFromJson(json);

  Map<String, dynamic> toJson() => _$AssetStatisticToJson(this);

  static int _intFromJson(dynamic json) {
    if (json == null) return 0;
    if (json is num) return json.toInt();
    return 0;
  }
}

@JsonSerializable()
class AssetStatisticItem {
  final int? id;
  final String? name;

  @JsonKey(name: 'color_hex', fromJson: _colorFromJson)
  final String? colorHex;

  @JsonKey(fromJson: _intFromJson)
  final int? quantity;

  @JsonKey(name: 'percent_equipment', fromJson: _doubleFromJson)
  final double? percentEquipment;

  AssetStatisticItem({
    this.id,
    this.name,
    this.colorHex,
    this.quantity,
    this.percentEquipment,
  });

  /// UI helper
  Color get color => _hexToColor(colorHex) ?? Colors.grey;

  factory AssetStatisticItem.fromJson(Map<String, dynamic> json) => _$AssetStatisticItemFromJson(json);

  Map<String, dynamic> toJson() => _$AssetStatisticItemToJson(this);

  // ---------- helpers ----------
  static String? _colorFromJson(dynamic json) {
    if (json == null || json == false) return null;
    return json as String;
  }

  static int _intFromJson(dynamic json) {
    if (json == null) return 0;
    if (json is num) return json.toInt();
    return 0;
  }

  static double _doubleFromJson(dynamic json) {
    if (json == null) return 0.0;
    if (json is num) return json.toDouble();
    return 0.0;
  }

  static Color? _hexToColor(String? hex) {
    if (hex == null || hex.isEmpty) return null;
    try {
      final buffer = StringBuffer('ff')..write(hex.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return null;
    }
  }
}
