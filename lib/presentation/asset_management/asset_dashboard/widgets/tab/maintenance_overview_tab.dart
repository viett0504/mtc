import 'package:base_getx/presentation/asset_management/asset_dashboard/controllers/dashboard_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/pie_chart_maintenance.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/unit_list_view.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/search_not_found_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MaintenanceOverviewTab extends StatelessWidget {
  final AssetDashboardController controller;
  final String centerText;

  const MaintenanceOverviewTab({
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
        final hasChartData = controller.maintenanceStatistic.value != null;
        final hasListData = controller.maintenanceUnitGroups.isNotEmpty;

        // Nếu cả 2 đều rỗng, hiển thị 1 SearchNotFoundWidget duy nhất
        if (!hasChartData && !hasListData) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 100),
              child: const SearchNotFoundWidget(
                message: 'Không tìm thấy dữ liệu bảo trì',
              ),
            ),
          );
        }

        // Nếu có ít nhất 1 trong 2 có data, hiển thị layout bình thường
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // ================= PIE CHART =================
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
                  child: MaintenancePieChart(
                    centerText: centerText,
                    dataAssetStatisticMaintenance: controller.maintenanceStatistic,
                    isMaintenanceChart: true,
                  ),
                ),

              // ================= UNIT LIST =================
              if (hasListData)
                UnitListView(
                  maintenanceGroups: controller.maintenanceUnitGroups.toList(),
                  mode: 2,
                ),
            ],
          ),
        );
      }),
    );
  }
}
