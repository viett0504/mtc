import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/employee_profile/_mocks/field_mocks.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:base_getx/presentation/employee_profile/widget/header.dart';
import 'package:base_getx/presentation/organization/widgets/appBarWithHomeIcon.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DailySalary extends StatefulWidget {
  DailySalary({super.key});

  static const _pageBg = Color(0xFFF8FAFC);

  @override
  State<DailySalary> createState() => _DailySalaryState();
}

class _DailySalaryState extends State<DailySalary> {
  final _proController = Get.put(EmployeeProfileController());

  late final int employeeId;
  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    employeeId = (args is Map && args['employeeId'] != null)
        ? int.parse(args['employeeId'].toString())
        : 0;
    _proController.getUserInfo(employeeId);
    _proController.getPayslipToday(employeeId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DailySalary._pageBg,
      appBar: const AppBarWithHomeIcon(
        "Bảng lương theo ngày",
        backgroundColor: AppColors.primary,
        borderRadius: BorderRadius.zero,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            HeaderAppbar(controller: _proController, employeeId: employeeId),

            const SizedBox(height: 12),

            Obx(() =>
              _SectionCard(
                title: "Chu kỳ lương hiện tại",
                rows: FieldMocks.dailySalaryCycle(_proController.dailyWage.value),
              ),
            ),
            const SizedBox(height: 12),

            Obx(()=>
              _SectionCard(
                title: "Chi tiết thu nhập trên HĐLĐ",
                rows: FieldMocks.dailySalaryIncome(_proController.dailyWage.value),
                highlightKeys: const {
                  "Tổng tiền công tạm tính"
                },
              ),
            ),

            const SizedBox(height: 12),

            Obx(() =>
              _SectionCard(
                title: "Ngày công đi làm",
                rows: FieldMocks.dailySalaryWorkDays(_proController.dailyWage.value),
                highlightKeys: const {
                  "Số ngày đã làm việc",
                  "Số giờ đã làm việc",
                },
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.rows,
    this.highlightKeys = const {},
  });

  final String title;
  final List<Map<String, String>> rows;
  final Set<String> highlightKeys;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              title,
              style: TextStyles.text14.copyWith(color: const Color(0xFF0F172A)),
            ),
          ),
          const Divider(height: 1),

          // Rows
          ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: rows.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 16, endIndent: 16),
            itemBuilder: (context, index) {
              final item = rows[index];
              final keyText = item["key"] ?? "--";
              final valueText = item["value"] ?? "--";

              final isHighlight = highlightKeys.contains(keyText);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        keyText,
                        style: TextStyles.text14.copyWith(
                          color: isHighlight ? const Color(0xFFB91C1C) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      valueText,
                      textAlign: TextAlign.right,
                      style: TextStyles.text14.copyWith(
                        color: isHighlight ? const Color(0xFFB91C1C) : const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
