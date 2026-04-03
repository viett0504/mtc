import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/leave_request/controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

class LeaveRequestSummary extends StatelessWidget {
  final LeaveRequestController controller;

  const LeaveRequestSummary({super.key, required this.controller});

  // Labels
  static const String _kLabelLeaveUsed = 'Đã dùng';
  static const String _kLabelRemainingLeave = 'Còn lại';
  static const String _kLabelUsedCompensation = 'Bù đã dùng';
  static const String _kLabelRemainingCompensation = 'Bù còn lại';

  String get _labelAllocatedLastYear => 'Phép ${DateTime.now().year - 1}';
  String get _labelAllocatedCurrentYear => 'Phép ${DateTime.now().year}';
  String get _labelCompensationLastYear => 'Bù ${DateTime.now().year - 1}';
  String get _labelCompensationCurrentYear => 'Bù ${DateTime.now().year}';
  String get _noteCurrentYear => '*Thống kê phép và bù năm ${DateTime.now().year - 1}-${DateTime.now().year}';

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final listSummary = [
        {
          'label': _labelAllocatedLastYear,
          'value': controller.lb.value.sumAllocationLastYear?.toStringAsFixed(3) ?? '0', //Phép cấp năm 2025
          'color': const Color(0xFF2196F3),
        },
        {
          'label': _labelAllocatedCurrentYear,
          'value': controller.lb.value.sumAllocation?.toStringAsFixed(3) ?? '0', //Phép cấp năm 2026
          'color': const Color(0xFF2196F3),
        },
        {
          'label': _kLabelLeaveUsed,
          'value': controller.lb.value.sumLeave?.toStringAsFixed(3) ?? '0', //Đã dùng
          'color': const Color(0xFFFF9800),
        },
        {
          'label': _kLabelRemainingLeave,
          'value': controller.lb.value.currentExist?.toStringAsFixed(3) ?? '0', //Còn lại
          'color': const Color(0xFF4CAF50),
        },
        {
          'label': _labelCompensationLastYear,
          'value': controller.lb.value.sumPriorCompensationLastYear?.toStringAsFixed(3) ?? '0', //Bù năm 2025
          'color': const Color(0xFF9C27B0),
        },
        {
          'label': _labelCompensationCurrentYear,
          'value': controller.lb.value.totalCompensationDays?.toStringAsFixed(3) ?? '0', //Bù năm 2026
          'color': const Color(0xFF9C27B0),
        },
        {
          'label': _kLabelUsedCompensation,
          'value': controller.lb.value.usedCompensationDays?.toStringAsFixed(3) ?? '0', //Bù đã dùng
          'color': const Color(0xFFFF9800),
        },
        {
          'label': _kLabelRemainingCompensation,
          'value': controller.lb.value.remainingCompensationDays?.toStringAsFixed(3) ?? '0', //Bù còn lại
          'color': const Color(0xFF4CAF50),
        },
      ];

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AlignedGridView.count(
              padding: const EdgeInsets.all(0),
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              crossAxisCount: 4,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              itemCount: listSummary.length,
              itemBuilder: (context, index) {
                final item = listSummary[index];
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.border,
                      width: 0.5,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item['label'] as String,
                        style: TextStyles.caption.copyWith(
                          fontSize: 10,
                          color: const Color(0xFF666666),
                          height: 1.2,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['value'] as String,
                        style: TextStyles.bodyText.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: item['color'] as Color,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 12,
                  color: Color(0xFF999999),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _noteCurrentYear,
                    style: TextStyles.caption.copyWith(
                      fontStyle: FontStyle.italic,
                      color: const Color(0xFF999999),
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
