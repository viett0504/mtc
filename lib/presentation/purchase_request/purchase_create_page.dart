import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:get/get.dart';

class PurchaseCreatePage extends StatefulWidget {
  const PurchaseCreatePage({super.key});

  @override
  State<PurchaseCreatePage> createState() => _PurchaseCreatePageState();
}

class _PurchaseCreatePageState extends State<PurchaseCreatePage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  
  // New controllers for fields that were leaky
  final TextEditingController purposeController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController approverController = TextEditingController();
  final TextEditingController priorityController = TextEditingController();

  String selectedQuantityUnit = 'Cái';
  final List<String> unitOptions = ['Cái', 'Bộ', 'Chiếc'];

  @override
  void dispose() {
    titleController.dispose();
    productNameController.dispose();
    quantityController.dispose();
    descriptionController.dispose();
    purposeController.dispose();
    departmentController.dispose();
    approverController.dispose();
    priorityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar('Thêm mới đề xuất mua hàng'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Thông tin chung'),
            const SizedBox(height: 10),
            _label('Mã đề xuất', isValid: false),
            SizedBox(width: double.infinity, child: _disabledBox('11111')),
            const SizedBox(height: 10),
            _label('Trạng thái', isValid: false),
            SizedBox(width: double.infinity, child: _disabledBox('Chờ duyệt')),
            _buildLabeledField(
              'Tiêu đề',
              controller: titleController,
              hint: 'Nhập tiêu đề',
            ),
            _buildLabeledField(
              'Mục đích đề xuất',
              controller: purposeController,
              hint: 'Nhập mục đích đề xuất',
            ),
            _buildLabeledField(
              'Phòng ban yêu cầu',
              controller: departmentController,
              hint: 'Tìm kiếm phòng ban yêu cầu',
            ),
            _buildLabeledField('Người duyệt', controller: approverController, hint: 'Người phê duyệt'),
            _buildLabeledField('Mức độ ưu tiên', controller: priorityController, hint: 'Người phê duyệt'),
            const SizedBox(height: 16),
            _buildSectionTitle('Danh sách sản phẩm'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildLabeledField(
                    'Tên sản phẩm*',
                    controller: productNameController,
                    hint: 'Nhập tên sản phẩm',
                  ),
                  _buildQuantityRow(),
                  _buildLabeledField(
                    'Mô tả',
                    controller: descriptionController,
                    hint: 'Nhập mô tả',
                  ),
                  const SizedBox(height: 10),
                  _buildDeleteButton(),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildAddProductButton(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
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
                onPress: () async {
                  Get.back();
                },
              ),
            ),
            const SizedBox(
              width: 16,
            ),
            Expanded(
              child: ButtonWidget(
                title: 'Lưu',
                isActive: true,
                onPress: () async {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, {bool? isValid = true}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(
              width: 5,
            ),
            (isValid ?? false) ? const Text('*', style: TextStyle(color: Colors.red)) : const SizedBox(),
          ],
        ),
      );

  Widget _disabledBox(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text, style: const TextStyle(color: Colors.grey)),
      );

  Widget _inputField({
    required TextEditingController controller,
    String? hint,
    required VoidCallback onChanged,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onChanged: (_) => onChanged(),
      inputFormatters: [LengthLimitingTextInputFormatter(100)],
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.background, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildLabeledField(
    String label, {
    TextEditingController? controller,
    String? hint,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        _inputField(
          controller: controller ?? TextEditingController(), // Still uses a fallback if someone forgets, but we updated all callers
          hint: hint,
          onChanged: () {},
          readOnly: readOnly,
        ),
      ],
    );
  }

  Widget _buildQuantityRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const Text("Số lượng*", style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _inputField(
                controller: quantityController,
                hint: "0",
                onChanged: () {},
              ),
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
                  value: selectedQuantityUnit,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: unitOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedQuantityUnit = value;
                      });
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

  Widget _buildDeleteButton() {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: _showDeleteDialog,
        style: TextButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        ),
        child: const Text('Xoá'),
      ),
    );
  }

  Widget _buildAddProductButton() {
    return GestureDetector(
      onTap: () {},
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

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Thông báo"),
        content: const Text("Bạn có chắc chắn muốn xoá sản phẩm này?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Huỷ"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                productNameController.clear();
                quantityController.clear();
                descriptionController.clear();
              });
            },
            child: const Text("Xác nhận"),
          ),
        ],
      ),
    );
  }
}
