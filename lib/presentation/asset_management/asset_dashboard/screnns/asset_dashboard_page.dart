import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/controllers/dashboard_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/tab/activity_history_tab.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/tab/asset_overview_tab.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/tab/maintenance_overview_tab.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssetDashboardPage extends StatelessWidget {
  const AssetDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AssetDashboardController());

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        appBar: const CustomAppBar('Dashboard'),
        body: Column(
          children: [
            Container(
              color: Colors.white,
              child: const TabBar(
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.black54,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                tabs: [
                  Tab(text: 'Tài sản'),
                  Tab(text: 'Bảo trì'),
                  Tab(text: 'Hoạt động'),
                ],
              ),
            ),

            // Tab Bar View
            Expanded(
              child: TabBarView(
                children: [
                  // Tab Tài sản (view hiện tại)
                  AssetOverviewTab(
                    controller: controller,
                    centerText: 'Tổng số lượng tài sản theo khối',
                  ),

                  // Tab Bảo trì
                  MaintenanceOverviewTab(
                    controller: controller,
                    centerText: 'Tổng số yêu cầu bảo trì',
                  ),

                  // Tab Hoạt động
                  ActivityHistoryTab(
                    controller: controller,
                    centerText: 'Tổng phiếu hoạt động',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
