import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/controllers/dashboard_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/search_not_found_widget.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/widgets/build_asset_card.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AssetDashboardDetailPage extends StatefulWidget {
  const AssetDashboardDetailPage({super.key, required unitId});

  @override
  State<AssetDashboardDetailPage> createState() => _AssetDashboardDetailPageState();
}

class _AssetDashboardDetailPageState extends State<AssetDashboardDetailPage> {
  final AssetDashboardController controller = Get.put(AssetDashboardController());
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  final RxBool isSearchVisible = false.obs;
  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>?;
    final int? unitId = int.tryParse((args?['unitId'] ?? '').toString());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (unitId != null) {
        controller.initWithLocation(unitId); // nhớ đổi initWithLocation nhận int
      } else {
        controller.errorMessage.value = 'Thiếu hoặc sai unitId';
      }
    });
  }

  void _toggleSearch() {
    isSearchVisible.value = !isSearchVisible.value;
    if (isSearchVisible.value) {
      Future.delayed(const Duration(milliseconds: 100), () {
        searchFocusNode.requestFocus();
      });
    } else {
      searchController.clear();
      searchFocusNode.unfocus();
      controller.handleSearch('');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: CustomAppBar(
        'Danh sách tài sản',
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                isSearchVisible.value ? Icons.close : Icons.search,
                color: Colors.white,
              ),
              onPressed: _toggleSearch,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar xuất hiện bên dưới AppBar
          Obx(
            () => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: isSearchVisible.value ? 70 : 0,
              curve: Curves.easeInOut,
              child: isSearchVisible.value
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: searchController,
                        focusNode: searchFocusNode,
                        decoration: InputDecoration(
                          hintText: 'Tìm theo tên hoặc mã tài sản',
                          hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                          prefixIcon: const Icon(Icons.search, color: Colors.grey),
                          suffixIcon: searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, color: Colors.grey),
                                  onPressed: () {
                                    searchController.clear();
                                    controller.handleSearch('');
                                    setState(() {});
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        onChanged: (value) {
                          setState(() {});
                          controller.handleSearch(value);
                        },
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),

          // Content area
          Expanded(
            child: Obx(() {
              // Show error
              if (controller.errorMessage.value.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        controller.errorMessage.value,
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => controller.refreshListControllerDetail(),
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                );
              }

              // Show loading for initial load
              if (controller.isAssetDetailLoading.value && controller.assetDetail.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.red.shade300),
                      ),
                      const SizedBox(height: 16),
                      const Text('Đang tải dữ liệu...'),
                    ],
                  ),
                );
              }

              // Show empty state
              if (controller.assetDetail.isEmpty) {
                return const SearchNotFoundWidget(
                  message: 'Không tìm thấy tài sản liên quan',
                );
              }

              // Show list with pull to refresh
              return SmartRefresher(
                controller: controller.refreshController,
                enablePullDown: true,
                enablePullUp: true,
                onRefresh: controller.refreshListControllerDetail,
                onLoading: controller.loadMore,
                header: WaterDropMaterialHeader(
                  backgroundColor: Colors.red.shade300,
                  color: Colors.white,
                ),
                footer: CustomFooter(
                  builder: (BuildContext context, LoadStatus? mode) {
                    Widget body;
                    if (mode == LoadStatus.idle) {
                      body = const Text("Kéo lên để tải thêm");
                    } else if (mode == LoadStatus.loading) {
                      body = const CircularProgressIndicator();
                    } else if (mode == LoadStatus.failed) {
                      body = const Text("Tải thất bại! Nhấn để thử lại");
                    } else if (mode == LoadStatus.canLoading) {
                      body = const Text("Thả ra để tải thêm");
                    } else {
                      body = const Text("Đã tải hết dữ liệu");
                    }
                    return SizedBox(
                      height: 55.0,
                      child: Center(child: body),
                    );
                  },
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: controller.assetDetail.length,
                  itemBuilder: (context, index) {
                    final asset = controller.assetDetail[index];
                    return BuildAssetCard(
                      name: asset.name,
                      donViSoHuuName: asset.donViSoHuuName,
                      donViSoHuuId: asset.donViSoHuuId,
                      assetCode: asset.assetCode,
                      locationName: asset.locationName,
                      status: asset.status,
                      onTap: () {
                        Get.toNamed(
                          Routes.assetDetailDashboardPage,
                          arguments: {'unitId': asset.id},
                        );
                      },
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
