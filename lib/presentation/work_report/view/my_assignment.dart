import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/bar_chart.dart';
import 'package:base_getx/presentation/work_report/view/filterReport.dart';
import 'package:base_getx/presentation/work_report/widget/OverdueList.dart';
import 'package:base_getx/presentation/work_report/widget/WorkListScreen.dart';
import 'package:base_getx/presentation/work_report/widget/filterSelection.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyAssignment extends StatefulWidget {
  const MyAssignment({super.key});

  @override
  State<MyAssignment> createState() => _MyAssignmentState();
}

class _MyAssignmentState extends State<MyAssignment> {
  bool isFilterApplied = false;
  bool showDetails = true; // Keep true for immediate visibility

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> chartData = [
      {"name": "Trạm sạc Hà Nội", "value": 1800},
      {"name": "Tên dự án", "value": 750},
      {"name": "Tên dự án", "value": 1900},
      {"name": "Tên dự án", "value": 1000},
      {"name": "Tên dự án", "value": 2313},
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilterSelection(
                isActive: isFilterApplied,
                onTap: () async {
                  final result = await Get.to(() => const FilterReport());
                  if (result == true) {
                    setState(() {
                      isFilterApplied = true;
                    });
                  }
                },
                onClear: () {
                  setState(() {
                    isFilterApplied = false;
                  });
                },
              ),
              const SizedBox(height: 10),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tổng số công việc', style: TextStyles.title2),
                    const Text(
                      '2,000',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        fontFamily: Fonts.lexend,
                      ),
                    ),
                    BuildBarChart(chartData: chartData, title: '', maxY: 3000),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              WorkListScreen(showDetails: showDetails, showDropdown: true),
              // Show dropdown
              const SizedBox(height: 10),
              const Overduelist(),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
