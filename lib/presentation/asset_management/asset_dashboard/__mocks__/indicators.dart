import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/indicator_text.dart';
import 'package:flutter/material.dart';

List<Widget> indicators({
  required double inUse,
  required double inStock,
}) {
  return [
    Indicator(
      color: const Color(0xFF5B93FF),
      text: "Phòng ngừa",
      textValue: inUse.toString(),
    ),
    Indicator(
      color: const Color(0xFFFFD66B),
      text: "Khắc phục",
      textValue: inStock.toString(),
    ),
  ];
}

List<Widget> indicatorsAssets({
  required Color colorHex,
  required double inQuantity,
  required double percentEquipment,
  required String textValue,
}) {
  return [
    IndicatorAssets(
      textValue: textValue,
      percentEquipment: percentEquipment,
      colorHex: colorHex,
      inQuantity: inQuantity,
    ),
  ];
}
