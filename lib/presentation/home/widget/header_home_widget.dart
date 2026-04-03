import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/presentation/home/controller.dart';
import 'package:base_getx/presentation/home/widget/quick_action_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class HeaderWidget extends StatelessWidget {
  const HeaderWidget({super.key});

  Widget _buildLogoAndTitle() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Image.asset(
              Assets.images.logo2.path,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'THINH CUONG',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 24,
            letterSpacing: 6,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationBadge(int count) {
    if (count <= 0) return const SizedBox.shrink();

    final displayCount = count > 9 ? '9+' : count.toString();

    return Positioned(
      right: -10,
      top: -6,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        constraints: const BoxConstraints(
          minWidth: 18,
          minHeight: 18,
        ),
        child: Text(
          displayCount,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildNotificationIcon() {
    return Align(
      alignment: Alignment.topRight,
      child: GetBuilder<HomeController>(
        builder: (controller) {
          return InkWell(
            onTap: () => Get.toNamed(Routes.notifications),
            borderRadius: BorderRadius.circular(12.0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(12.0)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x19000000),
                        spreadRadius: 0,
                        blurRadius: 3,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(6.0),
                  child: SvgPicture.asset(
                    Assets.images.iconsHome.icHomeNotification.path,
                    height: 24.0,
                    width: 24.0,
                  ),
                ),
                // Badge hiển thị số lượng thông báo
                Obx(() => _buildNotificationBadge(controller.notificationCount.value)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        QuickActionButtonWidget(
          iconsPath: Assets.images.iconsHome.icHomeGreenBangcong.path,
          title: "Bảng công",
          onTap: () => Get.toNamed(Routes.timeKeeping),
        ),
        QuickActionButtonWidget(
          iconsPath: Assets.images.iconsHome.icHomeGreenPhieuluong.path,
          title: "Phiếu lương",
          onTap: () => Get.toNamed(Routes.payslip),
        ),
        QuickActionButtonWidget(
          iconsPath: Assets.images.iconsHome.icHomeGreenDangkyxinnghi.path,
          title: 'Đăng ký nghỉ',
          onTap: () => Get.toNamed(
            Routes.leaveRequest,
            arguments: true,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(16.0),
            bottomRight: Radius.circular(16.0),
          ),
          image: DecorationImage(
            image: AssetImage(Assets.images.bgrThinhcuongHome.path),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        padding: EdgeInsets.only(
          left: 16.0,
          right: 16.0,
          top: AppBar().preferredSize.height,
        ),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.topCenter,
              children: [
                _buildLogoAndTitle(),
                Padding(
                  padding: const EdgeInsets.only(right: 0),
                  child: _buildNotificationIcon(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }
}
