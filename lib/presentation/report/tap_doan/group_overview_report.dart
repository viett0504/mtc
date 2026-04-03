import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/presentation/report/tap_doan/group_overview_controller.dart';
import 'package:base_getx/presentation/report/tap_doan/widget/revenue_data_table.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/month_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'widget/completion_rate_chart.dart';
import 'widget/revenue_chart_section.dart';
import 'widget/revenue_overview.dart';

class RevenueDataRowModel {
  final String block;
  final String facility;
  final int actualRevenue;
  final int targetRevenue;
  final int completionRate;

  RevenueDataRowModel({
    required this.block,
    required this.facility,
    required this.actualRevenue,
    required this.targetRevenue,
    required this.completionRate,
  });
}

class Groupoverviewreport extends GetView<GroupOverviewController> {
  const Groupoverviewreport({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(GroupOverviewController());

    final List<RevenueDataRowModel> sampleData = [
      RevenueDataRowModel(
          block: 'Vinfast trạm sạc',
          facility: 'Vinfast B2B',
          actualRevenue: 14769545,
          targetRevenue: 7915300000,
          completionRate: 0),
      RevenueDataRowModel(
          block: 'Vinfast Shr',
          facility: 'Vinfast Cẩm Phả',
          actualRevenue: 18018360184,
          targetRevenue: 34445000000,
          completionRate: 52),
      RevenueDataRowModel(
          block: 'Vinfast Shr',
          facility: 'Vinfast Hạ Long',
          actualRevenue: 47118198407,
          targetRevenue: 48700000000,
          completionRate: 97),
      RevenueDataRowModel(
          block: 'Vinfast Shr',
          facility: 'Vinfast Long Biên',
          actualRevenue: 73541116240,
          targetRevenue: 73387000000,
          completionRate: 100),
      RevenueDataRowModel(
          block: 'Vinfast Shr',
          facility: 'Vinfast Ocean Park',
          actualRevenue: 31516116240,
          targetRevenue: 70261000000,
          completionRate: 45),
      RevenueDataRowModel(
          block: 'Vinfast Shr',
          facility: 'Vinfast Smart City',
          actualRevenue: 36574581395,
          targetRevenue: 72388000000,
          completionRate: 51),
      RevenueDataRowModel(
          block: 'Vinfast Shr',
          facility: 'Vinfast Vĩnh Phúc',
          actualRevenue: 60943558023,
          targetRevenue: 73855000000,
          completionRate: 83),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: const CustomAppBar(
        'Báo cáo',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTimePicker(),
            const SizedBox(height: 24),
            _buildChartSection(controller),
            const SizedBox(height: 24),
            RevenueDataTable(data: sampleData),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thời gian',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: InkWell(
            onTap: () {
              Get.bottomSheet(
                Container(
                  height: 350,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: MonthPicker(
                    initDateTime: controller.selectedDate.value,
                    onMonthChange: (newDate) {
                      controller.onDateChange(newDate);
                    },
                  ),
                ),
              );
            },
            child: Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('MM/yyyy').format(controller.selectedDate.value),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const Icon(Icons.calendar_month, color: Color(0xFF8d2929)),
                  ],
                )),
          ),
        ),
      ],
    );
  }

  Widget _buildChartSection(GroupOverviewController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() => Text(
                      controller.viewTitles[controller.currentViewIndex.value],
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    )),
                IconButton(
                  onPressed: () => controller.toggleView(),
                  icon: Assets.images.icons.tapdoan.svg(
                    width: 28,
                    height: 28,
                  ),
                ),
              ],
            ),
          ),
          const Divider(thickness: 1, height: 1, color: Color(0xFFE0E0E0)),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Obx(() {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: _buildCurrentView(controller.currentViewIndex.value),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentView(int index) {
    switch (index) {
      case 1:
        return const RevenueChartSection();
      case 2:
        return const CompletionRateChart();
      case 0:
      default:
        return const RevenueOverviewSection();
    }
  }
}
