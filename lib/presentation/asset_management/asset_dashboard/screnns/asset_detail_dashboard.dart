import 'package:base_getx/presentation/asset_management/asset_dashboard/controllers/asset_detail_dashboard_controller.dart';
import 'package:base_getx/presentation/asset_management/widgets/asset_header.dart';
import 'package:base_getx/presentation/asset_management/widgets/document_tab.dart';
import 'package:base_getx/presentation/asset_management/widgets/history_tab.dart';
import 'package:base_getx/presentation/asset_management/widgets/spec_tab.dart';

import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssetDetailDashboardPage extends StatelessWidget {
  const AssetDetailDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final int assetId = Get.arguments['unitId'] ?? 0;
    final controller = Get.put(AssetDetailDashboardController(assetId));

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7F9),
        appBar: const CustomAppBar('Chi tiết tài sản'),
        body: Obx(
          () => controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : controller.errorMessage.isNotEmpty
                  ? Center(child: Text(controller.errorMessage.value))
                  : NestedScrollView(
                      headerSliverBuilder: (context, innerBoxIsScrolled) => [
                        SliverToBoxAdapter(
                          child: AssetHeader(assetDetails: controller.assetDetail.value),
                        ),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _TabBarDelegate(
                            const TabBar(
                              labelColor: Color(0xFFA13636),
                              unselectedLabelColor: Colors.black54,
                              indicatorColor: Color(0xFFA13636),
                              indicatorSize: TabBarIndicatorSize.tab,
                              tabs: [
                                Tab(text: 'Thông số'),
                                Tab(text: 'Giấy tờ'),
                                Tab(text: 'Lịch sử'),
                              ],
                            ),
                          ),
                        ),
                      ],
                      body: TabBarView(
                        children: [
                          SpecTab(assetDetails: controller.assetDetail.value),
                          DocumentTab(assetDetails: controller.assetDetail.value),
                          HistoryTab(assetDetails: controller.assetDetail.value),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}
