// lib/widgets/asset_line_chart.dart

import 'package:base_getx/presentation/asset_management/asset_dashboard/controllers/dashboard_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/date_range_selector.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/month_year_range_result.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/quarterly_revenue_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssetLineChart extends StatelessWidget {
  final String centerText;

  const AssetLineChart({
    super.key,
    required this.centerText,
  });

  void _handleCalendarTap(BuildContext context) async {
    final controller = Get.find<AssetDashboardController>();

    final result = await CustomMonthYearRangePicker.showMonthYearRangePickerDialog(
      context,
      title: 'Chọn 3 tháng liên tiếp', // Cập nhật title
      initialStartMonth: controller.startDateTime.value,
      initialEndMonth: controller.endDateTime.value,
      firstMonth: DateTime(2000, 1),
      lastMonth: DateTime(2200, 12),
      haveCancelBtn: true,
    );

    if (result != null) {
      controller.updateDateRange(
        result.startMonth,
        result.endMonth,
      );
      // Gọi API để load data mới
      await controller.refreshApprovalRequestData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetDashboardController>();
    return Column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Thời gian",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => DateRangeSelector(
                startDate: controller.startDate.value,
                endDate: controller.endDate.value,
                onCalendarTap: () => _handleCalendarTap(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text(
                centerText,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1B2B2).withValues(alpha: .6),
                  border: Border.all(
                    color: const Color(0xFFF8C4C4), // màu viền
                    width: 1, // độ dày viền
                  ),
                  borderRadius: BorderRadius.circular(8), // bo góc
                ),
                child: Text(
                  '${controller.approvalRequestSummary.value!.totalAllMonths}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8D2929),
                  ),
                ),
              ),
            ],
          ),
        ),
        Obx(
          () {
            if (controller.isApprovalSummaryLoading.value) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(32),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final chartData = controller.approvalRequestSummary.value;
            if (chartData == null) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(32),
                child: const Center(
                  child: Text('Không có dữ liệu'),
                ),
              );
            }

            return QuarterlyRevenueChart(
              chartData: chartData,
            );
          },
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}
