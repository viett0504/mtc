import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/presentation/parent_organization/controllers.dart';
import 'package:base_getx/presentation/parent_organization/widgets/tree_widget.dart';
import 'package:flutter/material.dart';

class EmployeeTreeScreen extends StatelessWidget {
  final GraphData employeeData;
  final Function(int employeeId, int totalChilds, bool hasChildren, String childName)? onEmployeeTap;
  final ParentOrganizationController controller;
  final ScrollController scrollController;

  const EmployeeTreeScreen({
    super.key,
    required this.employeeData,
    this.onEmployeeTap,
    required this.controller,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        EmployeeTreeView(
          controller: controller,
          employee: employeeData,
          onEmployeeTap: onEmployeeTap,
        ),
      ],
    );
  }
}
