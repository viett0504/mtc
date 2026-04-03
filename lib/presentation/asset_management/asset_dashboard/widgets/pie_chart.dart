import 'dart:math';

import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_maintenance.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_model.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/generate_unique_color.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/indicator_text.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/rounded_doughnut_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get_rx/get_rx.dart';

class AssetPieChart extends StatelessWidget {
  final Rxn<AssetStatistic>? dataAssetStatistic;
  final Rxn<AssetStatisticMaintenance>? dataAssetStatisticMaintenance;

  final String centerText;

  const AssetPieChart({
    super.key,
    this.dataAssetStatistic,
    required this.centerText,
    this.dataAssetStatisticMaintenance,
  });

  @override
  Widget build(BuildContext context) {
    const maxHeightChart = 250.0;

    // Lọc items có quantity > 0
    final items = dataAssetStatistic?.value?.items ?? [];
    // final filteredItems = items.where((item) => (item.quantity ?? 0) > 0).toList();

    // Map values và colors
    final List<double> values = items.map((item) => item.percentEquipment ?? 0.0).toList();
    final List<num> valuesQuantity = items.map((item) => item.quantity ?? 0.0).toList();

    final random = Random();
    final colors = List.generate(
      items.length,
      (index) {
        final item = items[index];

        // Nếu có colorHex từ API, ưu tiên dùng
        if (item.colorHex != null &&
            item.colorHex != false &&
            item.colorHex.toString().isNotEmpty &&
            item.colorHex.toString().startsWith('#')) {
          try {
            final hexColor = item.colorHex.toString().replaceAll('#', '');
            return Color(int.parse('FF$hexColor', radix: 16));
          } catch (e) {
            // Nếu parse lỗi, tiếp tục logic bên dưới
          }
        }

        // Nếu index < số màu trong array, dùng màu từ array
        if (index < AppColors.defaultColors.length) {
          return AppColors.defaultColors[index];
        }

        // Nếu vượt quá, sinh màu ngẫu nhiên không trùng
        return generateUniqueColor(random);
      },
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            centerText,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: maxHeightChart,
          child: Stack(
            alignment: Alignment.center,
            children: [
              RoundedDoughnutChart(
                values: values,
                colors: colors,
                size: maxHeightChart,
                thickness: 30,
                startAngleDeg: -45,
                gapDeg: 2,
                labels: valuesQuantity,
                labelRadiusOffset: -12,
                trackColor: const Color(0xFFF0F3FF),
                centerText: Text(
                  '${dataAssetStatistic?.value?.totalEquipment ?? 0}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        // GridView cho indicators
        SizedBox(
          height: (items.length / 2).ceil() * 68.0,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 18,
              mainAxisSpacing: 10,
              childAspectRatio: 3,
            ),
            itemCount: items.length,
            itemBuilder: (_, index) {
              final item = items[index];
              return IndicatorAssets(
                textValue: item.name ?? '',
                percentEquipment: item.percentEquipment ?? 0.0,
                colorHex: colors[index],
                inQuantity: (item.quantity ?? 0).toDouble(),
              );
            },
          ),
        ),
      ],
    );
  }
}
