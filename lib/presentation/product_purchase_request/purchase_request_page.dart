import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/product_purchase_request/purchase_request_controller.dart';
import 'package:base_getx/presentation/product_purchase_request/widget/product_purchase_filters.dart';
import 'package:base_getx/presentation/product_purchase_request/widget/product_purchase_request_item.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ProductPurchaseListPage extends StatefulWidget {
  final bool? isMyPurchaseRequest;

  const ProductPurchaseListPage({super.key, this.isMyPurchaseRequest});

  @override
  State<ProductPurchaseListPage> createState() => _ProductPurchaseListPageState();
}

class _ProductPurchaseListPageState extends State<ProductPurchaseListPage> {
  late final ProductPurchaseListController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ProductPurchaseListController());
    controller.getListPurchase(isMyRequest: widget.isMyPurchaseRequest ?? true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar('Danh sách đề xuất mua vật tư'),
      // bottomNavigationBar: Container(
      //   decoration: const BoxDecoration(
      //     color: Colors.white,
      //     boxShadow: [
      //       BoxShadow(
      //           color: Colors.black12, offset: Offset(0, -2), blurRadius: 6),
      //     ],
      //   ),
      //   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      //   child: ButtonWidget(
      //     title: 'Thêm mới đề xuất',
      //     isActive: true,
      //     onPress: () => Get.toNamed(Routes.purchaseCreatePage),
      //   ),
      // ),
      body: Column(
        children: [
          PurchaseFilters(
            controller: controller,
            isMyPurchaseRequest: widget.isMyPurchaseRequest,
          ),
          const Divider(height: 1),
          Expanded(child: Obx(() => _buildRequestList())),
        ],
      ),
    );
  }

  Widget _buildRequestList() {
    if (controller.isLoading.value && controller.filteredModels.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final requests = controller.filteredModels;
    if (requests.isEmpty) {
      return const Center(child: Text('Không có dữ liệu'));
    }

    return SmartRefresher(
      controller: controller.refreshController,
      enablePullDown: true,
      enablePullUp: true,
      onRefresh: () => controller.getListPurchase(isRefresh: true, isMyRequest: widget.isMyPurchaseRequest ?? true),
      onLoading: () => controller.getListPurchase(isMyRequest: widget.isMyPurchaseRequest ?? true),
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: requests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, index) => PurchaseRequestItem(
          item: requests[index],
          isMyRequest: widget.isMyPurchaseRequest ?? true,
        ),
      ),
    );
  }
}
