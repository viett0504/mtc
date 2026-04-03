import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/proposed_shift/proposed_shift_detail_model.dart';
import 'package:base_getx/presentation/change_shifts/change_shifts_controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ChangeShiftsDetailPage extends StatefulWidget {
  final int shiftId;

  const ChangeShiftsDetailPage({super.key, required this.shiftId});

  @override
  State<ChangeShiftsDetailPage> createState() => _ChangeShiftsDetailPageState();
}

class _ChangeShiftsDetailPageState extends State<ChangeShiftsDetailPage> {
  final controller = ChangeShiftsController.call;
  late final String userIs;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    userIs = args['userIs'] as String;

    controller.getProposedShiftDetail(widget.shiftId);
  }

  @override
  void dispose() {
    controller.clearDetail();
    super.dispose();
  }

  Widget _buildManagerActionButtons() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                CustomDialog.showInputDialog(
                  context,
                  title: 'Lý do từ chối',
                  hint: 'Nhập lý do từ chối',
                  canEmpty: false,
                  negativeAction: () => Get.back(),
                  positiveAction: (reason) {
                    controller.refuseShift(widget.shiftId, reason);
                    Get.back();
                  },
                );
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.primary),
              ),
              child: const Text('Từ chối'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton(
              onPressed: () {
                controller.approveShift(widget.shiftId);
              },
              child: const Text('Duyệt'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: OutlinedButton(
        onPressed: () {
          CustomDialog.showAlertDialog(
            context,
            title: "Xác nhận xóa",
            content: "Bạn có chắc chắn muốn xóa đơn này không?",
            positiveText: "Xóa",
            negativeText: "Hủy",
            positiveAction: () {
              // Get.back()
              // Get.back();
              controller.deleteShift(widget.shiftId);
            },
            negativeAction: () => Get.back(),
            stylePositive: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          );
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.0),
          ),
          minimumSize: const Size(double.infinity, 50),
        ),
        child: const Text(
          'Xóa đơn',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String? status) {
    Color backgroundColor;
    Color textColor;
    switch (status) {
      case 'Hoàn thành':
        backgroundColor = const Color(0xFFb0e799);
        textColor = const Color(0xFF38761d);
        break;
      case 'Đã chấp thuận':
      case 'Đã phê duyệt':
        backgroundColor = const Color(0xFFb0e799);
        textColor = const Color(0xFF38761d);
        break;
      case 'Chờ duyệt':
        backgroundColor = const Color(0xFFf1d891);
        textColor = const Color(0xFFdea500);
        break;
      case 'Bị từ chối':
        backgroundColor = const Color(0xFFFEEBEE);
        textColor = const Color(0xFFD32F2F);
        break;
      default:
        backgroundColor = const Color(0xFFb0e799);
        textColor = const Color(0xFF38761d);
        break;
    }

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          status ?? '--',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget buildInfoRow({
    required String title,
    String? value,
    Widget? valueWidget,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.normal,
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 3,
            child: valueWidget ??
                Text(
                  value ?? '--',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.black,
                  ),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonBox(String? reason) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lý do',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            (reason?.trim().isNotEmpty ?? false) ? reason! : 'Không có lý do',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProposerBox(String? proposerName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Người đề nghị',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            proposerName ?? '--',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApproversBox(List<Approver> approvers) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Phê duyệt',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          if (approvers.isNotEmpty)
            ...approvers.map(
              (approver) => Text(
                approver.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            )
          else
            const Text(
              'Chưa có thông tin',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildShiftInfoCard({
    required String title,
    required String? shiftName,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              shiftName ?? '--',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '--';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        'Chi tiết đề nghị đổi ca',
      ),
      bottomNavigationBar: Obx(() {
        final detail = controller.shiftDetail;
        if (detail == null) {
          return const SizedBox.shrink();
        }

        final bool isPending = detail.state?.key == 'confirm';
        final bool canDelete = userIs == 'employee' && (detail.state?.key == 'draft' || detail.state?.key == 'confirm');
        final bool canManage = userIs == 'manager' && isPending;

        if (canManage) {
          return _buildManagerActionButtons();
        }
        if (canDelete) {
          return _buildDeleteButton();
        }
        return const SizedBox.shrink();
      }),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final detail = controller.shiftDetail;
          if (detail == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildInfoRow(
                title: 'Người yêu cầu',
                value: detail.userRequest?.name,
              ),
              const SizedBox(height: 5),
              buildInfoRow(
                title: 'Loại yêu cầu',
                value: detail.slotChangeId?.value,
              ),
              const SizedBox(height: 5),
              buildInfoRow(
                title: 'Ngày yêu cầu',
                value: _formatDate(detail.dateRequest),
              ),
              const SizedBox(height: 5),
              buildInfoRow(
                title: 'Trạng thái',
                valueWidget: _buildStatusChip(detail.state?.value),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildShiftInfoCard(
                    title: 'Ngày xin đổi ca',
                    shiftName: _formatDate(detail.date),
                  ),
                  const SizedBox(width: 10),
                  _buildShiftInfoCard(
                    title: 'Ca làm ban đầu',
                    shiftName: detail.templateChange?.name,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              buildInfoRow(
                title: 'Người đổi ca',
                value: detail.userChange?.name,
              ),
              const SizedBox(height: 5),
              buildInfoRow(
                title: 'Ngày xin đề xuất đổi ca',
                value: _formatDate(detail.dateChange),
              ),
              const SizedBox(height: 5),
              buildInfoRow(
                title: 'Ca làm đề xuất',
                value: detail.template?.name,
              ),
              const SizedBox(height: 16),
              _buildReasonBox(detail.reason),
              const SizedBox(height: 16),
              _buildProposerBox(detail.userChange?.name),
              const SizedBox(height: 16),
              _buildApproversBox(detail.approver),
            ],
          );
        }),
      ),
    );
  }
}
