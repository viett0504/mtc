import 'dart:convert';

import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/commom_table.dart';
import 'package:base_getx/presentation/employee_profile/_mocks/field_mocks.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:base_getx/presentation/employee_profile/screens/work_efficiency.dart';
import 'package:base_getx/presentation/employee_profile/widget/commom_table.dart';
import 'package:base_getx/presentation/employee_profile/widget/competency_item.dart';
import 'package:base_getx/presentation/employee_profile/widget/reward_discipline_card.dart';
import 'package:base_getx/presentation/organization/widgets/appBarWithHomeIcon.dart';
import 'package:base_getx/presentation/profile/controller.dart';
import 'package:face_checkin_library/widget/app_bar.dart';
import 'package:base_getx/presentation/employee_profile/widget/header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
class WorkEfficiencyDetail extends StatefulWidget {
  const WorkEfficiencyDetail({super.key});

  @override
  State<WorkEfficiencyDetail> createState() => _WorkEfficiencyDetailState();
}

class _WorkEfficiencyDetailState extends State<WorkEfficiencyDetail> {
  final _proController = Get.find<EmployeeProfileController>();

  @override
  void initState() {
    super.initState();
    late int assessmentId = Get.arguments as int;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if(assessmentId > 0) {
        _proController.getAssessmentDetail(assessmentId);
      }
    });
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
    body: SingleChildScrollView(
      child: Column(
        children: [
          HeaderAppbar(controller: _proController, employeeId: 0),
          Obx(() {
            if (_proController.isLoading.value) return const Center(child: CircularProgressIndicator());
            if (_proController.error.value != null) return Center(child: Text('Lỗi: ${_proController.error.value}'));

            final detail = _proController.assessmentDetail.value;
            if (detail == null) return const Center(child: Text('--'));

            final items = (detail.lineIds ?? [])
                .map((e) => CompetencyItem(
              title: e.criteriaGroup,
              content: e.content,
              achieved: e.actualPerf,
              evidence: e.evidence,
              score: e.score,
              managerComment: e.managerComment, // Nhận xét quản lý
            ))
                .toList();

            return Column(
              children: [
                CommonTableSimple(
                  data: FieldMocks.workEfficiencyDetail(detail),
                  title: 'Thông tin đánh giá',
                ),
                CompetencyDetailCard(items: items,)
              ],
            );
          }),
        ],
      ),
    )
    );
  }
}

