import 'dart:io';
import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/common/widget/snackbar_utils.dart';
import 'package:base_getx/core/models/asset_lists/asset_condition.dart';
import 'package:base_getx/core/models/inventory/asset_scan_qr_updates.dart';
import 'package:base_getx/core/repository/asset_inventory_sheet.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/controller/inventory_detail_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_list_line/controllers/asset_inventory_list_line_controller.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/model/asset_image.dart';
import 'package:base_getx/presentation/in_out/hour_edit/widget/image_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class AssetStatusUpdateController extends GetxController {
  final AssetInventorySheetRepository _repository = AssetInventorySheetRepository.call;
  final ImagePicker _imagePicker = ImagePicker();
  final listController = Get.find<AssetInventoryListLineController>();

  // Scanner
  late MobileScannerController scannerController;

  // Observable variables
  final RxBool isScanned = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isTorchOn = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;


  late final assetCode = scannedAsset.value?.assetCode.trim() ?? '';

  // Scanned asset data
  final Rx<AssetScanQrData?> scannedAsset = Rx<AssetScanQrData?>(null);

  // Form data
  final Rx<AssetCondition?> selectedCondition = Rx<AssetCondition?>(null);
  final RxString selectedOwner = ''.obs;
  final RxList<AssetImageModel> photos = <AssetImageModel>[].obs;

  // Inventory ID
  int inventoryId = 0;
  String dvsh = '';

  @override
  void onInit() {
    super.onInit();
    scannerController = MobileScannerController();

    inventoryId = Get.find<InventoryDetailController>().selectedInventoryValue.value;

  }

  @override
  void onClose() {
    scannerController.dispose();
    super.onClose();
  }

  String _normalizeName(String s) =>
      s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');


  String _norm(dynamic v) => (v == null || v == false) ? '' : v.toString().trim().toLowerCase();

  bool _isAlreadyInventoried(dynamic line) {
    try {
      return (line.state ?? '') != 'not_inventoried';
    } catch (_) {
      return false;
    }
  }

  dynamic _findLineByAssetCode(String assetCode) {
    final target = _norm(assetCode);
    for (final line in listController.inventoryLines) {
      final lineCode = _norm((line as dynamic).assetCode); // đổi nếu tên field khác
      if (lineCode.isNotEmpty && lineCode == target) return line;
    }
    return null;
  }

  /// Validate form
  bool get isValid {
    if (selectedCondition.value == null) return false;
    if (selectedCondition.value == AssetCondition.damaged && photos.isEmpty) {
      return false;
    }
    // if (selectedCondition.value == AssetCondition.excess && selectedOwner.value.isEmpty) {
    //   return false;
    // }
    return true;
  }

  /// Handle QR code detection
  Future<void> onDetect(BarcodeCapture capture) async {
    if (isScanned.value || isLoading.value) return;

    final barcode = capture.barcodes.first;
    final String? code = barcode.rawValue;

    if (code == null || code.isEmpty) {
      SnackbarUtils.showError('Mã QR không hợp lệ');
      return;
    }

    await scanAssetQrCode(code);
  }

  /// Scan asset QR code
  Future<void> scanAssetQrCode(String assetCode) async {
    if (inventoryId == 0) {
      SnackbarUtils.showError('Không tìm thấy phiếu kiểm kê');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final assetData = await _repository.scanAssetQrCode(inventoryId, assetCode);

      if (assetData.id == null || assetData.assetCode.trim().isEmpty) {
        SnackbarUtils.showError('Không tìm thấy tài sản hoặc mã QR không hợp lệ');
        resetScan();
        return;
      }

      final existedLine = _findLineByAssetCode(assetData.assetCode);

      // Quet lai tai san da co trong phieu
      if (existedLine != null && _isAlreadyInventoried(existedLine)) {
        scannerController.stop();

        final bool? isUpdate = await showDuplicateScanDialog();
        if (isUpdate == true) {
          scannedAsset.value = assetData;
          isScanned.value = true;
          SnackbarUtils.showSuccess('Tài sản đã kiểm kê - bạn có thể cập nhật trạng thái');
        } else {
          resetScan();
        }
        return;
      }


      scannedAsset.value = assetData;
      isScanned.value = true;
      scannerController.stop();

      SnackbarUtils.showSuccess('Đã quét mã tài sản: ${assetData.assetName}');
    } catch (e, st) {
      print('[QR] error: $e');
      print(st);
      errorMessage.value = e.toString();
      SnackbarUtils.showError('Không tìm thấy tài sản hoặc mã QR không hợp lệ');
    } finally {
      isLoading.value = false;
    }
  }


  /// Reset scan
  void resetScan() {
    isScanned.value = false;
    scannedAsset.value = null;
    selectedCondition.value = null;
    selectedOwner.value = '';
    photos.clear();
    isTorchOn.value = false;
    errorMessage.value = '';
    scannerController.start();
  }

  /// Toggle torch
  void toggleTorch() {
    scannerController.toggleTorch();
    isTorchOn.value = !isTorchOn.value;
  }

  /// Update condition
  void updateCondition(AssetCondition? condition) {
    selectedCondition.value = condition;

    // Clear photos if not damaged
    if (condition != AssetCondition.damaged) {
      photos.clear();
    }

    // Clear owner if not excess
    // if (condition != AssetCondition.excess) {
    //   selectedOwner.value = '';
    // }
  }

  /// Update owner - FIX: Thay đổi từ String sang String? để khớp với ValueChanged<String?>
  void updateOwner(String? owner) {
    selectedOwner.value = owner ?? '';
  }

  /// Kiểm tra và yêu cầu quyền camera
  Future<bool> _checkCameraPermission() async {
    final status = await Permission.camera.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.camera.request();
      return result.isGranted;
    }

    if (status.isPermanentlyDenied) {
      await _showPermissionDialog(
        'Quyền Camera',
        'Ứng dụng cần quyền truy cập camera để chụp ảnh. Vui lòng cấp quyền trong cài đặt.',
      );
      return false;
    }

    return false;
  }

  /// Kiểm tra và yêu cầu quyền thư viện ảnh
  Future<bool> _checkPhotosPermission() async {
    final status = await Permission.photos.status;

    if (status.isGranted || status.isLimited) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.photos.request();
      return result.isGranted || result.isLimited;
    }

    if (status.isPermanentlyDenied) {
      await _showPermissionDialog(
        'Quyền Thư viện ảnh',
        'Ứng dụng cần quyền truy cập thư viện ảnh. Vui lòng cấp quyền trong cài đặt.',
      );
      return false;
    }

    return false;
  }

  /// Hiển thị dialog yêu cầu mở cài đặt
  Future<void> _showPermissionDialog(String title, String message) async {
    await Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              openAppSettings();
            },
            child: const Text('Mở cài đặt'),
          ),
        ],
      ),
    );
  }

  /// Hiển thị bottom sheet chọn nguồn ảnh
  Future<void> showImageSourcePicker() async {
    await Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Chọn ảnh',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 20),

            // Camera option
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF1976D2)),
              title: const Text('Chụp ảnh'),
              onTap: () {
                Get.back();
                pickImageFromCamera();
              },
            ),

            // Gallery option
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF1976D2)),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Get.back();
                pickImageFromGallery();
              },
            ),

            const SizedBox(height: 10),

            // Cancel button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Hủy'),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// Chụp ảnh từ camera
  Future<void> pickImageFromCamera() async {
    try {
      // Kiểm tra quyền
      final hasPermission = await _checkCameraPermission();
      if (!hasPermission) {
        return;
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (image != null) {
        await _processPickedImage(image);
      }
    } catch (e) {
      SnackbarUtils.showError('Không thể chụp ảnh. Vui lòng thử lại.');
    }
  }

  /// Chọn ảnh từ thư viện
  Future<void> pickImageFromGallery() async {
    try {
      // Kiểm tra quyền
      final hasPermission = await _checkPhotosPermission();
      if (!hasPermission) {
        return;
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (image != null) {
        await _processPickedImage(image);
      }
    } catch (e) {
      SnackbarUtils.showError('Không thể chọn ảnh. Vui lòng thử lại.');
    }
  }

  Future<void> _processPickedImage(XFile image) async {
    try {
      isLoading.value = true;

      final file = File(image.path);
      final assetImage = await AssetImageModel.fromFile(file);

      photos.add(assetImage);

      SnackbarUtils.showSuccess('Đã thêm ảnh');
    } catch (e) {
      SnackbarUtils.showError('Không thể xử lý ảnh. Vui lòng thử lại.');
    } finally {
      isLoading.value = false;
    }
  }

  void removePhoto(int index) {
    if (index >= 0 && index < photos.length) {
      photos.removeAt(index);
      SnackbarUtils.showSuccess('Đã xóa ảnh');
    }
  }

  void viewPhoto(
    AssetImageModel photo,
    int initialIndex,
  ) {
    if (photo.file != null) {
      ImagePreviewDialog.show(
        Get.context!,
        currentIndex: initialIndex,
        xFileImages: photos.map((e) => XFile(e.file!.path)).toList(),
      );
    }
  }

  Future<void> submitForm() async {
    if (!isValid || isSubmitting.value) return;

    try {
      isSubmitting.value = true;

      final Map<String, dynamic> requestData = {
        'state': _getStateValue(selectedCondition.value!),
      };

      if (selectedCondition.value == AssetCondition.damaged && photos.isNotEmpty) {
        requestData['inventory_image_ids'] = photos.map((e) => e.toJson()).toList();
      }

      await _repository.updateAssetStatus(scannedAsset.value!.id!, requestData);

      SnackbarUtils.showSuccess('Đã cập nhật tình trạng tài sản');

      await Future.delayed(const Duration(milliseconds: 600));
      Get.back();

      // ✅ chỉ refresh danh sách khi tài sản trong phiếu
      await Future.delayed(const Duration(milliseconds: 1500));
      await listController.refreshData();

      Get.back();
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      SnackbarUtils.showError(msg);
    } finally {
      isSubmitting.value = false;
    }
  }


  /// Chuyển đổi AssetCondition sang state value cho API
  String _getStateValue(AssetCondition condition) {
    switch (condition) {
      case AssetCondition.working:
        return 'in_use';
      case AssetCondition.damaged:
        return 'damaged';
      case AssetCondition.excess:
        return 'excess';
    }
  }

  Future<bool?> showDuplicateScanDialog() {
    return Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 22),
              SvgPicture.asset(
                Assets.images.logoWarning.path,
                width: 40,
                height: 40,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(fontSize: 17, color: Colors.black),
                    children: [
                      TextSpan(text: 'Mã đã được kiểm kê. Bạn muốn'),
                      TextSpan(text: '\ncập nhật trạng thái', style: TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(text: ' hay '),
                      TextSpan(text: 'quét tiếp', style: TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(text: ' tài sản khác ?'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, color: Color(0xFFE0E0E0)),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24)),
                      onTap: () => Get.back(result: true), // Cập nhật
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text(
                            'Cập nhật',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400, color: Color(0xFFBDBDBD)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 58, color: const Color(0xFFE0E0E0)),
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(bottomRight: Radius.circular(24)),
                      onTap: () => Get.back(result: false), // Quét tiếp
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text(
                            'Quét tiếp',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400, color: Color(0xFF8D4B3B)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}
