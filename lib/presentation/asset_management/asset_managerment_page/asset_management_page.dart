// lib/presentation/asset_management/asset_management_page/asset_management_page.dart
import 'package:base_getx/presentation/asset_management/asset_managerment_page/controllers/asset_management_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/widgets/asset_management_list_body.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/widgets/search_bar_list.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssetManagementPage extends StatefulWidget {
  const AssetManagementPage({super.key});

  @override
  State<AssetManagementPage> createState() => _AssetManagementPageState();
}

class _AssetManagementPageState extends State<AssetManagementPage> {
  final AssetManagementController controller = Get.put(AssetManagementController());
  final RxBool isSearchVisible = false.obs;

  void _toggleSearch() {
    isSearchVisible.value = !isSearchVisible.value;
    if (!isSearchVisible.value) {
      controller.handleSearch('');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: CustomAppBar(
        'Danh sách tài sản',
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                isSearchVisible.value ? Icons.close : Icons.search,
                color: Colors.white,
              ),
              onPressed: _toggleSearch,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm (ẩn/hiện mượt)
          SearchBarList(
            isSearchVisible: isSearchVisible,
            onSearchChanged: controller.handleSearch,
          ),
          // Phần nội dung chính
          Expanded(
            child: AssetManagementBody(
              controller: controller,
            ),
          ),
        ],
      ),
    );
  }
}
