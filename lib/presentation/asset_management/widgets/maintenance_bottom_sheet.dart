import 'package:base_getx/config/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MaintenanceBottomSheet {
  MaintenanceBottomSheet._(); // Private constructor

  static Future<void> show(BuildContext context) async {
    try {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (bottomSheetContext) => const _BottomSheetContent(),
      );
    } catch (e) {
      debugPrint('Error showing maintenance bottom sheet: $e');
    }
  }
}

class _BottomSheetContent extends StatelessWidget {
  const _BottomSheetContent();

  static const _items = [
    _BottomSheetItemData(
      title: 'Công việc của tôi',
      route: Routes.assetMaintenancePage,
    ),
    _BottomSheetItemData(
      title: 'Danh sách bảo trì',
      route: Routes.assetMaintenancePage,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24, top: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          _items.length,
          (index) => Column(
            children: [
              _BottomSheetItem(data: _items[index]),
              if (index < _items.length - 1)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Colors.black12,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomSheetItemData {
  final String title;
  final String route;

  const _BottomSheetItemData({
    required this.title,
    required this.route,
  });
}

class _BottomSheetItem extends StatelessWidget {
  final _BottomSheetItemData data;

  const _BottomSheetItem({required this.data});

  void _handleTap() {
    Get.back(); // Đóng bottom sheet
    Get.toNamed(data.route)?.catchError((e) {
      debugPrint('Navigation error to ${data.route}: $e');
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _handleTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          child: Text(
            data.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
        ),
      ),
    );
  }
}
