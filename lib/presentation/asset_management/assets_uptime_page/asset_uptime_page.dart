import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/Assets_time/asset_time_model.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/search_not_found_widget.dart';
import 'package:base_getx/presentation/asset_management/assets_uptime_page/asset_uptime_controller.dart';
import 'package:base_getx/presentation/asset_management/assets_uptime_page/asset_uptime_detail/widget/asset_uptime_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AssetUptimePage extends StatelessWidget {
  const AssetUptimePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AssetUptimeController controller = Get.put(AssetUptimeController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        'Giờ hoạt động',
        showSearchButton: true,
        onSearch: controller.handleSearch,
        searchHintText: 'Tìm theo tên hoặc mã tài sản',
      ),
      body: Obx(
        () => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Vị trí tài sản",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: const Color(0xFFF6F7F9),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: controller.selectedTag.value,
                              items: const [
                                'Tất cả',
                                'Cao Bằng',
                                'Hà Nội',
                                'Núi Pháo',
                                'Quang Sơn',
                                'Sơn Tây',
                                'Tân Thịnh',
                              ]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  // Gọi đến phương thức mới trong controller
                                  controller.filterByTag(value);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => Get.toNamed(Routes.scanQr),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6F7F9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: const Icon(Icons.qr_code, size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: controller.filteredAssets.isEmpty && !controller.isLoading.value
                  ? const SearchNotFoundWidget()
                  : SmartRefresher(
                      controller: controller.refreshController,
                      enablePullDown: true,
                      enablePullUp: true,
                      onRefresh: controller.onRefresh,
                      onLoading: controller.loadMore,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 12),
                        // Thêm padding top
                        itemCount: controller.filteredAssets.length,
                        itemBuilder: (context, index) {
                          final Datum asset = controller.filteredAssets[index];
                          return AssetCard(asset: asset);
                        },
                      ),
                    ),
            ),
            if (controller.isLoading.value && controller.filteredAssets.isEmpty)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
