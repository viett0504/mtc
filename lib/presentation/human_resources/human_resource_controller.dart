// human_resource_controller.dart
import 'package:base_getx/core/models/human_resource/human_resource_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/utils/widgets/navigate_bottomsheet.dart';

class HumanResourceController extends GetxController {
  // Logic giả định từ code cũ
  bool _isAllocationShift() {
    // var user = UserLogin.userLoginFromJson(UserRepository.call.userLogin);
    // return user.applyAllocationShift == 'True';
    return false;
  }

  // Hàm helper hiển thị bottom sheet
  void showNavigationBottomSheet({
    required String firstOption,
    required VoidCallback onTapFirst,
    required String secondOption,
    required VoidCallback onTapSecond,
    String? thirdOption,
    VoidCallback? onTapThird,
  }) {
    Get.bottomSheet(
      NavigateBottomsheet(
        firstOption: firstOption,
        onTapFirstOption: onTapFirst,
        sencondOption: secondOption,
        onTapSecondOption: onTapSecond,
        threeOption: thirdOption,
        onTapthreeOptionOption: onTapThird,
      ),
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    );
  }

  // Getter để lấy danh sách menu
  List<MenuSectionModel> get menuSections => [
        MenuSectionModel(
          title: 'Thông tin cá nhân',
          items: [
            MenuItemModel(
              title: 'Hồ sơ cơ bản',
              iconPath: Assets.images.iconHunman.icHosocoban.path,
              onTap: () => Get.toNamed(Routes.profile),
            ),
            MenuItemModel(
              title: 'Phiếu lương',
              iconPath: Assets.images.iconHunman.icPhieuluong.path,
              onTap: () => Get.toNamed(Routes.payslip),
            ),
          ],
        ),
        MenuSectionModel(
          title: 'Chấm công & Thời gian',
          items: [
            MenuItemModel(
              title: 'Sửa giờ vào - ra',
              iconPath: Assets.images.iconHunman.icLichsuvaora.path,
              onTap: () => showNavigationBottomSheet(
                firstOption: 'Sửa giờ vào - ra',
                onTapFirst: () => Get.toNamed(Routes.editHistory),
                secondOption: 'Danh sách của tôi',
                onTapSecond: () => Get.toNamed(Routes.requestInOutPage, arguments: true),
                thirdOption: 'Danh sách phê duyệt',
                onTapThird: () => Get.toNamed(Routes.requestInOutPage, arguments: false),
              ),
            ),
            MenuItemModel(
              title: 'Bảng công',
              iconPath: Assets.images.iconHunman.icBangcong.path,
              onTap: () => Get.toNamed(Routes.timeKeeping),
            ),
            MenuItemModel(
              title: 'Lịch sử chấm công',
              iconPath: Assets.images.iconHunman.icLichsuchamcong.path,
              onTap: () => Get.toNamed(Routes.attendanceHistory),
            ),
          ],
        ),
        MenuSectionModel(
          title: 'Nghỉ phép & Đăng ký',
          items: [
            MenuItemModel(
              title: 'Đăng ký nghỉ',
              iconPath: Assets.images.iconHunman.icDangkyxinnghi.path,
              onTap: () => showNavigationBottomSheet(
                firstOption: 'Danh sách của tôi',
                onTapFirst: () => Get.toNamed(Routes.leaveRequest, arguments: true),
                secondOption: 'Danh sách phê duyệt',
                onTapSecond: () => Get.toNamed(Routes.leaveRequest, arguments: false),
              ),
            ),
            MenuItemModel(
              title: 'Đề nghị đổi ca',
              iconPath: Assets.images.iconHunman.icDenghidoica.path,
              shouldShow: _isAllocationShift,
              onTap: () => showNavigationBottomSheet(
                firstOption: 'Danh sách của tôi',
                onTapFirst: () => Get.toNamed(Routes.changeShiftsPage, arguments: 'employee'),
                secondOption: 'Danh sách phê duyệt',
                onTapSecond: () => Get.toNamed(Routes.changeShiftsPage, arguments: 'manager'),
              ),
            ),
            MenuItemModel(
              title: 'Đăng ký OT',
              iconPath: Assets.images.iconHunman.icDangkyot.path,
              onTap: () => showNavigationBottomSheet(
                firstOption: 'Danh sách của tôi',
                onTapFirst: () => Get.toNamed(Routes.overtime, arguments: true),
                secondOption: 'Danh sách phê duyệt',
                onTapSecond: () => Get.toNamed(Routes.overtime, arguments: false),
              ),
            ),
            MenuItemModel(
              title: 'Đăng ký công tác - Đào Tạo',
              iconPath: Assets.images.iconHunman.icDangkycongtacdaotao.path,
              onTap: () => showNavigationBottomSheet(
                firstOption: 'Danh sách của tôi',
                onTapFirst: () =>
                    Get.toNamed(Routes.business, arguments: {'isMyRequest': true, 'isWorkFromHome': false}),
                secondOption: 'Danh sách phê duyệt',
                onTapSecond: () =>
                    Get.toNamed(Routes.business, arguments: {'isMyRequest': false, 'isWorkFromHome': false}),
              ),
            ),
            MenuItemModel(
              title: 'Đăng ký làm việc tại nhà',
              iconPath: Assets.images.iconHunman.icDangkylamviectainha.path,
              onTap: () => showNavigationBottomSheet(
                firstOption: 'Danh sách của tôi',
                onTapFirst: () =>
                    Get.toNamed(Routes.business, arguments: {'isMyRequest': true, 'isWorkFromHome': true}),
                secondOption: 'Danh sách phê duyệt',
                onTapSecond: () =>
                    Get.toNamed(Routes.business, arguments: {'isMyRequest': false, 'isWorkFromHome': true}),
              ),
            ),
          ],
        ),
      ];
}
