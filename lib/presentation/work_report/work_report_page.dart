import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/work_report/view/my_assignment.dart';
import 'package:base_getx/presentation/work_report/view/my_work.dart';
import 'package:base_getx/presentation/work_report/view/overall.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';

class WorkReportPage extends StatefulWidget {
  const WorkReportPage({super.key});

  @override
  State<WorkReportPage> createState() => _WorkReportPageState();
}

class _WorkReportPageState extends State<WorkReportPage> with TickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar('Báo cáo công việc'),
      body: Column(
        children: [
          TabBar(
            tabs: const [
              Tab(text: 'Tổng quan'),
              Tab(text: 'Việc của tôi'),
              Tab(text: 'Việc tôi giao'),
            ],
            controller: _tabController,
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.black54,
          ),
          Expanded(
            child: Container(
              color: AppColors.background,
              child: TabBarView(
                controller: _tabController,
                children: [
                  Overall(),
                  MyWork(),
                  MyAssignment(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
