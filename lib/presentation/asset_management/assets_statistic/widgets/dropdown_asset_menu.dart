import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/asset_report/asset_report_items_model.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/controller/asset_statistic_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DropDownAsset extends StatelessWidget {
  final List<AssetsType> items;

  const DropDownAsset({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final AssetStatisticController controller = Get.find();

    // Đặt giá trị mặc định là item đầu tiên nếu selectedType rỗng
    if (controller.selectedType.value.isEmpty && items.isNotEmpty) {
      controller.selectedType.value = items.first.key ?? '';
    }

    return Obx(() {
      String selectedValue = controller.selectedType.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Lọc theo', style: TextStyles.caption2),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              value: selectedValue,
              items: items.map((AssetsType asset) {
                final isSelected = asset.key == selectedValue;
                return DropdownMenuItem<String>(
                  value: asset.key,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFFEE2E2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      asset.value ?? '',
                      style: TextStyles.caption2.copyWith(
                        color: isSelected ? const Color(0xFF8D2929) : const Color(0xFF0D1017),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),

              selectedItemBuilder: (context) {
                return items.map((AssetsType item) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item.value ?? '',
                      style: TextStyles.caption2.copyWith(color: const Color(0xFF0D1017)),
                    ),
                  );
                }).toList();
              },

              onChanged: (value) async {
                if (value != null) {
                  controller.selectedType.value = value;
                  await controller.getData(value);
                }
              },

              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              icon: const Icon(Icons.arrow_drop_down),
            ),
          ),
        ],
      );
    });
  }
}
