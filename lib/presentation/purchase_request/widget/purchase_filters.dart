import 'package:base_getx/presentation/purchase_request/purchase_request_controller.dart';
import 'package:base_getx/presentation/purchase_request/widget/purchase_dropdown_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PurchaseFilters extends StatelessWidget {
  final PurchaseRequestController controller;
  final bool? isMyPurchaseRequest;

  const PurchaseFilters({
    super.key,
    required this.controller,
    required this.isMyPurchaseRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Obx(() => _buildDropdownFromMap(
                label: 'Trạng thái',
                selectedKey: controller.selectedStatus.value,
                map: controller.statusMap,
                onSelected: (key) {
                  controller.selectedStatus.value = key;
                  controller.getListMyPurchase(
                    isMyRequest: isMyPurchaseRequest,
                    isRefresh: true,
                  );
                },
              )),
          const SizedBox(width: 10),
          Obx(() => _buildDropdownFromMap(
                label: 'Phòng ban',
                selectedKey: controller.selectedDepartmentId.value,
                map: controller.departmentMap,
                onSelected: (key) {
                  controller.selectedDepartmentId.value = key;
                  controller.getListMyPurchase(
                    isMyRequest: isMyPurchaseRequest,
                    isRefresh: true,
                  );
                },
              )),
        ],
      ),
    );
  }

  Widget _buildDropdownFromMap({
    required String label,
    required String selectedKey,
    required Map<String, String> map,
    required Function(String key) onSelected,
  }) {
    final currentLabel = map[selectedKey] ?? '';

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => showDropdownBottomSheet(
              title: label,
              options: map.values.toSet().toList(),
              selected: currentLabel,
              onSelected: (selectedLabel) {
                final selectedKey = map.entries
                    .firstWhere(
                      (e) => e.value == selectedLabel,
                      orElse: () => const MapEntry('', 'Tất cả'),
                    )
                    .key;
                onSelected(selectedKey);
              },
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(currentLabel, style: const TextStyle(fontSize: 14)),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
