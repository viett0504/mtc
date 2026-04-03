import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:base_getx/presentation/home/controller.dart';
import 'package:base_getx/presentation/home/models/menu_item_data.dart';
import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:base_getx/common/generated/assets.gen.dart';

List<MenuItemConfig> buildMenuData(HomeController controller) {
  final roleKeyAdminDxvt = controller.userRepository.roleKeyAdminDxvt; //Đề xuất vật vật tư
  final roleKeyAdminKt = controller.userRepository.roleKeyAdminKt; //Kết toán
  final roleKeyAdminTs = controller.userRepository.roleKeyAdminTs; //Tài sản

  return [
    MenuItemConfig(
      icon: Icons.co_present_rounded,
      iconPath: Assets.images.iconsHome.icHomeThinhcuonglogo.path,
      title: 'Giới thiệu',
      type: 'simple',
      route: Routes.contentCulture,
      arguments: const IdName(id: 6, name: "Giới thiệu công ty"),
      isCheck: true,
    ),
    MenuItemConfig(
      icon: Icons.history_outlined,
      iconPath: Assets.images.iconsHome.icHomeLichsuvaora.path,
      title: 'Sửa giờ',
      subtitle: 'Vào/Ra',
      type: 'simple',
      route: Routes.editHistory,
    ),
    MenuItemConfig(
      icon: Icons.check_circle,
      title: 'Chấm công',
      type: 'checkin',
      iconPath: Assets.images.iconsHome.icHomeChamcong.path,
    ),
    MenuItemConfig(
      icon: Icons.accessibility_new,
      title: 'Văn hoá',
      subtitle: 'Thịnh Cường',
      type: 'simple',
      route: Routes.culture,
      iconPath: Assets.images.iconsHome.icHomeVanhoa.path,
    ),

    MenuItemConfig(
      title: 'Nhân sự',
      type: 'simple',
      route: Routes.humanResources,
      iconPath: Assets.images.iconsHome.icHomeNhansu.path,
    ),
    MenuItemConfig(
      icon: Icons.groups,
      title: 'Sơ đồ',
      subtitle: 'tổ chức',
      type: 'simple',
      iconPath: Assets.images.iconsHome.icHomeSodotochuc.path,
      //   route: Routes.organization,
      route: Routes.parentOrganizationPage,
    ),
    MenuItemConfig(
      icon: MingCute.mortarboard_fill,
      title: 'Đào tạo',
      type: 'simple',
      route: Routes.training,
      iconPath: Assets.images.iconsHome.icHomeDaotao.path,
    ),
    // if (roleKeyAdminTs)
    MenuItemConfig(
      icon: Icons.accessibility_new,
      title: 'Tài sản',
      iconPath: Assets.images.iconsHome.icHomeTaisan.path,
      type: 'simple',
      route: Routes.assetPage,
    ),
    MenuItemConfig(
      icon: Icons.checklist,
      title: 'Quản lý',
      subtitle: 'công việc',
      iconPath: Assets.images.iconsHome.icHomeQuanlycongviec.path,
      type: 'options',
      options: [
        {'title': 'Công việc của tôi', 'action': 'myWork'},
        {'title': 'Dự án đang làm', 'action': 'projects'},
      ],
    ),
    if (roleKeyAdminKt)
      MenuItemConfig(
        iconPath: Assets.images.iconsHome.icHomeBaocao.path,
        title: 'Báo cáo',
        type: 'custom',
        action: 'report',
      ),
    if (roleKeyAdminKt)
      MenuItemConfig(
        icon: Icons.checklist,
        title: 'Thanh toán',
        iconPath: Assets.images.iconsHome.icHomeThanhtoan.path,
        type: 'options',
        options: [
          {'title': 'Danh sách của tôi', 'action': 'paymentMy'},
          {'title': 'Danh sách phê duyệt', 'action': 'paymentApprove'},
        ],
      ),
    if (roleKeyAdminTs)
      MenuItemConfig(
        icon: Icons.checklist,
        title: 'Đề xuất',
        subtitle: 'mua tài sản',
        iconPath: Assets.images.iconsHome.icHomeDexuatmuataisan.path,
        type: 'options',
        options: [
          {'title': 'Danh sách của tôi', 'action': 'purchaseMy'},
          {'title': 'Danh sách phê duyệt', 'action': 'purchaseApprove'},
        ],
      ),
    if (roleKeyAdminDxvt)
      MenuItemConfig(
        icon: Icons.checklist,
        title: 'Đề xuất',
        subtitle: 'mua vật tư',
        iconPath: Assets.images.iconsHome.icHomeDexuatmuavattu.path,
        type: 'options',
        options: [
          {'title': 'Danh sách của tôi', 'action': 'productMy'},
          {'title': 'Danh sách phê duyệt', 'action': 'productApprove'},
        ],
      ),
    MenuItemConfig(
      icon: Icons.checklist,
      title: 'Danh sách',
      subtitle: 'phê duyệt',
      type: 'simple',
      route: Routes.approvePage,
      iconPath: Assets.images.iconsHome.icHomeDanhsachpheduyet.path,
    ),
  ];
}
