import 'package:base_getx/common/utils/formatter.dart';
import 'package:base_getx/common/widget/common_date_range_picker_widget.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/report/an_taxi/management_report_controller.dart';
import 'package:base_getx/presentation/report/an_taxi/widget/finance_overview_widget.dart';
import 'package:base_getx/presentation/report/an_taxi/widget/info_report_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ManagementReport extends StatefulWidget {
  const ManagementReport({super.key});

  @override
  State<ManagementReport> createState() => _ManagementReportState();
}

class _ManagementReportState extends State<ManagementReport> {
  final ManagementReportController controller = Get.put(ManagementReportController());
  // bool _showTip = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const CustomAppBar('Báo cáo quản trị - An Taxi'),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Loại báo cáo",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Obx(
                      () => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: controller.typeReport.value.getName(),
                            items: const [
                              'Realtime',
                              'Theo tháng',
                            ]
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                controller.typeReport.value = TypeReport.values.firstWhere(
                                  (element) => element.getName() == value,
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Obx(
                      () => controller.typeReport.value == TypeReport.day
                          ? CommonDateRangePicker(
                              initialStartDate: DateTime.now().subtract(const Duration(days: 7)),
                              initialEndDate: DateTime.now(),
                              onDateChanged: (start, end) {
                                controller.updateStartDate(start);
                                controller.updateEndDate(end);
                              },
                            )
                          : _buildSelectMonth(),
                    ),
                    const SizedBox(height: 12),
                    Obx(() {
                      if (controller.isInitStart.value) {
                        return const Center(
                          child: Text(
                            "Vui lòng chọn mốc thời gian!!!",
                            style: TextStyle(color: Colors.black),
                          ),
                        );
                      }
                      if (controller.isLoading.value) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 16),
                              Text(
                                controller.isShowTip.value
                                    ? 'Quá trình truy xuất dữ liệu có thể mất nhiều thời gian hơn do khối lượng dữ liệu lớn (~1 -> 2 phút). Vui lòng không thoát ứng dụng trong quá trình này!!'
                                    : 'Đang truy xuất dữ liệu....',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      } else if (controller.error.value != null) {
                        return Center(
                          child: Text(
                            controller.error.value!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        );
                      } else if (controller.reportData.value == null) {
                        return const Center(
                          child: Text('Không có dữ liệu báo cáo.'),
                        );
                      } else {
                        return Column(
                          children: [
                            FinanceOverviewWidget(
                              totalProfitBeforeTax: controller.totalProfitBeforeTax,
                              totalExpenses: controller.totalExpenses,
                              totalRevenue: controller.totalRevenue,
                            ),
                            const SizedBox(height: 12),
                            if (controller.detailItems.isNotEmpty)
                              ...controller.detailItems.map(
                                (item) => InfoReportWidget(
                                  title: item.name ?? '--',
                                  value: formatCurrency(item.nowValue),
                                  percentageChange: item.diff ?? 0.0,
                                  children: item.children,
                                ),
                              ),
                            if (controller.detailItems.isEmpty)
                              const Center(
                                child: Text(
                                  'Không có dữ liệu chi tiết báo cáo.',
                                ),
                              ),
                          ],
                        );
                      }
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectMonth() {
    return Column(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Tháng / Năm",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: InkWell(
            onTap: () async {
              final resultMonth = await CustomDialog.showMonthPickerDialog(
                context,
                initDateTime: controller.monthSelected.value,
              );
              if (resultMonth is DateTime) {
                controller.changeMontDate(selectedMonth: resultMonth);
              }
            },
            child: Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    controller.monthSelected.value != null
                        ? DateFormat('MM/yyyy').format(controller.monthSelected.value!)
                        : "mm/yyyy",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Icon(Icons.calendar_month, color: Color(0xFF8d2929)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
