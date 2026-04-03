import 'package:base_getx/core/models/asset_dashboard/asset_statistic_maintenance.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_model.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/__mocks__/indicators.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/rounded_doughnut_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get_rx/get_rx.dart';

class MaintenancePieChart extends StatelessWidget {
  final Rxn<AssetStatistic>? dataAssetStatistic;
  final Rxn<AssetStatisticMaintenance>? dataAssetStatisticMaintenance;
  final bool isMaintenanceChart;

  final String centerText;

  const MaintenancePieChart({
    super.key,
    this.dataAssetStatistic,
    required this.centerText,
    this.dataAssetStatisticMaintenance,
    this.isMaintenanceChart = false,
  });

  @override
  Widget build(BuildContext context) {
    const maxHeightChart = 240.0;
    final totalMaintenanceRequest = dataAssetStatisticMaintenance!.value!.totalMaintenanceRequest!.toDouble();
    final totalMaintenanceRequestCorrective =
        dataAssetStatisticMaintenance!.value!.totalMaintenanceRequestCorrective!.toDouble();
    final totalMaintenanceRequestPreventive =
        dataAssetStatisticMaintenance!.value!.totalMaintenanceRequestPreventive!.toDouble();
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
        const SizedBox(
          height: 20,
        ),
        SizedBox(
          height: maxHeightChart,
          child: Stack(
            alignment: Alignment.center,
            children: [
              RoundedDoughnutChart(
                values: [totalMaintenanceRequestPreventive, totalMaintenanceRequestCorrective],
                colors: const [Color(0xFF5B93FF), Color(0xFFFFD66B)],
                size: maxHeightChart,
                thickness: 30, // độ dày vành
                startAngleDeg: -90, // bắt đầu từ đỉnh
                gapDeg: 2, // khe trắng mảnh giữa các lát
                trackColor: const Color(0xFFF0F3FF), // nền nhạt phía sau
                centerText: Text(
                  '${totalMaintenanceRequest.toInt()}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
                labels: [totalMaintenanceRequestPreventive, totalMaintenanceRequestCorrective],
                labelRadiusOffset: -12,
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 30,
        ),
        SizedBox(
          height: (indicators(
                        inUse: totalMaintenanceRequestPreventive,
                        inStock: totalMaintenanceRequestCorrective,
                      ).length /
                      2)
                  .ceil() *
              60,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 86,
              mainAxisSpacing: 12,
              childAspectRatio: 4,
            ),
            itemCount: indicators(
              inUse: totalMaintenanceRequestPreventive,
              inStock: totalMaintenanceRequestCorrective,
            ).length,
            itemBuilder: (_, i) => indicators(
              inUse: totalMaintenanceRequestPreventive,
              inStock: totalMaintenanceRequestCorrective,
            )[i],
          ),
        ),
      ],
    );
  }
}
