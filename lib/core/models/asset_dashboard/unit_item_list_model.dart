import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'unit_item_list_model.g.dart';

@JsonSerializable()
class UnitItemList {
  final String title;
  final String value;
  final String percentage;

  /// `Color` không parse trực tiếp được nên ta convert sang `int` (ARGB).
  @ColorConverter()
  final Color color;

  UnitItemList({
    required this.title,
    required this.value,
    required this.percentage,
    required this.color,
  });

  /// From JSON
  factory UnitItemList.fromJson(Map<String, dynamic> json) => _$UnitItemListFromJson(json);

  /// To JSON
  Map<String, dynamic> toJson() => _$UnitItemListToJson(this);
}

/// Custom converter cho Color
class ColorConverter implements JsonConverter<Color, int> {
  const ColorConverter();

  @override
  Color fromJson(int json) => Color(json);

  @override
  int toJson(Color color) => color.value;
}
