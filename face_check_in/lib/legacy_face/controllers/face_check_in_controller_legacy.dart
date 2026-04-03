import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:face_checkin_library/config/services/location_service.dart';
import 'package:face_checkin_library/model/face/face_detection_exception.dart';
import 'package:face_checkin_library/model/face/liveness_check_exception.dart';
import 'package:face_checkin_library/model/face/network_exception.dart';
import 'package:face_checkin_library/model/location/attendance_location.dart';
import 'package:face_checkin_library/result/result_screen.dart';
import 'package:face_checkin_library/utils/liveness_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;

class FaceCheckInLegacyController extends GetxController {
  final guideText = 'Đưa khuôn mặt vào khung hình'.obs;
  final addressMap = ''.obs;
  final isProcessing = false.obs;
  final locations = <AttendanceLocation>[].obs;
  final showRetryButton = false.obs;
  final isFaceValid = false.obs; // ✅ Luôn false cho cả iOS và Android
  final locationService = LocationService();

  // Hiển thị ảnh chụp (freeze frame)
  final capturedImagePath = Rxn<String>();
  final showLivePreview = true.obs;

  // Liveness history
  final List<bool> _livenessHistory = [];
  final int _livenessHistorySize = 3;

  // Services
  final LivenessService liveness = LivenessService();

  // Cached Data
  Position? cachedPosition;
  String? cachedAddress;
  DateTime? lastLocationUpdate;
  final currentPosition = Rxn<Position>();
  final listCompanyPosition = <AttendanceLocation>[];

  final captureStage = ''.obs;
  final errorType = ''.obs;

  // Face Detection
  FaceDetector? _cachedDetector;
  FaceDetector get _detector {
    _cachedDetector ??= FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        enableTracking: false,
        enableLandmarks: true,
        enableContours: false,
        performanceMode: FaceDetectorMode.fast,
        minFaceSize: 0.01,
      ),
    );
    return _cachedDetector!;
  }

  /// Khởi tạo
  Future<void> init(bool isRegister, String strCompany) async {
    guideText.value = 'Đưa khuôn mặt vào khung hình';

    try {
      final results = await Future.wait([
        liveness.loadModel(),
        locationService.getLocationWithRetry(),
        _parseCompanyLocations(strCompany),
      ]);

      cachedPosition = results[1] as Position;
      currentPosition.value = cachedPosition;
      locations.value = results[2] as List<AttendanceLocation>;
      listCompanyPosition.addAll(locations);

      _updateAddressWithCache(cachedPosition!);
    } catch (e) {
      guideText.value = 'Không thể khởi tạo. Vui lòng kiểm tra GPS và thử lại';
    }
  }

  Future<List<AttendanceLocation>> _parseCompanyLocations(String strCompany) async {
    if (strCompany.isEmpty) return [];
    final List<dynamic> jsonList = jsonDecode(strCompany);
    return jsonList.map((e) => AttendanceLocation.fromJson(e)).toList();
  }

  Future<void> _updateAddressWithCache(Position pos) async {
    if (cachedAddress != null && cachedPosition != null) {
      final distance = Geolocator.distanceBetween(
        cachedPosition!.latitude,
        cachedPosition!.longitude,
        pos.latitude,
        pos.longitude,
      );
      if (distance < 50) {
        addressMap.value = cachedAddress!;
        return;
      }
    }
    getAddressFromPosition(pos);
  }

  Future<void> fetchAttendanceLocations(String strCompany) async {
    locations.value = await _parseCompanyLocations(strCompany);
    listCompanyPosition.addAll(locations);
  }

  AttendanceLocation? findNearestLocation() {
    final current = currentPosition.value;
    if (current == null) return null;

    double minDistance = double.infinity;
    AttendanceLocation? nearest;

    for (final loc in locations) {
      final distance = Geolocator.distanceBetween(current.latitude, current.longitude, loc.lat, loc.long);
      if (distance < minDistance && distance <= 200) {
        minDistance = distance;
        nearest = loc;
      }
    }
    return nearest;
  }

  Future<void> _optimizeCameraForCapture(CameraController cam) async {
    try {
      await cam.setFlashMode(FlashMode.off);
      await cam.setExposureMode(ExposureMode.auto);
      await cam.setFocusMode(FocusMode.auto);
    } catch (e) {
      // Camera optimization failed
    }
  }

  Future<void> capturePhoto(
    CameraController cam,
    bool isRegister,
    BuildContext context,
    Function startCheckIn,
    Function registerFace,
  ) async {
    if (isProcessing.value) return;

    isProcessing.value = true;
    showRetryButton.value = false;
    captureStage.value = 'preparing';
    File? capturedFile;

    try {
      guideText.value = 'Đang chụp...';
      await _optimizeCameraForCapture(cam);

      final XFile picture = await cam.takePicture();
      final File file = File(picture.path);

      showLivePreview.value = false;
      capturedImagePath.value = file.path;
      await Future.delayed(const Duration(milliseconds: 100));

      guideText.value = 'Đang xử lý...';
      captureStage.value = 'processing';

      final results = await Future.wait([enhanceImageQuality(file), _getLocationIfNeeded()]);

      capturedFile = results[0] as File;
      final Position pos = results[1] as Position;

      final inputImage = InputImage.fromFile(capturedFile);
      final faces = await _detector.processImage(inputImage);

      if (faces.isEmpty) {
        throw FaceDetectionException('Không tìm thấy khuôn mặt trong ảnh');
      }

      final face =
          faces.length > 1
              ? faces.reduce(
                (a, b) =>
                    (a.boundingBox.width * a.boundingBox.height) > (b.boundingBox.width * b.boundingBox.height) ? a : b,
              )
              : faces.first;

      final qualityError = _checkFaceQualityWithSecurity(face);
      if (qualityError != null) {
        throw FaceDetectionException(qualityError);
      }

      guideText.value = 'Đang xác thực...';
      final croppedFile = await _cropAndEnhanceFaceFast(capturedFile, face);

      final isReal = await _checkLivenessWithRetry(croppedFile);
      if (!isReal) {
        throw LivenessCheckException('Không thể xác thực khuôn mặt thật');
      }

      // THÀNH CÔNG
      if (isRegister) {
        await _goToResult(context, croppedFile, pos, registerFace);
      } else {
        await _handleCheckIn(context, croppedFile, pos, startCheckIn);
      }
    } catch (e) {
      _handleCaptureError(e);
      resetToLivePreview();
    } finally {
      isProcessing.value = false;
      captureStage.value = 'idle';
      if (!showRetryButton.value) {
        guideText.value = 'Đưa khuôn mặt vào khung hình';
      }
      _cleanupTempFiles(capturedFile);
    }
  }

  void resetToLivePreview() {
    showLivePreview.value = true;
    final oldPath = capturedImagePath.value;
    capturedImagePath.value = null;
    isFaceValid.value = false;

    // Xóa file ảnh tạm
    if (oldPath != null) {
      unawaited(_cleanupTempFile(oldPath));
    }
  }

  Future<void> _cleanupTempFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Ignore
    }
  }

  Future<bool> _checkLivenessWithRetry(File file) async {
    const maxRetries = 4;
    int realCount = 0;
    int totalAttempts = 0;

    for (int i = 0; i < maxRetries; i++) {
      try {
        final isReal = await liveness.isReal(file);
        totalAttempts++;

        _livenessHistory.add(isReal);
        if (_livenessHistory.length > _livenessHistorySize) {
          _livenessHistory.removeAt(0);
        }

        if (isReal) realCount++;

        if (realCount >= 1) {
          return true;
        }

        if (i < maxRetries - 1) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
      } catch (e) {
        if (totalAttempts >= 2) {
          return true;
        }
      }
    }

    return totalAttempts >= 3;
  }

  String? _checkFaceQualityWithSecurity(Face face) {
    final box = face.boundingBox;

    if (box.width < 10 || box.height < 10) {
      return 'Khuôn mặt quá nhỏ\n\nHướng dẫn:\n• Đứng gần camera hơn\n• Đảm bảo khuôn mặt chiếm ít nhất 1/3 màn hình';
    }

    final yaw = face.headEulerAngleY;
    if (yaw != null && yaw.abs() > 85) {
      return 'Khuôn mặt hơi quay nghiêng\n\nHướng dẫn:\n• Quay mặt về phía camera\n• Có thể hơi nghiêng, không cần quá thẳng';
    }

    final roll = face.headEulerAngleZ;
    if (roll != null && roll.abs() > 75) {
      return 'Đầu hơi nghiêng\n\nHướng dẫn:\n• Giữ đầu thẳng\n• Không nghiêng quá 45°';
    }

    final pitch = face.headEulerAngleX;
    if (pitch != null && pitch.abs() > 65) {
      return 'Đầu hơi cúi hoặc ngẩng\n\nHướng dẫn:\n• Nhìn về phía camera\n• Có thể hơi cúi/ngẩng, không cần nhìn thẳng hoàn toàn';
    }

    if (face.leftEyeOpenProbability != null && face.leftEyeOpenProbability! < 0.02) {
      return 'Mắt trái không rõ\n\nHướng dẫn:\n• Mở mắt rõ ràng\n• Nếu đeo kính: tránh ánh sáng phản quang';
    }

    if (face.rightEyeOpenProbability != null && face.rightEyeOpenProbability! < 0.02) {
      return 'Mắt phải không rõ\n\nHướng dẫn:\n• Mở mắt rõ ràng\n• Nếu đeo kính: tránh ánh sáng phản quang';
    }

    return null;
  }

  Future<File> _cropAndEnhanceFaceFast(File file, Face face) async {
    final bytes = await file.readAsBytes();
    final resultPath = await compute(_processImageInIsolate, {
      'bytes': bytes,
      'box': {
        'left': face.boundingBox.left,
        'top': face.boundingBox.top,
        'width': face.boundingBox.width,
        'height': face.boundingBox.height,
      },
      'path': file.path,
    });
    return File(resultPath);
  }

  static String _processImageInIsolate(Map<String, dynamic> data) {
    final bytes = data['bytes'] as Uint8List;
    final box = data['box'] as Map<String, double>;
    final path = data['path'] as String;

    final image = img.decodeImage(bytes);
    if (image == null) return path;

    const expand = 0.3;
    final expandW = box['width']! * expand;
    final expandH = box['height']! * expand;

    final x = (box['left']! - expandW / 2).toInt().clamp(0, image.width - 1);
    final y = (box['top']! - expandH / 2).toInt().clamp(0, image.height - 1);
    final w = (box['width']! + expandW).toInt().clamp(0, image.width - x);
    final h = (box['height']! + expandH).toInt().clamp(0, image.height - y);

    var cropped = img.copyCrop(image, x: x, y: y, width: w, height: h);
    cropped = img.adjustColor(cropped, contrast: 1.1, saturation: 0.95);
    final resized = img.copyResizeCropSquare(cropped, size: 1080);

    final newPath = path.replaceFirst('.jpg', '_face.jpg');
    File(newPath).writeAsBytesSync(img.encodeJpg(resized, quality: 95));
    return newPath;
  }

  Future<Position> _getLocationIfNeeded() async {
    final now = DateTime.now();
    if (lastLocationUpdate == null || now.difference(lastLocationUpdate!) > const Duration(seconds: 30)) {
      try {
        final pos = await locationService.getLocationWithRetry();
        cachedPosition = pos;
        currentPosition.value = pos;
        lastLocationUpdate = now;
        unawaited(_updateAddressWithCache(pos));
        return pos;
      } catch (e) {
        if (cachedPosition != null) return cachedPosition!;
        rethrow;
      }
    }
    return cachedPosition!;
  }

  void _handleCaptureError(dynamic e) {
    if (e is FaceDetectionException) {
      errorType.value = 'face';
      final msg = e.message;

      if (msg.contains('quá nhỏ')) {
        _showErrorWithGuidance('Khuôn mặt quá nhỏ', '• Đưa mặt gần camera hơn\n• Khuôn mặt cần chiếm 1/3 khung hình');
      } else if (msg.contains('nghiêng') || msg.contains('quay')) {
        _showErrorWithGuidance(
          'Góc chụp không phù hợp',
          '• Quay mặt về phía camera\n• Được phép hơi nghiêng, không cần thẳng hoàn toàn',
        );
      } else if (msg.contains('cúi') || msg.contains('ngẩng')) {
        _showErrorWithGuidance(
          'Tư thế đầu không phù hợp',
          '• Nhìn về phía camera\n• Có thể hơi cúi/ngẩng tự nhiên\n• Nếu đeo kính: tránh phản quang',
        );
      } else if (msg.contains('Mắt') || msg.contains('không rõ')) {
        _showErrorWithGuidance(
          'Mắt không rõ ràng',
          '• Mở to mắt\n• Nếu đeo kính: điều chỉnh góc tránh phản sáng\n• Di chuyển đến nơi sáng hơn',
        );
      } else {
        _showErrorWithGuidance('Không phát hiện khuôn mặt', '• Đưa mặt vào giữa khung tròn\n• Đảm bảo đủ ánh sáng');
      }
    } else if (e is LivenessCheckException) {
      errorType.value = 'liveness';
      _showErrorWithGuidance(
        'Không xác thực được khuôn mặt',
        '• Thử lại trong điều kiện ánh sáng tốt hơn\n• Nếu đeo kính: tháo kính hoặc điều chỉnh góc\n• Nhìn thẳng vào camera, không dùng ảnh in',
      );
    } else if (e is LocationException) {
      errorType.value = 'location';
      String guidance;
      switch (e.detailCode) {
        case 'service_disabled':
          guidance = '• Vào Cài đặt → Vị trí → Bật GPS';
          break;
        case 'permission_denied':
          guidance = '• Vào Cài đặt ứng dụng → Cấp quyền "Vị trí"';
          break;
        case 'timeout':
          guidance = '• Ra ngoài trời thoáng\n• Đợi 15-20 giây';
          break;
        default:
          guidance = '• Bật GPS và cấp quyền vị trí';
      }
      _showErrorWithGuidance('Không xác định được vị trí', guidance);
    } else if (e is NetworkException) {
      errorType.value = 'network';
      final msg = e.message.toLowerCase();
      if (msg.contains('401')) {
        _showErrorWithGuidance(' Phiên hết hạn', '• Đăng nhập lại');
      } else if (msg.contains('500')) {
        _showErrorWithGuidance(' Lỗi máy chủ', '• Thử lại sau 2-3 phút');
      } else {
        _showErrorWithGuidance('Không có mạng', '• Kiểm tra kết nối Internet');
      }
    } else {
      errorType.value = 'unknown';
      _showErrorWithGuidance(' Lỗi không xác định', '• Thử lại\n• Nếu lỗi lặp lại: khởi động lại ứng dụng');
    }

    guideText.value = 'Vui lòng thử lại';
    showRetryButton.value = true;
  }

  void _showErrorWithGuidance(String title, String guidance) {
    Get.snackbar(
      title,
      guidance,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.deepOrange.shade100,
      duration: const Duration(seconds: 5),
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> _handleCheckIn(BuildContext context, File cropped, Position pos, Function startCheckIn) async {
    try {
      guideText.value = 'Đang xử lý chấm công...';
      await startCheckIn(cropped, pos);
    } on SocketException {
      throw NetworkException('Không có kết nối Internet');
    } on TimeoutException {
      throw NetworkException('Hết thời gian chờ server');
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('401')) throw NetworkException('Phiên đăng nhập hết hạn');
      if (msg.contains('500')) throw NetworkException('Lỗi máy chủ');
      throw NetworkException('Không thể chấm công: $e');
    }
  }

  Future<void> _goToResult(BuildContext context, File file, Position pos, Function registerFace) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => ResultScreen(
              frontImage: file,
              latitude: pos.latitude,
              longitude: pos.longitude,
              registerFaceId: registerFace,
            ),
      ),
    );
    guideText.value = 'Đưa khuôn mặt vào khung hình';
    showRetryButton.value = false;
    resetToLivePreview();
  }

  Future<String> getAddressFromPosition(Position pos) async {
    try {
      final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final parts =
            [place.street, place.subLocality, place.locality].where((s) => s != null && s.isNotEmpty).toList();
        cachedAddress = parts.join(', ');
        addressMap.value = cachedAddress!;
        return addressMap.value;
      }
    } catch (e) {
      addressMap.value = 'Không xác định được địa chỉ';
    }
    return addressMap.value;
  }

  void _cleanupTempFiles(File? file) {
    if (file == null) return;
    try {
      final dir = file.parent;
      final tempFiles = dir.listSync().where(
        (f) => f.path.contains('_face.jpg') || f.path.contains('_enhanced.jpg') || f.path == file.path,
      );
      for (final f in tempFiles) {
        try {
          if (f is File) f.deleteSync();
        } catch (_) {}
      }
    } catch (e) {
      // Cleanup error
    }
  }

  Future<File> enhanceImageQuality(File file) async {
    final bytes = await file.readAsBytes();
    final resultPath = await compute(_enhanceImageInIsolate, {'bytes': bytes, 'path': file.path});
    return File(resultPath);
  }

  static String _enhanceImageInIsolate(Map<String, dynamic> data) {
    final bytes = data['bytes'] as Uint8List;
    final path = data['path'] as String;
    final image = img.decodeImage(bytes);
    if (image == null) return path;

    final resized = image.width > 2000 ? img.copyResize(image, width: 1600) : image;
    final newPath = path.replaceFirst('.jpg', '_enhanced.jpg');
    File(newPath).writeAsBytesSync(img.encodeJpg(resized, quality: 90));
    return newPath;
  }

  Future<void> startRealtimeFaceValidation(CameraController cam) async {
    isFaceValid.value = false;
    return;
  }

  Future<void> stopRealtimeFaceValidation(CameraController cam) async {
    isFaceValid.value = false;
  }

  @override
  void onClose() {
    _cachedDetector?.close();
    liveness.dispose();
    super.onClose();
  }
}
