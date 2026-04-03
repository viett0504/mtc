import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/employee_profile/_mocks/field_mocks.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:base_getx/presentation/employee_profile/widget/commom_table.dart';
import 'package:base_getx/presentation/employee_profile/widget/reward_discipline_card.dart';
import 'package:base_getx/presentation/organization/widgets/appBarWithHomeIcon.dart';
import 'package:base_getx/presentation/employee_profile/widget/header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SummaryInformation extends StatefulWidget {
  const SummaryInformation({super.key});
  @override
  State<SummaryInformation> createState() => _SummaryInformationState();
}

class _SummaryInformationState extends State<SummaryInformation> {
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
    _proController.getUserReport(employeeId);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const AppBarWithHomeIcon(
        "Báo cáo tổng hợp",
        backgroundColor: AppColors.primary,
        borderRadius: BorderRadius.zero,
      ),
      body: SingleChildScrollView(
          child: Obx(() {
            return Column(
              children: [
                HeaderAppbar(controller: _proController, employeeId: employeeId, ),
                CommonTableSimple(data: FieldMocks.work(_proController.report.value), title: 'Thông tin công việc',),
                RewardDisciplineTable(title:"Khen thưởng và kỉ luật ",report: _proController.report.value),
                // if(_proController.userRepository.roleGroupViewPayroll)
                CommonTableSimple(data: FieldMocks.salary(_proController.report.value), title: 'Thu nhập ',),
                CommonTableSimple(data: FieldMocks.conclusion(_proController.report.value), title: 'Đánh giá năng lực nhân viên',),
              ],
            );
          })
      ),
    );
  }
}
