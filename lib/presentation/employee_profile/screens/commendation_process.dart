import 'dart:convert';
import 'dart:math';

import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/commom_table.dart';
import 'package:base_getx/presentation/employee_profile/_mocks/field_mocks.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:base_getx/presentation/employee_profile/employee_profile.dart';
import 'package:base_getx/presentation/employee_profile/screens/violation_reward_detail.dart';
import 'package:base_getx/presentation/employee_profile/widget/commom_table.dart';
import 'package:base_getx/presentation/organization/widgets/appBarWithHomeIcon.dart';
import 'package:base_getx/presentation/profile/controller.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:face_checkin_library/widget/app_bar.dart';
import 'package:base_getx/presentation/employee_profile/widget/header.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
class CommendationProcess extends StatefulWidget {
  CommendationProcess({super.key});

  @override
  State<CommendationProcess> createState() => _CommendationProcessState();
}

class _CommendationProcessState extends State<CommendationProcess> {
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
    _proController.getRewards(employeeId);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: const AppBarWithHomeIcon(
          "Lịch sử khen thưởng",
          backgroundColor: AppColors.primary,
          borderRadius: BorderRadius.zero,
        ),
      body: Obx(() {
        return Column(
          children: [
            HeaderAppbar(controller: _proController, employeeId: employeeId),
            if (_proController.reward.isEmpty)
              const Expanded(
                child: Center(
                  child: Text('Không có lịch sử khen thưởng nào'),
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
                  child: TableCommendation(),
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

class TableCommendation extends StatelessWidget {
  TableCommendation({super.key});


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

      return LayoutBuilder(
        builder: (context, constraints) {
          const double dateColW = 130;

          return Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            columnWidths: const {
              0: FixedColumnWidth(dateColW),
              1: FlexColumnWidth(),
            },

            children: [
              // Header
              const TableRow(
                children: [
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text("Ngày khen thưởng",
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text("Nội dung khen thưởng",
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),

              // Rows
              ...c.reward.map((e) {
                final id = e.id;
                return TableRow(
                  children: [
                    InkWell(
                      onTap: () {
                        if (id == null) return;
                        Get.toNamed(
                          Routes.violationRewardDetail,
                          arguments: {'id': id, 'type': 'reward'},
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(e.rewardDate ?? ''),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        if (id == null) return;
                        Get.toNamed(
                          Routes.violationRewardDetail,
                          arguments: {'id': id, 'type': 'reward'},
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          e.rewardDescription ?? '',
                          softWrap: true,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          );
        },
      );
    });
  }

}