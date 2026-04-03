import 'package:base_getx/presentation/work_report/widget/ItemWork.dart';
import 'package:base_getx/presentation/work_report/widget/topWork.dart';
import 'package:flutter/material.dart';

class WorkListScreen extends StatelessWidget {
  final bool showDetails;
  final bool showDropdown;

  const WorkListScreen({
    super.key,
    this.showDetails = false,
    this.showDropdown = true,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> workList = [
      {
        'title': 'Tên trạng thái',
        'total': 2,
        'details': [
          ItemWork(
            name: 'Thiết kế UIUX',
            deadline: '25/06/2025',
            projectName: 'App Mobile',
            status: 'khong co',
          ),
          ItemWork(
            name: 'Thiết kế UIUX',
            deadline: '25/06/2025',
            projectName: 'Odoo',
              status: 'khong co',
          ),
        ],
      },
      {
        'title': 'Tên trạng thái',
        'total': 1,
        'details': [
          ItemWork(
            name: 'Thiết kế UIUX',
            deadline: '30/06/2025',
            projectName: 'Web',
          ),
        ],
      },
    ];

    return Container(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: workList.length,
        itemBuilder: (context, index) {
          final item = workList[index];
          return TopWork(
            title: item['title'],
            total: item['total'],
            details: item['details'],
            workDetail: showDetails,
            showDropdown: showDropdown, // Pass showDropdown
          );
        },
      ),
    );
  }
}