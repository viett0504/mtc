import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory/controller/inventory_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory/widgets/inventory_card.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InventoryManagement extends StatefulWidget {
  const InventoryManagement({super.key});

  @override
  State<InventoryManagement> createState() => _InventoryManagementState();
}

class _InventoryManagementState extends State<InventoryManagement> {
  late InventoryController controller;

  @override
  void initState() {
    super.initState();
    controller = InventoryController();
    if (Get.isRegistered<InventoryController>()) {
      Get.replace(controller);
    } else {
      Get.put(controller);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: const CustomAppBar(
        'Quản lý phiếu kiểm kê',
      ),
      body: Column(
        children: [
          // Filter summary bar
          Obx(() {
            if (controller.selectedState.value.isEmpty &&
                controller.startDate.value == null &&
                controller.endDate.value == null) {
              return const SizedBox.shrink();
            }

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.white,
              child: Row(
                children: [
                  Icon(
                    Icons.filter_alt,
                    size: 18,
                    color: Colors.blue[700],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      controller.filterSummary,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: controller.clearFilters,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Xóa',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          // Body content
          Expanded(
            child: Obx(() {
              if (controller.errorMessage.value.isNotEmpty && controller.inventoryList.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: controller.refreshData,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Empty state
              if (controller.inventoryList.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Chưa có phiếu kiểm kê nào',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              // Data list
              return RefreshIndicator(
                onRefresh: controller.refreshData,
                child: Column(
                  children: [
                    // Pagination info
                    if (controller.totalRecordsInfo.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        color: Colors.white,
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 8),
                            Text(
                              controller.totalRecordsInfo,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),

                    // List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: controller.inventoryList.length + (controller.hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          // Load more indicator
                          if (index == controller.inventoryList.length) {
                            if (controller.isLoadingMore.value) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            } else {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: ElevatedButton.icon(
                                    onPressed: controller.loadMore,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Tải thêm'),
                                  ),
                                ),
                              );
                            }
                          }

                          final item = controller.inventoryList[index];
                          return InventoryCard(
                            item: item,
                            onTap: () {
                              Get.toNamed(
                                Routes.inventoryDetail,
                                arguments: {'inventoryId': item.id},
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
