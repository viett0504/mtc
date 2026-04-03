import 'package:base_getx/presentation/asset_management/asset_inventory/controller/inventory_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_list_line/controllers/asset_inventory_list_line_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/model/asset_image.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/core/models/inventory/asset_scan_qr_updates.dart';
import 'package:base_getx/core/models/asset_lists/asset_condition.dart';

// Import các widgets đã tách
import 'package:base_getx/presentation/asset_management/asset_status_update/update_form/widgets/sections/inventory_info_card.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/update_form/widgets/sections/asset_info_section.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/update_form/widgets/sections/update_status_section.dart';

// Import các widgets chung
import 'package:base_getx/presentation/asset_management/asset_status_update/update_form/widgets/submit_button_section.dart';
import 'package:get/get.dart';

/// Widget chính hiển thị form cập nhật trạng thái tài sản.
class UpdateFormView extends StatelessWidget {
  // --- Parameters dữ liệu và callbacks ---
  final String? assetCode;
  final String? assetName;
  final AssetScanQrData? assetData;
  final AssetCondition? selectedCondition;
  final String? selectedOwner;
  final List<AssetImageModel> photos;
  final bool isSubmitting;
  final bool isValid;
  final ValueChanged<AssetCondition?> onConditionChanged;
  final ValueChanged<String?> onOwnerChanged;
  final VoidCallback onAddPhoto;
  final Function(int) onRemovePhoto;
  final Function(AssetImageModel, int) onPhotoTap;
  final VoidCallback onSubmit;
  // ---------------------------------------

  const UpdateFormView({
    super.key,
    this.assetCode,
    this.assetName,
    this.assetData,
    this.selectedCondition,
    this.selectedOwner,
    required this.photos,
    required this.isSubmitting,
    required this.isValid,
    required this.onConditionChanged,
    required this.onOwnerChanged,
    required this.onAddPhoto,
    required this.onRemovePhoto,
    required this.onPhotoTap,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Phần cuộn chính của Form
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Thông tin phiếu kiểm kê
                if (assetData != null) ...[
                  InventoryInfoCard(assetData: assetData!),
                  const SizedBox(height: 20),
                ],

                // 2. Thông tin tài sản và Trạng thái hiện tại
                AssetInfoSection(
                  assetData: assetData,
                  assetCode: assetCode,
                  assetName: assetName,
                ),

                const SizedBox(height: 24),
                // 3. Cập nhật tình trạng
                UpdateStatusSection(
                  selectedCondition: selectedCondition,
                  selectedOwner: selectedOwner,
                  photos: photos,
                  onConditionChanged: onConditionChanged,
                  onOwnerChanged: onOwnerChanged,
                  onAddPhoto: onAddPhoto,
                  onRemovePhoto: onRemovePhoto,
                  onPhotoTap: onPhotoTap,
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),

        selectedCondition != AssetCondition.excess
        ? SubmitButtonSection(
          isSubmitting: isSubmitting,
          isValid: isValid,
          onSubmit: onSubmit,
          )
        : Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: ButtonWidget(
              title: 'Xác nhận',
              isActive: true,
              onPress: () async {
                Get.back();
                if(Get.isRegistered<AssetInventoryListLineController>()) {
                  final c = Get.find<AssetInventoryListLineController>();
                  final id = c.inventoryId;
                  if (id != null && id.toString().isNotEmpty) {
                    await c.fetchInventoryLines(id);
                  }
                }
                await Future.delayed(const Duration(milliseconds: 500));
              },
            ),
          ),
        ),
      ],
    );
  }
}
