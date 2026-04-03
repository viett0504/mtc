import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/report_card.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RpAsset extends StatelessWidget {
  RpAsset({super.key});

  final List<RpItem> item = [
    RpItem(
      title: 'Báo cáo công việc',
      imagePath: Assets.images.icons.icTask.path,
      icon2: Icons.arrow_forward_ios_outlined,
      route: Routes.workRp,
    ),
    RpItem(
      title: 'Báo cáo tài sản',
      imagePath: Assets.images.icons.icAsset.path,
      icon2: Icons.arrow_forward_ios_outlined,
      route: Routes.dtAssetRp,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: const CustomAppBar('Báo cáo'),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: item.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final currentItem = item[index];
          return ReportCard(
            item: currentItem,
            onClick: () => Get.toNamed(currentItem.route),
          );
        },
      ),
    );
  }
}
