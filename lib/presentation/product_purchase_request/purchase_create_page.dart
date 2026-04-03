import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/product_purchase_request/product_purchase_create_controller.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:get/get.dart';

class ProductPurchaseCreatePage extends StatefulWidget {
  const ProductPurchaseCreatePage({super.key});

  @override
  State<ProductPurchaseCreatePage> createState() => _ProductPurchaseCreatePageState();
}

class _ProductPurchaseCreatePageState extends State<ProductPurchaseCreatePage> {
  final ProductPurchaseCreateController controller = Get.put(ProductPurchaseCreateController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar('Thêm mới đề xuất mua hàng'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Thông tin chung'),
              const SizedBox(height: 10),
              _buildLabeledField('Tiêu đề*', controller: controller.titleController, hint: 'Nhập tiêu đề'),
              _buildLabeledField('Mục đích đề xuất',
                  controller: controller.purposeController, hint: 'Nhập mục đích đề xuất'),
              // ... Add other general fields like department, approver, etc.
              const SizedBox(height: 16),
              _buildSectionTitle('Danh sách sản phẩm'),
              const SizedBox(height: 16),
              Obx(() => Column(
                    children: List.generate(
                      controller.productItems.length,
                      (index) => _buildProductItemCard(index),
                    ),
                  )),
              const SizedBox(height: 10),
              _buildAddProductButton(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildProductItemCard(int index) {
    final product = controller.productItems[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _buildLabeledField('Tên sản phẩm*', controller: product.nameController, hint: 'Nhập tên sản phẩm'),
          _buildQuantityRow(index),
          _buildLabeledField('Mô tả', controller: product.descriptionController, hint: 'Nhập mô tả'),
          const SizedBox(height: 10),
          if (controller.productItems.length > 1) _buildDeleteButton(index),
        ],
      ),
    );
  }

  // UI Widgets (_buildSectionTitle, _buildLabeledField, etc.)
  // ... (Copied from your purchase_create_page.dart, adjusted for the controller)

  Widget _label(String text, {bool isRequired = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        if (isRequired) const Text(' *', style: TextStyle(color: Colors.red)),
      ]));

  Widget _inputField(
      {required TextEditingController controller,
      String? hint,
      bool readOnly = false,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold));
  }

  Widget _buildLabeledField(String label,
      {required TextEditingController controller, String? hint, bool readOnly = false}) {
    final isRequired = label.endsWith('*');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        _label(label, isRequired: isRequired),
        _inputField(
            controller: controller,
            hint: hint,
            readOnly: readOnly,
            validator: (value) {
              if (isRequired && (value == null || value.isEmpty)) {
                return 'Vui lòng nhập thông tin';
              }
              return null;
            }),
      ],
    );
  }

  Widget _buildQuantityRow(int index) {
    final product = controller.productItems[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        _label("Số lượng*", isRequired: true),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _inputField(
                  controller: product.quantityController,
                  hint: "0",
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Không bỏ trống';
                    if (int.tryParse(value) == null) return 'Phải là số';
                    return null;
                  }),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFEBEBEB)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButton<String>(
                  value: product.unit,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: controller.unitOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      controller.changeUnitForProduct(index, value);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeleteButton(int index) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => controller.removeProductItem(index),
        style: TextButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
        ),
        child: const Text('Xoá'),
      ),
    );
  }

  Widget _buildAddProductButton() {
    return GestureDetector(
      onTap: () => controller.addProductItem(),
      child: DottedBorder(
        borderType: BorderType.RRect,
        radius: const Radius.circular(12),
        dashPattern: const [6, 4],
        color: AppColors.primary,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          alignment: Alignment.center,
          child: const Text(
            "Thêm sản phẩm +",
            style: TextStyle(color: AppColors.primary),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            offset: Offset(0, -2),
            blurRadius: 6,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      child: Row(
        children: [
          Expanded(
            child: ButtonWidget(
              title: 'Hủy',
              isActive: false,
              onPress: () => Get.back(),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ButtonWidget(
              title: 'Lưu',
              isActive: true,
              onPress: () => controller.savePurchaseRequest(),
            ),
          ),
        ],
      ),
    );
  }
}
