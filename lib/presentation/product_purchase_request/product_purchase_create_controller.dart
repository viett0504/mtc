import 'package:base_getx/core/repository/product_parchase_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class ProductItemModel {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  String unit = 'Cái';

  Map<String, dynamic> toJson() => {
    'name': nameController.text,
    'quantity': int.tryParse(quantityController.text) ?? 0,
    'unit': unit,
    'description': descriptionController.text,
  };
}

class ProductPurchaseCreateController extends GetxController {
  final _repo = ProductPurchaseRepository.call;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController purposeController = TextEditingController();

  final RxList<ProductItemModel> productItems = <ProductItemModel>[].obs;
  final List<String> unitOptions = ['Cái', 'Bộ', 'Chiếc'];
  final formKey = GlobalKey<FormState>();


  @override
  void onInit() {
    super.onInit();
    // Start with one product item by default
    addProductItem();
  }

  void addProductItem() {
    productItems.add(ProductItemModel());
  }

  void removeProductItem(int index) {
    if (productItems.length > 1) {
      productItems.removeAt(index);
    } else {
      Get.snackbar('Thông báo', 'Phải có ít nhất một sản phẩm.');
    }
  }

  void changeUnitForProduct(int index, String newUnit) {
    productItems[index].unit = newUnit;
    productItems.refresh();
  }

  Future<void> savePurchaseRequest() async {
    if (formKey.currentState?.validate() ?? false) {
      _showLoading();
      try {
        final body = {
          "name": titleController.text,
          "purpose": purposeController.text,
          "equipment_proposal_ids": productItems.map((item) => item.toJson()).toList(),
        };
        final response = await _repo.createPurchaseRequest(body);
        final result = response?['result'];
        final code = result?['code'];

        if (code == 200) {
          _showSuccess('Tạo đề xuất thành công!');
          Get.back(); // Go back to the list page
        } else {
          _showError(result?['message'] ?? 'Tạo đề xuất thất bại.');
        }

      } catch (e) {
        _showError('Đã xảy ra lỗi: $e');
      } finally {
        _dismissLoading();
      }
    }
  }

  void _showLoading({bool mask = false}) {
    if (!Get.testMode) {
      EasyLoading.show(
        maskType: mask ? EasyLoadingMaskType.black : EasyLoadingMaskType.none,
        dismissOnTap: !mask,
      );
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }

  void _showSuccess(String message) {
    if (!Get.testMode) EasyLoading.showSuccess(message);
  }

  void _showError(String message) {
    if (!Get.testMode) EasyLoading.showError(message);
  }
}