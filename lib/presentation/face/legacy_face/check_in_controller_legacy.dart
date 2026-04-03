import 'dart:io';
import 'package:base_getx/common/widget/error_popup.dart';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/location/attendance_location.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/presentation/account/account_controller.dart';
import 'package:base_getx/presentation/main/controller.dart';
import 'package:face_checkin_library/result/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:base_getx/core/models/user/face_recognition_result.dart';
import 'package:base_getx/core/repository/face_repo.dart';
import 'package:face_checkin_library/legacy_face/controllers/face_check_in_controller_legacy.dart';

class CheckInControllerLibrary extends GetxController {
  final guideText = ''.obs;
  final addressMap = ''.obs;
  final isNavigating = false.obs;
  final locations = <AttendanceLocation>[].obs;
  final _faceRepo = FaceRepository.call;
  var dbSelect = Injection.locator<PreferenceSource>();
  final mainController = MainController.call;
  late final AccountController accountController = AccountController();

  Position? cachedPosition;
  final currentPosition = Rxn<Position>();
  final listCompanyPosition = <AttendanceLocation>[];

  /// Check-in với face recognition
  Future<void> checkInFaceId(File crop, Position pos, BuildContext context) async {
    final result = await _faceRepo.checkIn(crop, pos.latitude, pos.longitude);

    _resetCameraToLivePreview();

    print("resultresultresultresult$result");

    // Xử lý theo code trả về
    switch (result!.code) {
      case 200:
        // Thành công
        if (result.data?.status == StatusFace.success) {
          EasyLoading.showToast(
            duration: const Duration(milliseconds: 5000),
            result.message ?? 'Chấm công thành công',
            toastPosition: EasyLoadingToastPosition.center,
          );
          await Future.delayed(const Duration(milliseconds: 5000));
          Get.back();
        }
        return;

      case 400:
        // Chưa đăng ký khuôn mặt → chuyển sang màn hình đăng ký
        if (result.data?.status == StatusFace.notRegister) {
          await _goToResult(context, crop, pos);
          return;
        }
        // Dữ liệu không hợp lệ
        showErrorDialog(result.message ?? 'Dữ liệu không hợp lệ');
        return;

      case 401:
        // Token hết hạn → logout
        showErrorDialog(
          'Phiên đăng nhập hết hạn, vui lòng đăng nhập lại',
          onConfirm: () {
            accountController.logout();
          },
        );
        return;

      case 403:
        // Không có quyền
        showErrorDialog('Bạn không có quyền thực hiện chức năng này');
        return;

      case 404:
        // Không tìm thấy khuôn mặt
        showErrorDialog('Không tìm thấy khuôn mặt trong hệ thống');
        return;

      case 0:
        // Không có Internet
        showErrorDialog('Không có kết nối Internet');
        return;

      case 408:
        // Timeout
        showErrorDialog('Hết thời gian kết nối, vui lòng thử lại');
        return;

      case 413:
        // File quá lớn
        showErrorDialog('File ảnh quá lớn');
        return;

      case 499:
        // Request bị hủy
        showErrorDialog('Yêu cầu bị hủy');
        return;

      default:
        // Các lỗi khác
        if (result.code >= 500) {
          showErrorDialog('Lỗi máy chủ, vui lòng thử lại sau');
        } else {
          showErrorDialog(result.message ?? 'Có lỗi xảy ra');
        }
        return;
    }
  }

  /// Chuyển đến màn hình đăng ký khuôn mặt
  Future<void> _goToResult(
    BuildContext context,
    File file,
    Position pos,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          frontImage: file,
          latitude: pos.latitude,
          longitude: pos.longitude,
          registerFaceId: (file) {
            registerFace(file, context);
          },
        ),
      ),
    ).then((v) {
      _resetCameraToLivePreview();
      isNavigating.value = false;
      guideText.value = 'Nhấn chụp để bắt đầu lại';
    });
  }

  /// Đăng ký khuôn mặt
  Future<void> registerFace(File file, BuildContext context) async {
    EasyLoading.show();

    final result = await _faceRepo.registerFace(file);

    EasyLoading.dismiss();

    _resetCameraToLivePreview();

    // Xử lý theo code trả về
    switch (result.code) {
      case 200:
        // Đăng ký thành công
        EasyLoading.showToast(
          result.message ?? "",
          toastPosition: EasyLoadingToastPosition.center,
          duration: const Duration(seconds: 3),
        );
        if (context.mounted) {
          Navigator.pop(context);
          await mainController.refreshFaceData();
          await Future.delayed(const Duration(milliseconds: 300));
          Get.back();
        }
        break;

      case 401:
        // Token hết hạn → logout
        EasyLoading.dismiss();
        showErrorDialog(
          'Phiên đăng nhập hết hạn, vui lòng đăng nhập lại',
          onConfirm: () {
            accountController.logout();
          },
        );
        break;

      case 403:
        // Không có quyền
        EasyLoading.showToast(
          'Bạn không có quyền thực hiện chức năng này',
          toastPosition: EasyLoadingToastPosition.center,
          duration: const Duration(seconds: 3),
        );
        break;

      case 0:
        // Không có Internet
        EasyLoading.showToast(
          'Không có kết nối Internet',
          toastPosition: EasyLoadingToastPosition.center,
          duration: const Duration(seconds: 3),
        );
        break;

      case 408:
        // Timeout
        EasyLoading.showToast(
          'Hết thời gian kết nối, vui lòng thử lại',
          toastPosition: EasyLoadingToastPosition.center,
          duration: const Duration(seconds: 3),
        );
        break;

      case 413:
        // File quá lớn
        EasyLoading.showToast(
          'File ảnh quá lớn (tối đa 10MB)',
          toastPosition: EasyLoadingToastPosition.center,
          duration: const Duration(seconds: 3),
        );
        break;

      default:
        // Các lỗi khác
        if (result.code >= 500) {
          EasyLoading.showToast(
            'Lỗi máy chủ, vui lòng thử lại sau',
            toastPosition: EasyLoadingToastPosition.center,
            duration: const Duration(seconds: 3),
          );
        } else {
          EasyLoading.showToast(
            result.message ?? 'Đăng ký thất bại',
            toastPosition: EasyLoadingToastPosition.center,
            duration: const Duration(seconds: 3),
          );
        }
        break;
    }
  }

  /// Load danh sách địa điểm chấm công
  Future<void> loadAttendanceLocations() async {
    final result = await _faceRepo.getAttendanceLocations();
    locations.value = result;
    listCompanyPosition.clear();
    listCompanyPosition.addAll(result);
  }

  void _resetCameraToLivePreview() {
    try {
      final faceController = Get.find<FaceCheckInLegacyController>();
      faceController.showLivePreview.value = true;
      faceController.capturedImagePath.value = null;
      faceController.isFaceValid.value = false;
    } catch (e) {
      debugPrint('Error resetting camera: $e');
    }
  }
}
