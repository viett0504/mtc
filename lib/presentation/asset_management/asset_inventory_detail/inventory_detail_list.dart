import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_list_line/controllers/asset_inventory_list_line_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_list_line/widgets/asset_list_line_card.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssetInventoryDetailList extends StatelessWidget {
  const AssetInventoryDetailList({super.key});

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
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => controller.refreshData(),
                    child: Obx(
                          () => ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        itemCount: controller.filteredLines.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final line = controller.filteredLines[index];
                            return Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              color: Colors.white,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                // child: ListTile(
                                //   dense: true,
                                //   contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                                //   title: Text(
                                //     line.assetName ?? '',
                                //     maxLines: 2,
                                //     overflow: TextOverflow.ellipsis,
                                //     style: TextStyles.text14,
                                //   ),
                                //   trailing: stateBadge(line.state ?? ''),
                                // ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "${line.assetCode ?? ''} - ${line.assetName ?? ''}",
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        softWrap: true,
                                        style: TextStyles.text14.copyWith(height: 1.4),
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 120),
                                      child: stateBadge(line.state ?? ''),
                                    ),
                                  ],
                                ),

                              ),
                            );
                        },
                      ),
                    ),
                  ),
                ),
              ],
          );
        }),
    );
  }
}

class StateBadgeStyle {
  final String text;
  final Color fg;
  final Color bg;

  const StateBadgeStyle({
    required this.text,
    required this.fg,
    required this.bg,
  });
}

StateBadgeStyle stateBadgeStyle(String state) {
  switch (state) {
    case 'inventoried': // nếu backend có trạng thái này
      return const StateBadgeStyle(
        text: 'Đã kiểm kê',
        fg: Color(0xFF2E7D32),
        bg: Color(0xFFC8E6C9),
      );

    case 'in_use':
      return const StateBadgeStyle(
        text: 'Đang sử dụng',
        fg: Color(0xFF2E7D32),
        bg: Color(0xFFE8F5E9),
      );

    case 'damaged':
      return const StateBadgeStyle(
        text: 'Hỏng',
        fg: Color(0xFFF57F17),
        bg: Color(0xFFFFF9C4),
      );

    case 'excess':
      return const StateBadgeStyle(
        text: 'Thừa',
        fg: Color(0xFF7B1FA2),
        bg: Color(0xFFF3E5F5),
      );

    case 'lost':
      return const StateBadgeStyle(
        text: 'Thất thoát',
        fg: Color(0xFFD32F2F),
        bg: Color(0xFFFFCDD2),
      );

    case 'not_found':
      return const StateBadgeStyle(
        text: 'Chưa tìm thấy',
        fg: Color(0xFF1976D2),
        bg: Color(0xFFE3F2FD),
      );

    case 'not_inventoried':
      return const StateBadgeStyle(
        text: 'Chưa kiểm kê',
        fg: Color(0xFFEF6C00),
        bg: Color(0xFFFFF3E0),
      );

    default:
      return StateBadgeStyle(
        text: state,
        fg: const Color(0xFF616161),
        bg: const Color(0xFFF5F5F5),
      );
  }
}
Widget stateBadge(String state) {
  final s = stateBadgeStyle(state);

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: s.bg,
      borderRadius: BorderRadius.circular(6), // giống hình
    ),
    child: Text(
      s.text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: s.fg,
      ),
    ),
  );
}