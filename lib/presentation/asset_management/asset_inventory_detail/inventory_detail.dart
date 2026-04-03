import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/controller/inventory_detail_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/utils/asset_inventory_sheet_detail.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/widgets/column_detail_card.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/widgets/head_row_detail_card.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/widgets/row_detail_card.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/widgets/status_row_card.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/widgets/timeline_card.dart';
import 'package:base_getx/presentation/asset_management/widgets/status_chip_widget.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InventoryDetail extends StatefulWidget {
  const InventoryDetail({super.key});

  @override
  State<InventoryDetail> createState() => _InventoryDetailState();
}

class _InventoryDetailState extends State<InventoryDetail> {
  late InventoryDetailController controller;

  @override
  void initState() {
    super.initState();
    controller = InventoryDetailController();
    if (Get.isRegistered<InventoryDetailController>()) {
      Get.replace(controller);
    } else {
      Get.put(controller);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: const CustomAppBar('Chi tiết phiếu kiểm kê'),
      body: Obx(() {
        // Loading state
        if (controller.isLoading.value && controller.inventoryDetail.value == null) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Error state
        if (controller.errorMessage.value.isNotEmpty && controller.inventoryDetail.value == null) {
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

        // No data state
        final detail = controller.inventoryDetail.value;
        final state = detail?.state.toString();

        if (detail == null) {
          return Center(
            child: Text('Không tìm thấy phiếu #${controller.inventoryId}'),
          );
        } // Main content
        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.refreshData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Tên phiếu
                        HeadRowDetailCard(
                          title: 'Tên phiếu',
                          value: detail.name,
                        ),
                        const SizedBox(height: 6),

                        // Đơn vị kiểm kê (hardcoded vì API không trả về)
                        const RowDetailCard(
                          title: 'Đơn vị kiểm kê',
                          value: 'My Thịnh Cường',
                        ),
                        const SizedBox(height: 6),

                        // Loại kiểm kê
                        RowDetailCard(
                          title: 'Loại kiểm kê',
                          value: detail.inventoryTypeId?.name ?? "",
                        ),
                        const SizedBox(height: 6),

                        // Ngày bắt đầu và kết thúc
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 5,
                              child: ColumnDetailCard(
                                title: "Ngày bắt đầu",
                                value: detail.formattedStartDate,
                              ),
                            ),
                            Expanded(
                              flex: 5,
                              child: ColumnDetailCard(
                                title: "Ngày kết thúc",
                                value: detail.formattedEndDate,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Người lập kế hoạch
                        RowDetailCard(
                          title: 'Người lập kế hoạch',
                          value: detail.userId?.name ?? 'Người lập kế hoạch không xác định',
                        ),
                        const SizedBox(height: 6),

                        // Người tạo
                        RowDetailCard(
                          title: 'Ngày tạo',
                          value: detail.formattedCreateDate,
                        ),
                        const SizedBox(height: 6),

                        // Phương pháp kiểm kê
                        RowDetailCard(
                          title: 'Phương pháp kiểm kê',
                          value: detail.inventoryMethodLabel ?? "",
                        ),
                        const SizedBox(height: 6),

                        if(state != 'in_progress')
                        InkWell(
                          onTap: (){
                            Get.toNamed(
                              Routes.assetInventoryDetailList,
                              arguments: {'inventoryId': detail.id},
                            );
                          },
                          child: Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Danh sách tài sản kiểm kê",
                                    style: TextStyles.bodyText.copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF616161),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    size: 22,
                                    color: Colors.black54,
                                  ),
                                ],
                              ),
                            ),
                          )
                        ),
                        // Người phê duyệt (nếu có)
                        if (detail.approveUserId != null) ...[
                          RowDetailCard(
                            title: 'Người phê duyệt',
                            value: detail.approveUserId!.name ?? '',
                          ),
                          const SizedBox(height: 6),
                        ],

                        // Ngày phê duyệt (nếu có)
                        if (detail.formattedApproveDate != null) ...[
                          RowDetailCard(
                            title: 'Ngày phê duyệt',
                            value: detail.formattedApproveDate!,
                          ),
                          const SizedBox(height: 6),
                        ],
                        const SizedBox(height: 6),

                        // Trạng thái
                        StatusRowCard(
                          title: 'Trạng thái',
                          chipData: StatusChipHelper.get(detail.state),
                        ),
                        const SizedBox(height: 16),
                        if (detail.messages.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Lịch sử',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A1A1A),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: detail.messages.length,
                                  itemBuilder: (context, index) {
                                    final message = detail.messages[index];
                                    final isFirst = index == 0;
                                    final isLast = index == detail.messages.length - 1;
                                    return TimelineCard(
                                      body: message.cleanBody,
                                      authorName: message.authorId.name,
                                      subtypeName: message.subtypeId.name,
                                      formattedDate: message.formattedDate,
                                      isFirst: isFirst,
                                      isLast: isLast,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Button
            _buildBottomButton(detail)
          ],
        );
      }),
    );

  }
  Widget _buildBottomButton(dynamic detail) {
    final state = detail.state?.toString();

    final bool isDirector = detail.directorId == true ||
        detail.directorId == 1 ||
        detail.directorId?.toString().toLowerCase() == 'true';

    if (state == 'in_progress') {
      return Container(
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
          child: Row(
            children: [
              Expanded(
                child: ButtonWidget(
                  title: 'Gửi duyệt',
                  isActive: false,
                  onPress: () async {
                    await controller.submitAssetInventory(detail.id);
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ButtonWidget(
                  title: 'Kiểm kê',
                  isActive: true,
                  onPress: () {
                    Get.toNamed(
                      Routes.assetInventoryListLineScreen,
                      arguments: {'inventoryId': detail.id},
                    );
                    controller.updateValue(detail.id);
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state == 'submitted' && isDirector) {
      return Obx(() => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              offset: Offset(0, -2),
              blurRadius: 6,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: ButtonWidget(
                  title: 'Từ chối',
                  isActive: false,
                  onPress: () {
                    CustomDialog.showInputDialog(
                      context,
                      title: 'Lý do huỷ',
                      hint: 'Nhập lý do huỷ',
                      canEmpty: false,
                      negativeAction: () => Navigator.pop(context),
                      positiveAction: (reason) async {
                        await controller.rejectAssetInventory(detail.id, reason);
                        await Future.delayed(const Duration(milliseconds: 500));
                      },
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ButtonWidget(
                  title: 'Duyệt',
                  isActive: true,
                  onPress: controller.isApproving.value
                      ? null
                      : () async {
                    await controller.approveAssetInventory(detail.id);
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                ),
              ),
            ],
          ),
        ),
      ));
    }

    return const SizedBox();
  }

}

