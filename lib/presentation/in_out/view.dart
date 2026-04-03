import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/in_out/in_out_controller.dart';
import 'package:base_getx/presentation/in_out/hour_edit/in_out_page.dart';
import 'package:base_getx/presentation/in_out/list_edit/list_edit_view.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InOutHistoryPage extends StatefulWidget {
  const InOutHistoryPage({super.key});

  @override
  State<InOutHistoryPage> createState() => _InOutHistoryPageState();
}

class _InOutHistoryPageState extends State<InOutHistoryPage> with TickerProviderStateMixin {
  late final TabController _tabController;
  late final InOutController _controller;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    _controller = InOutController();
    if (Get.isRegistered<InOutController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar('Lịch sử Vào/Ra'),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              tabs: const [
                Tab(text: 'Sửa giờ vào ra'),
                Tab(text: 'Danh sách sửa'),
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
                  InOutHistoryPage2(),
                  ListEditView(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
