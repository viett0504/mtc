import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/core/models/list_asset_detail/asset_detail_model.dart';
import 'package:base_getx/presentation/asset_management/widgets/document_tab.dart';
import 'package:base_getx/presentation/asset_management/widgets/spec_tab.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/detail_pages/asset_detail_controller.dart';
import 'package:base_getx/presentation/asset_management/widgets/history_tab.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';

class AssetDetailPage extends StatelessWidget {
  const AssetDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final int assetId = Get.arguments['id'] ?? 0;
    final AssetDetailController controller = Get.put(AssetDetailController(assetId));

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
                          child: _buildHeader(controller.assetDetail.value),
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
                          DocumentTab(
                            assetDetails: controller.assetDetail.value,
                          ),
                          HistoryTab(
                            assetDetails: controller.assetDetail.value,
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildHeader(AssetDetails? assetDetails) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      padding: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            child: assetDetails?.avatar != null && assetDetails!.avatar!.isNotEmpty
                ? Image.memory(
                    base64Decode(
                      assetDetails.avatar!,
                    ),
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      Assets.images.imgAsset.path,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.broken_image,
                        size: 160,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Image.asset(
                    Assets.images.imgAsset.path,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.broken_image,
                      size: 160,
                      color: Colors.grey,
                    ),
                  ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                assetDetails?.name ?? '---',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF8D2929),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  assetDetails?.donViSoHuuId ?? '---',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              Text('Mã: ${assetDetails?.assetCode ?? '---'}'),
              Text(
                'Vị trí: ${assetDetails?.viTriDetail ?? '---'}',
              ),
            ],
          ).paddingSymmetric(horizontal: 16),
        ],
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
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}
