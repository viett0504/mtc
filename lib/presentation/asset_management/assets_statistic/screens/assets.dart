import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/card_total.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/controller/asset_statistic_controller.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/commom_table.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/dropdown_asset_menu.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssetsRp extends StatefulWidget {
  const AssetsRp({super.key});

  @override
  State<AssetsRp> createState() => _AssetsRpState();
}

class _AssetsRpState extends State<AssetsRp> with AutomaticKeepAliveClientMixin {
  late AssetStatisticController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<AssetStatisticController>();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => DropDownAsset(
              items: _controller.getAllAssetsType(),
            ),
          ),
          const SizedBox(height: 15),
          Obx(
            () => Container(
              padding: const EdgeInsets.all(10),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.03),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: CardTotal(
                title: 'Tổng thiết bị',
                totalAmount: _controller.totalAssets.value,
                describe: 'Tổng số thiết bị trong hệ thống',
              ),
            ),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final keyword = _controller.selectedKeyword.value;
            final data = _controller.filteredItems.value;

            if (keyword == 'assets_type') {
              return CommonTable(
                title: 'Danh sách thiết bị',
                column1Name: 'Thiết bị',
                column2Name: 'Số lượng',
                data: _controller.filteredItems,
              );
            } else if (keyword == 'location') {
              return CommonTable(
                title: 'Danh sách địa điểm',
                column1Name: 'Địa điểm',
                column2Name: 'Số lượng thiết bị',
                data: _controller.filteredItems,
              );
            } else if (keyword == 'assets_group') {
              return CommonTable(
                title: 'Danh sách nhóm tài sản',
                column1Name: 'Nhóm tài sản',
                column2Name: 'Số lượng thiết bị',
                data: _controller.filteredItems,
              );
            }
            return const SizedBox();
          }),
        ],
      ),
    );
  }
}
