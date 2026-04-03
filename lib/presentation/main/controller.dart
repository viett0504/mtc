import 'dart:convert';
import 'dart:typed_data';

import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/image_face/face_response.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/face_image_repository.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainController extends GetxController {
  static MainController get call => Get.find();

  UserRepository get _userRepo => UserRepository.call;
  FaceImageRepository get _faceImageRepository => FaceImageRepository.call;

  // ==================== STATE MANAGEMENT ====================
  final _index = RxInt(0);
  final _userImg = RxString('');
  final userImgBytes = Rxn<Uint8List>();
  final _faceData = Rxn<FaceRegistrationResponse>();
  final userCheckChangePassword = UserCheckChangePassword().obs;
  
  Worker? _passwordWorker;

  // Loading states
  final isLoadingInitialData = true.obs;
  final isRefreshing = false.obs;

  // ==================== GETTERS ====================
  int get index => _index.value;
  String get userImg => _userImg.value;
  RxInt get indexRx => _index;
  FaceRegistrationResponse? get faceData => _faceData.value;

  final _routes = [Routes.home, Routes.account];

  // ==================== LIFECYCLE ====================
  @override
  void onInit() {
    super.onInit();
    _initializeApp();
    _setupWorkers();
  }

  void _setupWorkers() {
    _passwordWorker = ever<UserCheckChangePassword>(
      userCheckChangePassword,
      (_) => _handlePasswordChange(),
    );
  }

  void _handlePasswordChange() {
    final context = Get.context;
    if (context != null) {
      checkMustChangePassword(context: context);
    }
  }

  // ==================== INITIALIZATION ====================
  /// Khởi tạo dữ liệu song song để tối ưu performance
  Future<void> _initializeApp() async {
    try {
      isLoadingInitialData.value = true;

      // Chạy song song các API calls độc lập
      await Future.wait(
        [
          _loadUserData(),
          _loadFaceData(),
        ],
        eagerError: false,
      ); // Không throw lỗi ngay, cho phép các task khác hoàn thành
    } catch (e) {
      // Có thể show snackbar hoặc retry dialog
    } finally {
      isLoadingInitialData.value = false;
    }
  }

  /// Load user data (avatar + password check)
  Future<void> _loadUserData() async {
    try {
      // Chạy song song 2 API calls liên quan đến user
      await Future.wait([
        _getUserImg(),
        _getUserCheckChangePassword(),
      ]);
    } catch (e) {
      debugPrint('Error loading user data: $e');
      // Không throw để không block các API khác
    }
  }

  /// Load face registration data
  Future<void> _loadFaceData() async {
    try {
      final result = await _faceImageRepository.faceImage();
      _faceData.value = result;
    } catch (e) {
      _faceData.value = null;
    }
  }

  // ==================== USER DATA ====================
  Future<void> _getUserImg() async {
    try {
      _userImg.value = _userRepo.userImg;
      if (_userImg.value.isNotEmpty) {
        try {
          userImgBytes.value = base64Decode(_userImg.value);
        } catch (e) {
          debugPrint('Error decoding user image: $e');
          userImgBytes.value = null;
        }
      } else {
        userImgBytes.value = null;
      }
    } catch (e) {
      debugPrint(' Error getting user image: $e');
      _userImg.value = '';
      userImgBytes.value = null;
    }
  }

  Future<void> _getUserCheckChangePassword() async {
    try {
      userCheckChangePassword.value = await _userRepo.getUserInfoCheckChangePassword();
    } catch (e) {
      userCheckChangePassword.value = UserCheckChangePassword();
    }
  }

  // ==================== PUBLIC METHODS ====================
  /// Chuyển tab
  String navigateTo(int toIndex) {
    _index.value = toIndex;
    return _routes[toIndex];
  }

  /// Refresh tất cả dữ liệu
  Future<void> refreshAllData() async {
    if (isRefreshing.value) return;
    try {
      isRefreshing.value = true;
      await _initializeApp();

      _showSnackbar(
        message: 'Đã cập nhật dữ liệu',
        color: Colors.green,
      );
    } catch (e) {
      _showSnackbar(
        message: 'Không thể cập nhật dữ liệu',
        color: Colors.red,
      );
    } finally {
      isRefreshing.value = false;
    }
  }

  void _showSnackbar({required String message, required Color color}) {
    if (!Get.testMode) {
      Get.showSnackbar(
        GetSnackBar(
          message: message,
          duration: const Duration(seconds: 2),
          backgroundColor: color,
        ),
      );
    }
  }

  /// Refresh chỉ face data (dùng sau khi đăng ký khuôn mặt)
  Future<void> refreshFaceData() async {
    try {
      await _loadFaceData();
    } catch (e) {
      debugPrint(' Error refreshing face data: $e');
    }
  }

  /// Refresh chỉ user data
  Future<void> refreshUserData() async {
    try {
      await _loadUserData();
    } catch (e) {
      debugPrint(' Error refreshing user data: $e');
    }
  }

  /// Kiểm tra và hiển thị dialog đổi mật khẩu bắt buộc
  Future<void> checkMustChangePassword({required BuildContext context}) async {
    final mustChange = userCheckChangePassword.value.userIdGraphData?.mustChangePassword ?? true;

    if (!mustChange) {
      final lockDate = userCheckChangePassword.value.userIdGraphData?.lockChangePasswordTime.fromDateString() ?? "";

      CustomDialog.showMustChangePasswordDialog(
        context: context,
        dateLockAccount: lockDate,
      );
    }
  }

  // ==================== CLEANUP ====================
  @override
  void onClose() {
    _passwordWorker?.dispose();
    super.onClose();
  }
}
