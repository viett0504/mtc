import 'dart:convert';

import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/employee_profile/_mocks/field_mocks.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:base_getx/presentation/employee_profile/widget/commom_table.dart';
import 'package:base_getx/presentation/organization/widgets/appBarWithHomeIcon.dart';
import 'package:base_getx/presentation/employee_profile/widget/header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

const double _iconSize = 24;

class WorkHistory extends StatefulWidget {
  WorkHistory({super.key});

  @override
  State<WorkHistory> createState() => _WorkHistoryState();
}

class _WorkHistoryState extends State<WorkHistory> {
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
    _proController.getWorkHistoryList(employeeId);
  }

  @override
  Widget build(BuildContext context) {
    final item = _proController.history;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const AppBarWithHomeIcon(
        "Lịch sử làm việc",
        backgroundColor: AppColors.primary,
        borderRadius: BorderRadius.zero,
      ),
      body: Column(
        children: [
          HeaderAppbar(
            controller: _proController,
            employeeId: employeeId,
          ),
          Expanded(
            child: Obx(() =>
                ListView.separated(
                  itemBuilder: (BuildContext context, int index) {
                    final list = item[index];
                    final company = (list.companyName ?? '').toString();
                    return Column(
                      children: [
                        _buildCompanyRow(company),
                        CommonTableSimple(data: FieldMocks.workHistory(list)),
                      ],
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return const SizedBox(
                      height: 10,
                    );
                  },
                  itemCount: item.length,
                ),
            )
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyRow(String conpanyName) {
    return Padding(
      padding: const EdgeInsets.only(left: 12.0, right: 12, top: 12, bottom: 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                child: SvgPicture.asset(
                  Assets.images.icons.icCompany.path,
                  width: _iconSize,
                  height: _iconSize,
                ),
              ),
              const SizedBox(
                width: 12,
              ),
              Expanded(
                child: Text(
                  conpanyName,
                  style: TextStyles.text14,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
