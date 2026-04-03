import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/in_out_manager/in_out_manager_controller.dart';
import 'package:base_getx/presentation/in_out_manager/history/history_request_view.dart';
import 'package:base_getx/presentation/in_out_manager/my_request/my_request_view.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InOutManagerPage extends StatefulWidget {
  const InOutManagerPage({super.key});

  @override
  State<InOutManagerPage> createState() => _InOutManagerPageState();
}

class _InOutManagerPageState extends State<InOutManagerPage> with TickerProviderStateMixin {
  late final TabController _tabController;
  late final InOutManagerController _controller;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    _controller = InOutManagerController();
    if (Get.isRegistered<InOutManagerController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar('Phê duyệt lịch sử Vào/Ra'),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              tabs: const [
                Tab(text: 'Danh sách phê duyệt'),
                Tab(text: 'Lịch sử phê duyệt'),
              ],
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
            ),
          ),
          Expanded(
            child: Container(
              color: AppColors.background,
              child: TabBarView(
                controller: _tabController,
                children: const [
                  RequestInOutPage(),
                  HistoryRequestView(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
