
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/commom_table.dart';
import 'package:base_getx/presentation/employee_profile/_mocks/field_mocks.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:base_getx/presentation/employee_profile/widget/commom_table.dart';
import 'package:base_getx/presentation/organization/widgets/appBarWithHomeIcon.dart';
import 'package:base_getx/presentation/profile/controller.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:face_checkin_library/widget/app_bar.dart';
import 'package:base_getx/presentation/employee_profile/widget/header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
class WorkEfficiency extends StatefulWidget {
  WorkEfficiency({super.key});

  @override
  State<WorkEfficiency> createState() => _WorkEfficiencyState();
}

class _WorkEfficiencyState extends State<WorkEfficiency> {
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
    _proController.getAssessments(employeeId);
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: const AppBarWithHomeIcon(
          "Quá trình đánh giá năng lực",
          backgroundColor: AppColors.primary,
          borderRadius: BorderRadius.zero,
        ),
      body: Obx(() {
        return Column(
          children: [
            HeaderAppbar(controller: _proController, employeeId: employeeId),
            if (_proController.assessments.isEmpty)
              const Expanded(
                child: Center(
                  child: Text('Không có quá trình đánh giá năng lực nào'),
                ),
              )
            else
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Container(
                      decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: WorkEfficiencyTable(),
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

class WorkEfficiencyTable extends StatelessWidget {
  WorkEfficiencyTable({super.key});
  final c = Get.find<EmployeeProfileController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              _row(
                isHeader: true,
                children: const [
                  _CellFlex(text: "Kỳ đánh giá", flex: 4, header: true),
                  _CellFlex(text: "Thời gian", flex: 3, header: true),
                  _CellFlex(text: "Tổng điểm", flex: 2, header: true, align: TextAlign.center),
                  _CellFlex(text: "Xếp loại", flex: 2, header: true, align: TextAlign.center),
                ],
              ),
              Divider(height: 1, thickness: 1, color: Colors.grey.shade200),

              // Rows
              ...List.generate(c.assessments.length, (i) {
                final e = c.assessments[i];
                final id = e.id;

                return Column(
                  children: [
                    _row(
                      zebra: i.isOdd,
                      onTap: () {
                        if (id == null) return;
                        Get.toNamed(Routes.workEfficiencyDetail, arguments: id);
                      },
                      children: [
                        _CellFlex(text: e.periodName ?? '', flex: 4),
                        _CellFlex(text: e.evaluationDate ?? '', flex: 3),
                        _CellFlex(text: e.totalScore?.toString() ?? '', flex: 2, align: TextAlign.center),
                        _CellFlex(text: e.finalRating ?? '', flex: 2, align: TextAlign.center),
                      ],
                    ),
                    if (i != c.assessments.length - 1)
                      Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
                  ],
                );
              }),
            ],
          ),
        ),
      );
    });
  }

  Widget _row({
    required List<Widget> children,
    VoidCallback? onTap,
    bool isHeader = false,
    bool zebra = false,
  }) {
    final bg = isHeader
        ? Colors.grey.shade50
        : (zebra ? const Color(0xFFF9FAFB) : Colors.white);

    return Stack(
      children: [
        Container(
          color: bg,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
        if (!isHeader && onTap != null)
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(onTap: onTap),
            ),
          ),
      ],
    );
  }
}

class _CellFlex extends StatelessWidget {
  const _CellFlex({
    required this.text,
    required this.flex,
    this.header = false,
    this.align = TextAlign.left,
  });

  final String text;
  final int flex;
  final bool header;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Text(
          text,
          textAlign: align,
          softWrap: true,
          maxLines: null,
          overflow: TextOverflow.visible,
          style: TextStyle(
            fontWeight: header ? FontWeight.w700 : FontWeight.w400,
            color: header ? const Color(0xFF111827) : const Color(0xFF1F2937),
          ),
        ),
      ),
    );
  }
}



