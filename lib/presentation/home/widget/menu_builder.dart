import 'dart:io';
import 'package:base_getx/config/update_app/remote_config_service.dart';
import 'package:base_getx/main.dart';
import 'package:base_getx/presentation/home/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/type_follow_work.dart';
import 'package:base_getx/presentation/home/__mocks__/menu_data.dart';
import 'package:base_getx/presentation/home/models/menu_item_data.dart';
import 'package:base_getx/presentation/home/widget/main_icon_button.dart';
import 'package:base_getx/presentation/home/widget/tab_widget.dart';
import 'package:base_getx/presentation/main/view.dart';

class MenuService {
  final BuildContext context;
  final HomeController controller;

  MenuService(this.context, this.controller);

  static const _actionRoutes = {
    'myWork': Routes.myWorkManagement,
    'projects': Routes.projectPage,
    'paymentRequest': Routes.paymentRequest,
    'purchaseRequestPage': Routes.purchaseRequestPage,
    'productPurchaseListPage': Routes.productPurchaseListPage,
  };

  void _handleAction(String action) {
    MainPage.toggleTabBar(Get.context!, true);
    Get.back();

    switch (action) {
      case 'myWork':
        Get.toNamed(
          _actionRoutes[action]!,
          arguments: ProjectTaskRequestModel(
            followWork: FollowWork.fromMyWorkflow,
          ),
        );
        break;
      case 'paymentMy':
      case 'paymentApprove':
        Get.toNamed(_actionRoutes['paymentRequest']!, arguments: {'isMyRequest': action == 'paymentMy'});
        break;
      case 'purchaseMy':
      case 'purchaseApprove':
        Get.toNamed(_actionRoutes['purchaseRequestPage']!, arguments: action == 'purchaseMy');
        break;
      case 'productMy':
      case 'productApprove':
        Get.toNamed(_actionRoutes['productPurchaseListPage']!, arguments: action == 'productMy');
        break;
      default:
        Get.toNamed(_actionRoutes[action] ?? Routes.projectPage);
    }
  }

  Future<void> _showBottomSheet({
    required List<BottomSheetItem> items,
  }) async {
    MainPage.toggleTabBar(context, false);
    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF4F6F8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ...items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Padding(
                padding: EdgeInsets.only(bottom: index < items.length - 1 ? 12 : 0),
                child: _buildBottomSheetItem(item.title, item.onTap),
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
    MainPage.toggleTabBar(context, true);
  }

  Future<void> _showOptionsBottomSheet(List<Map<String, String>> options) async {
    final items = options
        .map(
          (option) => BottomSheetItem(
            title: option['title']!,
            onTap: () => _handleAction(option['action']!),
          ),
        )
        .toList();
    await _showBottomSheet(items: items);
  }

  Future<void> _showReportBottomSheet() async {
    final items = [
      BottomSheetItem(
        title: "Báo cáo Thịnh Cường",
        onTap: () {
          Get.back();
          PowerBIHelper.openWithCheck(context);
        },
      ),
      BottomSheetItem(
        title: "An Taxi",
        onTap: () {
          Get.back();
          Get.toNamed(Routes.report);
        },
      ),
    ];
    await _showBottomSheet(items: items);
  }

  Widget _buildBottomSheetItem(String title, VoidCallback onTap) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFF0F0F0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C2C2C),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  VoidCallback _createOnTap(MenuItemConfig config, bool useNewFaceCheckin) {
    switch (config.type) {
      case 'simple':
        return () => Get.toNamed(config.route!, arguments: config.arguments);
      case 'checkin':
        if (!useNewFaceCheckin) {
          return () => Get.toNamed(
                Routes.checkInPage,
                arguments: {
                  'registerFace': false,
                  'listCompany': controller.preferenceSource.listCompany,
                },
              );
        } else {
          return () => Get.toNamed(
                Routes.faceCheckInLegacy,
                arguments: {
                  'registerFace': false,
                  'listCompany': controller.preferenceSource.listCompany,
                },
              );
        }
      case 'options':
        return () => _showOptionsBottomSheet(config.options!);
      case 'custom':
        return config.action == 'support' ? () => SupportDialog.show(context) : _showReportBottomSheet;
      default:
        return () {};
    }
  }

  List<MainIconButton> buildMenuItems() {
    final useNewFaceCheckin = injector<RemoteConfigService>().useNewFaceCheckin.value;

    return buildMenuData(controller)
        .map(
          (config) => MainIconButton(
            controller: controller,
            icon: config.icon,
            iconPath: config.iconPath,
            title: config.title,
            subtitle: config.subtitle,
            isCheck: config.isCheck ?? false,
            onTap: _createOnTap(config, useNewFaceCheckin),
          ),
        )
        .toList();
  }
}

class BottomSheetItem {
  final String title;
  final VoidCallback onTap;

  BottomSheetItem({
    required this.title,
    required this.onTap,
  });
}

class MenuBuilder extends StatelessWidget {
  final HomeController controller;

  const MenuBuilder({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final menuService = MenuService(context, controller);
    return PagedGridMenu(items: menuService.buildMenuItems());
  }
}

class PowerBIHelper {
  static const _reportUrl =
      'https://app.powerbi.com/groups/me/reports/35b96da2-85ad-4aa1-8f91-854aaccc6a43/c08328a5aa577a1d91e3?experience=power-bi';
  static const _reportId = '35b96da2-85ad-4aa1-8f91-854aaccc6a43';
  static const _groupId = '6545a75f-fdf3-4651-ac26-b0d7b814b171';
  static const _pageId = 'c08328a5aa577a1d91e3';

  static final _appLinks = [
    'mspbi://reports/$_reportId?page=$_pageId&group=$_groupId',
    'mspbi://app/OpenReport?reportId=$_reportId&groupId=$_groupId&pageId=$_pageId',
    'mspbi://reports/$_reportId',
    'https://app.powerbi.com/groups/$_groupId/reports/$_reportId/ReportSection$_pageId',
  ];

  static Future<void> openWithCheck(BuildContext context) async {
    for (String linkStr in _appLinks) {
      final uri = Uri.parse(linkStr);
      try {
        if (await canLaunchUrl(uri) && await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          return;
        }
      } catch (e) {
        continue;
      }
    }
    final shouldInstall = await _showInstallDialog(context);
    if (shouldInstall) {
      await _openStore();
    } else {
      await launchUrl(Uri.parse(_reportUrl), mode: LaunchMode.externalApplication);
    }
  }

  static Future<bool> _showInstallDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text(
              "Chưa có Power BI",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
            content: const Text(
              "Bạn chưa cài ứng dụng Power BI. Bạn có muốn tải về không?",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Color(0xFF2C2C2C),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey[600],
                ),
                child: const Text(
                  "Không",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFA13636),
                ),
                child: const Text(
                  "Tải app",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  static Future<void> _openStore() async {
    final uri = Platform.isIOS
        ? Uri.parse('https://apps.apple.com/us/app/microsoft-power-bi/id929738808')
        : Uri.parse('https://play.google.com/store/apps/details?id=com.microsoft.powerbim');

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {}
  }
}

class SupportDialog {
  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.phone_in_talk, size: 60, color: Color(0xFFA13636)),
            const SizedBox(height: 20),
            const Text(
              'Bạn có chắc chắn\nmuốn gọi hỗ trợ?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFA13636), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'Huỷ',
                      style: TextStyle(
                        color: Color(0xFFA13636),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _makeCall('02433610396');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA13636),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Gọi',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _makeCall(String phoneNumber) async {
    await launchUrl(Uri(scheme: 'tel', path: phoneNumber));
  }
}
