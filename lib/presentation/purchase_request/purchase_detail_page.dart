/// Main file: request_detail_page.dart
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/info_row_widget.dart';
import 'package:base_getx/presentation/purchase_request/widget/detail_widget/approval_time_line.dart';
import 'package:base_getx/presentation/purchase_request/widget/detail_widget/label_and_box.dart';
import 'package:base_getx/presentation/purchase_request/widget/detail_widget/product_item.dart';
import 'package:base_getx/presentation/purchase_request/widget/detail_widget/request_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/core/models/purchase/purchase_request_list_model.dart';
import 'package:base_getx/presentation/purchase_request/purchase_detail_controller.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';

class RequestDetailPage extends StatefulWidget {
  final PurchaseRequestModel model;
  final bool? isMyRequest;

  const RequestDetailPage({super.key, required this.model, this.isMyRequest});

  @override
  State<RequestDetailPage> createState() => _RequestDetailPageState();
}

class _RequestDetailPageState extends State<RequestDetailPage> {
  late PurchaseDetailController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PurchaseDetailController()..getDetailPurchase(widget.model.id ?? 0);
    _controller.getExternalCode();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar('Chi tiết đề xuất tài sản'),
      bottomNavigationBar: Obx(() => _buildBottomButtons()),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final detail = _controller.detailModel.value;
        if (detail == null) {
          return const Center(child: Text('Không có dữ liệu'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Thông tin chung', style: TextStyles.text14.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  RequestHeader(title: detail.name, status: _controller.mapStatus(detail.requestStatus ?? '')),
                  InfoRow(label: 'Mã đề xuất', value: detail.proposalCode ?? '---'),
                  InfoRow(label: 'Mức độ ưu tiên', value: detail.priority ?? '---'),
                  InfoRow(
                    label: 'Người duyệt',
                    value: (detail.approvers ?? [])
                        .map((e) => e.user?.name ?? '')
                        .where((e) => e.isNotEmpty)
                        .join(',')
                        .trim(),
                  ),
                  InfoRow(label: 'Phòng ban yêu cầu', value: detail.department?.name ?? '---'),
                  InfoRow(label: 'Đơn vị yêu cầu', value: detail.donViYeuCau?.name ?? '---'),
                  InfoRow(label: 'Đơn vị nhận hàng', value: detail.donViNhan?.name ?? '---'),
                  InfoRow(label: 'Người nhận', value: detail.receiver?.name ?? '---'),
                  InfoRow(label: 'SĐT Người nhận', value: detail.receiverPhone ?? '---'),
                  InfoRow(label: 'Danh mục', value: detail.categoryId?.name ?? '---'),
                  // InfoRow(
                  //     label: 'SĐT Người nhận', value: detail.receiver?.name ?? '---'),
                  InfoRow(
                    label: 'Mục đích đề xuất',
                    value: detail.purposeNote ?? detail.purpose ?? '---',
                  ),
                  InfoRow(
                    label: 'Ngày dự kiến nhận hàng',
                    value: detail.expectedPickupDate ?? '---',
                  ),
                  InfoRow(
                    label: 'Ngày được xác nhận',
                    value: detail.dateConfirmed ?? '---',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Danh sách sản phẩm', style: TextStyles.text14.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...(detail.equipmentProposals ?? []).map((e) => ProductItem(
                  name: e.equipmentCategoryName,
                  quantity: '${e.equipmentQty?.toInt() ?? 0} ${e.equipmentUom?.name ?? ''}',
                  description: e.description,
                )),
            const SizedBox(height: 12),
            LabelAndBox(
              label: 'Lý do',
              value: detail.purposeNote ?? '---',
              color: Colors.white,
            ),
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ApprovalTimeline(messages: detail.messages ?? [], controller: _controller),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildBottomButtons() {
    final status = _controller.detailModel.value?.requestStatus;

    if (status == 'new' || status == 'pending') {
      if (_controller.enableButton.value) {
        return const SizedBox.shrink();
      }
      return Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black12, offset: Offset(0, -2), blurRadius: 6),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: ButtonWidget(
                title: (widget.isMyRequest ?? true) ? 'Hủy phiếu' : 'Từ chối',
                isActive: false,
                onPress: () {
                  CustomDialog.showInputDialog(
                    context,
                    title: 'Lý do huỷ',
                    hint: 'Nhập lý do huỷ',
                    canEmpty: false,
                    negativeAction: () => Navigator.pop(context),
                    positiveAction: (reason) async {
                      (widget.isMyRequest ?? true)
                          ? _controller.cancelRequestPurchase(widget.model.id ?? 0, reason)
                          : _controller.rejectRequestPurchase(widget.model.id ?? 0, reason);
                    },
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            if (!(widget.isMyRequest ?? true))
              Expanded(
                child: ButtonWidget(
                  title: 'Duyệt',
                  isActive: true,
                  onPress: _controller.approveRequestPurchase,
                ),
              ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
