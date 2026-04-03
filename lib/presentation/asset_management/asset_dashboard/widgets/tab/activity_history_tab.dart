import 'package:base_getx/presentation/asset_management/asset_dashboard/controllers/dashboard_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/line_chart.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/unit_list_view.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/search_not_found_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ActivityHistoryTab extends StatelessWidget {
  final AssetDashboardController controller;
  final String centerText;

  const ActivityHistoryTab({
    super.key,
    required this.controller,
    required this.centerText,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await controller.refreshApprovalRequestData();
      },
      child: Obx(
        () {
          final hasChartData = controller.approvalRequestSummary.value != null;
          final hasListData = controller.approvalRequestList.isNotEmpty;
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
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Pie Chart Card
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
                    child: AssetLineChart(
                      centerText: centerText,
                    ),
                  ),
                if (hasListData)
                  UnitListView(
                    historyGroups: controller.approvalRequestList,
                    mode: 3,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
