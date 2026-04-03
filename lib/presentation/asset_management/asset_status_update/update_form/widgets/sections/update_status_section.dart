import 'package:base_getx/presentation/asset_management/asset_status_update/model/asset_image.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/core/models/asset_lists/asset_condition.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/widgets_update/status_dropdown.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/widgets_update/owner_dropdown.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/widgets_update/photo_grid.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/update_form/widgets/_validation_hint.dart';

/// Widget chứa toàn bộ phần cập nhật tình trạng tài sản.
class UpdateStatusSection extends StatelessWidget {
  final AssetCondition? selectedCondition;
  final String? selectedOwner;
  final List<AssetImageModel> photos;
  final ValueChanged<AssetCondition?> onConditionChanged;
  final ValueChanged<String?> onOwnerChanged;
  final VoidCallback onAddPhoto;
  final Function(int) onRemovePhoto;
  final Function(AssetImageModel, int) onPhotoTap;
  const UpdateStatusSection({
    super.key,
    required this.selectedCondition,
    required this.selectedOwner,
    required this.photos,
    required this.onConditionChanged,
    required this.onOwnerChanged,
    required this.onAddPhoto,
    required this.onRemovePhoto,
    required this.onPhotoTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'CẬP NHẬT TÌNH TRẠNG',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF757575),
          ),
        ),
        const SizedBox(height: 12),

        StatusDropdown(
          selectedCondition: selectedCondition,
          onChanged: onConditionChanged,
        ),

        // Gợi ý khi chưa chọn tình trạng
        if (selectedCondition == null)
          const ValidationHint(
            text: 'Vui lòng chọn tình trạng tài sản',
            icon: Icons.info_outline,
          ),

        // Hiển thị OwnerDropdown khi chọn tình trạng 'excess'
        // if (selectedCondition == AssetCondition.excess) ...[
        //   const SizedBox(height: 16),
        //   OwnerDropdown(
        //     selectedOwner: selectedOwner,
        //     onChanged: onOwnerChanged,
        //   ),
        //   // Gợi ý khi chưa chọn đơn vị sở hữu
        //   if (selectedOwner == null || selectedOwner!.isEmpty)
        //     const ValidationHint(
        //       text: 'Vui lòng chọn đơn vị sở hữu',
        //       icon: Icons.warning_amber_rounded,
        //     ),
        // ],

        // Hiển thị PhotoGrid khi chọn tình trạng 'damaged'
        if (selectedCondition == AssetCondition.damaged) ...[
          const SizedBox(height: 16),
          PhotoGrid(
            photos: photos,
            onAddPhoto: onAddPhoto,
            onRemovePhoto: onRemovePhoto,
            onPhotoTap: onPhotoTap,
          ),
          // Gợi ý khi chưa có ảnh
          if (photos.isEmpty)
            const ValidationHint(
              text: 'Vui lòng chụp ảnh tài sản bị hỏng',
              icon: Icons.camera_alt_outlined,
            ),
        ],
      ],
    );
  }
}
