import 'dart:convert';

import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/commom_table.dart';
import 'package:base_getx/presentation/employee_profile/_mocks/field_mocks.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:base_getx/presentation/employee_profile/widget/commom_table.dart';
import 'package:base_getx/presentation/organization/widgets/appBarWithHomeIcon.dart';
import 'package:base_getx/presentation/profile/controller.dart';
import 'package:face_checkin_library/widget/app_bar.dart';
import 'package:base_getx/presentation/employee_profile/widget/header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExtractionProfile extends StatefulWidget {
  ExtractionProfile({super.key});

  @override
  State<ExtractionProfile> createState() => _ExtractionProfileState();
}

class _ExtractionProfileState extends State<ExtractionProfile> {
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
    _proController.getExtractProfile(employeeId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const AppBarWithHomeIcon(
        "Lý lịch trích xuất",
        backgroundColor: AppColors.primary,
        borderRadius: BorderRadius.zero,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            HeaderAppbar(
              controller: _proController,
              employeeId: employeeId,
            ),
            Obx(() =>
                CommonTableSimple(
                  data: FieldMocks.extract(_proController.extractProfile.value),
                ),
            )
          ],
        ),
      ),
    );
  }
}
