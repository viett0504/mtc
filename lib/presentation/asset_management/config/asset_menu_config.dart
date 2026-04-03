import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';

// ✅ Đổi tên class để tránh conflict
class AssetMenuItem {
  const AssetMenuItem({
    required this.title,
    this.subtitle = "",
    this.iconPath = "",
    required this.route,
    this.showBottomSheet = false,
  });

  final String title;
  final String? subtitle;

  final String iconPath;
  final String route;
  final bool showBottomSheet;
}

class AssetMenuConfig {
  AssetMenuConfig._();

  static List<AssetMenuItem> menus = [
    AssetMenuItem(
      title: 'Dashboard',
      subtitle: "",
      iconPath: Assets.images.iconsAsset.icDashboard.path,
      route: Routes.assetDashboardPage,
    ),
    // AssetMenuItem(
    //   title: 'Báo cáo',
    //   iconPath: Assets.images.icons.icDashboard.path,
    //   route: Routes.dtAssetRp,
    // ),
    AssetMenuItem(
      title: 'Danh sách tài sản',
      subtitle: "",
      iconPath: Assets.images.iconsAsset.icAssetList.path,
      route: Routes.assetManagementPage,
    ),
    AssetMenuItem(
      title: 'Thời gian hoạt động',
      subtitle: "",
      iconPath: Assets.images.iconsAsset.icOperatingData.path,
      route: Routes.assetUptimePage,
    ),
    AssetMenuItem(
      title: 'Yêu cầu bảo trì',
      subtitle: "",
      iconPath: Assets.images.iconsAsset.icMaintenanceRequest.path,
      route: Routes.assetMaintenancePage,
    ),
    AssetMenuItem(
      title: 'Quản lý kiểm kê',
      subtitle: "",
      iconPath: Assets.images.iconsAsset.icInventory.path,
      route: Routes.inventoryManagement,
    ),
  ];
}
