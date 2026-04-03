import 'dart:io';
import 'package:base_getx/common/widget/error_popup.dart';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/location/attendance_location.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/presentation/account/account_controller.dart';
import 'package:base_getx/presentation/main/controller.dart';
import 'package:face_checkin_library/new_face/controllers/face_check_in_controller.dart';
import 'package:face_checkin_library/result/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:base_getx/core/models/user/face_recognition_result.dart';
import 'package:base_getx/core/repository/face_repo.dart';

class CheckInController extends GetxController {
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
  Future<void> checkInFaceId(File crop, Position pos, BuildContext context) async {
    final result = await _faceRepo.checkIn(crop, pos.latitude, pos.longitude);
    _resetCameraToLivePreview();

    switch (result!.code) {
      case 200:
        if (result.data?.status == StatusFace.success) {
          if (EasyLoading.instance.w != null) {
            EasyLoading.showToast(
              duration: const Duration(milliseconds: 5000),
              result.message ?? 'Chấm công thành công',
              toastPosition: EasyLoadingToastPosition.center,
            );
          }
          await Future.delayed(const Duration(milliseconds: 5000));
          Get.back();
        }
        return;

      case 400:
        if (result.data?.status == StatusFace.notRegister) {
          await _goToResult(context, crop, pos);
          return;
        }
        showErrorDialog(result.message ?? 'Dữ liệu không hợp lệ');
        return;

      case 401:
        showErrorDialog(
          'Phiên đăng nhập hết hạn, vui lòng đăng nhập lại',
          onConfirm: () {
            accountController.logout();
          },
        );
        return;
      case 403:
        showErrorDialog('Bạn không có quyền thực hiện chức năng này');
        return;
      case 404:
        showErrorDialog('Không tìm thấy khuôn mặt trong hệ thống');
        return;
      case 0:
        showErrorDialog('Không có kết nối Internet');
        return;
      case 408:
        showErrorDialog('Hết thời gian kết nối, vui lòng thử lại');
        return;
      case 413:
        showErrorDialog('File ảnh quá lớn');
        return;
      case 499:
        showErrorDialog('Yêu cầu bị hủy');
        return;
      default:
        if (result.code >= 500) {
          showErrorDialog('Lỗi máy chủ, vui lòng thử lại sau');
        } else {
          showErrorDialog(result.message ?? 'Có lỗi xảy ra');
        }
        return;
    }
  }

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

  Future<void> registerFace(File file, BuildContext context) async {
    if (EasyLoading.instance.w != null) EasyLoading.show();
    final result = await _faceRepo.registerFace(file);
    if (EasyLoading.instance.w != null) EasyLoading.dismiss();
    _resetCameraToLivePreview();
    switch (result.code) {
      case 200:
        if (EasyLoading.instance.w != null) {
          EasyLoading.showToast(
            result.message ?? "",
            toastPosition: EasyLoadingToastPosition.center,
            duration: const Duration(seconds: 3),
          );
        }
        if (context.mounted) {
          Navigator.pop(context);
          await mainController.refreshFaceData();
          await Future.delayed(const Duration(milliseconds: 300));
          Get.back();
        }
        break;

      case 401:
        if (EasyLoading.instance.w != null) EasyLoading.dismiss();
        showErrorDialog(
          'Phiên đăng nhập hết hạn, vui lòng đăng nhập lại',
          onConfirm: () {
            accountController.logout();
          },
        );
        break;

      case 403:
        if (EasyLoading.instance.w != null) {
          EasyLoading.showToast(
            'Bạn không có quyền thực hiện chức năng này',
            toastPosition: EasyLoadingToastPosition.center,
            duration: const Duration(seconds: 3),
          );
        }
        break;

      case 0:
        if (EasyLoading.instance.w != null) {
          EasyLoading.showToast(
            'Không có kết nối Internet',
            toastPosition: EasyLoadingToastPosition.center,
            duration: const Duration(seconds: 3),
          );
        }
        break;
      case 408:
        if (EasyLoading.instance.w != null) {
          EasyLoading.showToast(
            'Hết thời gian kết nối, vui lòng thử lại',
            toastPosition: EasyLoadingToastPosition.center,
            duration: const Duration(seconds: 3),
          );
        }
        break;

      case 413:
        if (EasyLoading.instance.w != null) {
          EasyLoading.showToast(
            'File ảnh quá lớn (tối đa 10MB)',
            toastPosition: EasyLoadingToastPosition.center,
            duration: const Duration(seconds: 3),
          );
        }
        break;

      default:
        if (result.code >= 500) {
          if (EasyLoading.instance.w != null) {
            EasyLoading.showToast(
              'Lỗi máy chủ, vui lòng thử lại sau',
              toastPosition: EasyLoadingToastPosition.center,
              duration: const Duration(seconds: 3),
            );
          }
        } else {
          if (EasyLoading.instance.w != null) {
            EasyLoading.showToast(
              result.message ?? 'Đăng ký thất bại',
              toastPosition: EasyLoadingToastPosition.center,
              duration: const Duration(seconds: 3),
            );
          }
        }
        break;
    }
  }

  Future<void> loadAttendanceLocations() async {
    final result = await _faceRepo.getAttendanceLocations();
    locations.value = result;
    listCompanyPosition.clear();
    listCompanyPosition.addAll(result);
  }

  void _resetCameraToLivePreview() {
    try {
      final faceController = Get.find<FaceCheckInController>();
      faceController.showLivePreview.value = true;
      faceController.capturedImagePath.value = null;
      faceController.isFaceValid.value = false;
      final cam = faceController.cameraCtrl.value;
      if (cam != null && cam.value.isInitialized) {
        faceController.startRealtimeFaceValidation(cam);
      }
    } catch (e) {}
  }
}
