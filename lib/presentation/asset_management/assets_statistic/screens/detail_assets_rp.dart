import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/controller/asset_statistic_controller.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/inspect_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/assets.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/maintenance_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/regular_maintenance_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/request_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/expense_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/report_card.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class DetailAssetsRp extends StatefulWidget {
  const DetailAssetsRp({super.key});

  @override
  State<DetailAssetsRp> createState() => _DetailAssetsRpState();
}

class _DetailAssetsRpState extends State<DetailAssetsRp> {
  late AssetStatisticController _controller = Get.put(AssetStatisticController());
  @override
  void initState() {
    super.initState();
    _controller = AssetStatisticController();
    if(Get.isRegistered<AssetStatisticController>())  {
      Get.replace(_controller);
    } else  {
      Get.put(_controller);
    }
    _controller.getAllData();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        appBar: const CustomAppBar(
          'Báo cáo tài sản',
        ),
        body: Column(
          children: [
            SafeArea(
              child: Container(
                color: const Color(0xFFFFFFFF),
                width: double.infinity,
                child: const TabBar(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  tabAlignment: TabAlignment.start,
                  isScrollable: true,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelPadding: EdgeInsets.symmetric(horizontal: 30),
                  labelStyle: TextStyles.caption,
                  labelColor: Color(0xFF8D2929),
                  unselectedLabelColor: Colors.black,
                  unselectedLabelStyle: TextStyles.bodyText,
                  indicator: UnderlineTabIndicator(
                    borderSide: BorderSide(width: 2.0, color: Color(0xFF8C2F2F)),
                    insets: EdgeInsets.zero
                  ),
                  tabs: [
                    Tab(text: 'Hiệu suất bảo trì'),
                    Tab(text: 'Tài sản'),
                    Tab(text: 'Chi phí'),
                    Tab(text: 'Kiểm tra'),
                    Tab(text: 'Bảo trì định kì'),
                    Tab(text: 'Yêu cầu'),
                  ],
                ),
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  MaintenanceRp(),          // Hiệu suất bảo trì
                  AssetsRp(),           // Tài sản
                  Expense(),    // Chi phí
                  Inspect(),    // Kiểm tra
                  RegularMaintenance(), // Bảo trì định kỳ
                  RequestReport(),    // Yêu cầu
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
