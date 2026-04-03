import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class Groupreport extends StatelessWidget {
  const Groupreport({super.key});

  Widget _buildTitle(
    IconData icon,
    String title,
    Function() onTap, {
    String? iconPath,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Card(
          child: ListTile(
            leading: iconPath != null
                ? SvgPicture.asset(iconPath, width: 24, height: 24)
                : Icon(icon, color: AppColors.primary),
            title: Text(title),
            titleTextStyle: TextStyles.caption2.copyWith(
              color: Colors.black,
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.primary,
            ),
            onTap: onTap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            tileColor: Colors.white,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: const CustomAppBar('Báo cáo'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(
              height: 10,
            ),
            _buildTitle(
              Icons.work_outline,
              'Tổng quan',
              () {
                try {
                  Get.toNamed(Routes.groupOverViewReport);
                } catch (e) {
                  print('Error navigating to work report: $e');
                }
              },
              iconPath: Assets.images.icons.icQlcv.path,
            ),
            _buildTitle(
              Icons.group_work_outlined,
              'Doanh thu Vinfast Showroom',
              () {},
              iconPath: Assets.images.icons.icAsset.path,
            ),
            _buildTitle(
              Icons.group_work_outlined,
              'Vinfast Showroom tồn kho + Phụ thu',
              () {
                // const SnackBar(content: Text('tính năng chưa phát trieern'),);
                // Get.toNamed(Routes.managementReport);
              },
              iconPath: Assets.images.icons.iconReport.path,
            ),
            _buildTitle(
              Icons.group_work_outlined,
              'Vinfast xưởng dịch vụ',
              () {
                // Get.toNamed(Routes.managementReport);
              },
              iconPath: Assets.images.icons.iconReport.path,
            ),
            _buildTitle(
              Icons.group_work_outlined,
              'Xanh SM',
              () {
                // Get.toNamed(Routes.managementReport);
              },
              iconPath: Assets.images.icons.iconReport.path,
            ),
            _buildTitle(
              Icons.group_work_outlined,
              'An Taxi',
              () {
                Get.toNamed(Routes.managementReport);
              },
              iconPath: Assets.images.icons.iconReport.path,
            ),
          ],
        ),
      ),
    );
  }
}
