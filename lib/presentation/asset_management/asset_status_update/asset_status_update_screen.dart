import 'package:base_getx/presentation/asset_management/asset_status_update/controllers/asset_status_update_controllers.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/qr_scanner/qr_scanner_view.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/update_form/update_form_view.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/config/style/app_colors.dart';

class AssetStatusUpdateScreen extends StatefulWidget {
  const AssetStatusUpdateScreen({super.key});

  @override
  State<AssetStatusUpdateScreen> createState() => _AssetStatusUpdateScreenState();
}

class _AssetStatusUpdateScreenState extends State<AssetStatusUpdateScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  late Animation<double> _fadeAnimation;

  final controller = Get.put(AssetStatusUpdateController());

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: false);

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: controller.isScanned.value ? const Color(0xFFF8F9FA) : Colors.black,
        appBar: controller.isScanned.value
            ? CustomAppBar(
                'Cập nhật tình trạng',
                actions: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: AppColors.background,
                        size: 24,
                      ),
                    ),
                    onPressed: controller.resetScan,
                    tooltip: 'Quét lại',
                  ),
                  const SizedBox(width: 8),
                ],
              )
            : null,
        body: controller.isScanned.value
            ? UpdateFormView(
                assetData: controller.scannedAsset.value,
                assetCode: controller.scannedAsset.value?.assetCode,
                assetName: controller.scannedAsset.value?.assetName,
                selectedCondition: controller.selectedCondition.value,
                selectedOwner: controller.selectedOwner.value,
                photos: controller.photos,
                isSubmitting: controller.isSubmitting.value,
                isValid: controller.isValid,
                onConditionChanged: controller.updateCondition,
                onOwnerChanged: controller.updateOwner,
                onAddPhoto: controller.showImageSourcePicker, // Hiển thị bottom sheet chọn nguồn
                onRemovePhoto: controller.removePhoto,
                onPhotoTap: controller.viewPhoto, // Xem ảnh fullscreen
                onSubmit: controller.submitForm,
              )
            : QrScannerView(
                scannerController: controller.scannerController,
                animation: _animation,
                fadeAnimation: _fadeAnimation,
                isTorchOn: controller.isTorchOn.value,
                isLoading: controller.isLoading.value,
                onDetect: controller.onDetect,
                onToggleTorch: controller.toggleTorch,
                onBack: () => Get.back(),
              ),
      ),
    );
  }
}
