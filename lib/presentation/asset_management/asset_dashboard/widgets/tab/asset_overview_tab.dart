import 'package:base_getx/presentation/asset_management/asset_dashboard/controllers/dashboard_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/pie_chart.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/unit_list_view.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/search_not_found_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssetOverviewTab extends StatelessWidget {
  final AssetDashboardController controller;
  final String centerText;

  const AssetOverviewTab({
    super.key,
    required this.controller,
    required this.centerText,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await controller.refreshListController();
      },
      child: Obx(() {
        final hasChartData = controller.assetStatisticData.value != null;
        final hasListData = controller.assetUnitGroups.isNotEmpty;

        // Nếu cả 2 đều rỗng, hiển thị 1 SearchNotFoundWidget duy nhất
        if (!hasChartData && !hasListData) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 100),
              child: const SearchNotFoundWidget(
                message: 'Không tìm thấy dữ liệu',
              ),
            ),
          );
        }

        // Nếu có ít nhất 1 trong 2 có data, hiển thị layout bình thường
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // ================= CHART =================
              if (hasChartData)
                Container(
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.all(12),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  child: AssetPieChart(
                    centerText: centerText,
                    dataAssetStatistic: controller.assetStatisticData,
                  ),
                ),

              // ================= LIST =================
              if (hasListData)
                UnitListView(
                  assetGroups: controller.assetUnitGroups.toList(),
                  mode: 1,
                ),
            ],
          ),
        );
      }),
    );
  }
}