import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/search_not_found_widget.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/controllers/asset_management_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/widgets/asset_card_list.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/widgets/filter_button_list.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/widgets/scan_qr_button_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// Phần body chính của màn hình Danh sách tài sản
class AssetManagementBody extends StatelessWidget {
  final AssetManagementController controller;

  const AssetManagementBody({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetManagementController>(
      init: controller,
      builder: (ctrl) {
        return Column(
          children: [
            _buildFilterSection(ctrl),
            Expanded(
              child: _buildListSection(ctrl),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterSection(AssetManagementController ctrl) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FilterButton(
                  label: "Bộ lọc", // Đơn vị sử dụng
                  appliedText: "Đang áp dụng",
                  notAppliedText: "Chưa áp dụng",
                  isApplied: ctrl.isAppliedFilter(),
                  onTap: () async {
                    final result = await Get.toNamed(Routes.filterAssetPage);
                    if (result is bool && result == true) {
                      ctrl.fetchAssets(isInitialLoad: true);
                      debugPrint("Áp dụng filter thành công");
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              const ScanQrButton(),
            ],
          ),
          const SizedBox(height: 12),
          //   Row(
          //     children: [
          //       Expanded(
          //         child: FilterButton(
          //           label: "Mã tài sản",
          //           appliedText: "Đang áp dụng",
          //           notAppliedText: "Chọn mã",
          //           isApplied: ctrl.isAssetCodeFilterApplied(),
          //           onTap: () async {
          //             // TODO: Implement
          //           },
          //         ),
          //       ),
          //       const SizedBox(width: 12),
          //       Expanded(
          //         child: FilterButton(
          //           label: "Nhóm tài sản",
          //           appliedText: "Đang áp dụng",
          //           notAppliedText: "Chọn nhóm",
          //           isApplied: ctrl.isAssetGroupFilterApplied(),
          //           onTap: () async {
          //             // TODO: Implement
          //           },
          //         ),
          //       ),
          //     ],
          //   ),
        ],
      ),
    );
  }

  Widget _buildListSection(AssetManagementController ctrl) {
    if (ctrl.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (ctrl.errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          ctrl.errorMessage,
          style: const TextStyle(color: Colors.red),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (ctrl.filteredAssets.isEmpty) {
      return const SearchNotFoundWidget(
        message: 'Không tìm thấy tài sản liên quan',
      );
    }

    return SmartRefresher(
      controller: ctrl.refreshController,
      enablePullDown: true,
      enablePullUp: true,
      onRefresh: ctrl.onRefresh,
      onLoading: ctrl.loadMore,
      footer: _buildFooter(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: ctrl.filteredAssets.length,
        itemBuilder: (context, index) {
          final asset = ctrl.filteredAssets[index];
          return AssetCardList(
            key: ValueKey(asset.id),
            asset: asset,
            onTap: () {
              Get.toNamed(
                Routes.assetDetailPage,
                arguments: {'id': asset.id},
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFooter() {
    return CustomFooter(
      builder: (context, mode) {
        Widget body;
        if (mode == LoadStatus.idle) {
          body = const Text("Kéo lên để tải thêm");
        } else if (mode == LoadStatus.loading) {
          body = const CircularProgressIndicator();
        } else if (mode == LoadStatus.failed) {
          body = const Text("Tải thất bại, kéo lại");
        } else if (mode == LoadStatus.canLoading) {
          body = const Text("Thả tay để tải");
        } else {
          body = const Text("Đã tải hết dữ liệu");
        }
        return SizedBox(
          height: 55,
          child: Center(child: body),
        );
      },
    );
  }
}
