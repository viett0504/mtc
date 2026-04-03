import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_list_line/controllers/asset_inventory_list_line_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_list_line/widgets/asset_list_line_card.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssetInventoryListLineScreen extends StatelessWidget {
  const AssetInventoryListLineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AssetInventoryListLineController());
    // String? focusedItemId;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: const CustomAppBar('Danh sách tài sản kiểm kê'),
      body: Obx(() {
        // Loading state
        if (controller.isLoading.value && controller.inventoryLines.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Error state
        if (controller.errorMessage.isNotEmpty && controller.inventoryLines.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  controller.errorMessage.value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.refreshData(),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        }

        // Empty state
        if (controller.inventoryLines.isEmpty) {
          return const Center(
            child: Text('Không có tài sản nào'),
          );
        }

        return Column(
          children: [
            // Filter tabs
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFEEEEEE),
                    width: 1,
                  ),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                      controller,
                      'Tất cả',
                      'all',
                      controller.totalAssets,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      controller,
                      'Chưa kiểm kê',
                      'not_inventoried',
                      controller.notInventoriedCount,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      controller,
                      'Đang sử dụng',
                      'in_use',
                      controller.activeCount,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      controller,
                      'Mất',
                      'lost',
                      controller.lostCount,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => controller.refreshData(),
                child: Obx(
                  () => ListView.separated(
                    key: ValueKey(
                      'list_${controller.inventoryLines.length}_${controller.selectedStateFilter.value}',
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    itemCount: controller.filteredLines.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final line = controller.filteredLines[index];
                      return Obx(
                        () => AssetInventoryLineCard(
                          key: ValueKey('line_${line.id}_${line.state}'),
                          line: line,
                          isFocused: controller.isFocused(line.id),
                          onFocusRequest: () {
                            controller.setFocus(line.id);
                          },
                          onUpdate: (newState) {
                            controller.updateLineState(line.id, newState);
                          },
                          onCancel: () {
                            controller.cancelEdit();
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Button Quét mã cố định
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.toNamed(Routes.assetStatusUpdateScreen);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    label: const Text(
                      'Quét mã',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildFilterChip(
    AssetInventoryListLineController controller,
    String label,
    String value,
    int count,
  ) {
    final isSelected = controller.selectedStateFilter.value == value;

    return FilterChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          controller.filterByState(value);
        }
      },
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary.withOpacity(0.1),
      checkmarkColor: AppColors.primary,
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: isSelected ? AppColors.primary : const Color(0xFF757575),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.primary : const Color(0xFFEEEEEE),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    );
  }
}
