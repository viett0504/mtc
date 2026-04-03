import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:face_checkin_library/common/face_checkin_constants.dart';
import 'package:face_checkin_library/common/face_checkin_messages.dart';
import 'package:face_checkin_library/config/services/location_service.dart';
import 'package:face_checkin_library/model/face/face_tracking_state.dart';
import 'package:face_checkin_library/model/face/liveness_challenge.dart';
import 'package:face_checkin_library/result/result_screen.dart';
import 'package:face_checkin_library/model/face/face_detection_exception.dart';
import 'package:face_checkin_library/model/face/liveness_check_exception.dart';
import 'package:face_checkin_library/model/location/attendance_location.dart';
import 'package:face_checkin_library/model/face/network_exception.dart';
import 'package:face_checkin_library/utils/liveness_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;

class FaceCheckInController extends GetxController {
  // Các biến trạng thái giao diện và hướng dẫn người dùng
  final guideText = FaceMessages.bringFaceIntoFrame.obs;
  final addressMap = ''.obs;
  final isProcessing = false.obs;
  final locations = <AttendanceLocation>[].obs;
  final showRetryButton = false.obs;
  final isFaceValid = false.obs;
  final locationService = LocationService();

  // Trạng thái thử thách liveness (nháy mắt, quay đầu...)
  LivenessChallenge? currentChallenge;
  final isLivenessActive = false.obs;
  final livenessProgress = 0.0.obs;

  // Lịch sử theo dõi trạng thái khuôn mặt (dùng để kiểm tra ổn định, chuyển động)
  final List<FaceTrackingState> _faceHistory = [];
  static const int _historySize = FaceCheckinConstants.faceHistorySize;

  bool _hasCompletedChallenge = false;
  DateTime? _challengeStartTime;
  bool _isCapturing = false;

  // Đếm ngược tự động chụp ảnh sau khi hoàn thành thử thách
  final countdownSeconds = 0.obs;
  Timer? _countdownTimer;
  bool _isCountingDown = false;

  // Đường dẫn ảnh đã chụp và trạng thái preview
  final capturedImagePath = Rxn<String>();
  final showLivePreview = true.obs;

  final LivenessService liveness = LivenessService();
  Position? cachedPosition;
  String? cachedAddress;
  DateTime? lastLocationUpdate;
  final currentPosition = Rxn<Position>();
  final listCompanyPosition = <AttendanceLocation>[];

  final cameraCtrl = Rxn<CameraController>();

  final captureStage = ''.obs;
  final errorType = ''.obs;

  // Bộ phát hiện khuôn mặt từ Google ML Kit (cache để tái sử dụng)
  FaceDetector? _cachedDetector;
  FaceDetector get _detector {
    _cachedDetector ??= FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        enableTracking: true,
        enableLandmarks: true,
        enableContours: false,
        performanceMode: FaceDetectorMode.fast,
        minFaceSize:
            FaceCheckinConstants.isAndroid
                ? FaceCheckinConstants.minFaceSizeAndroid
                : FaceCheckinConstants.minFaceSizeIOS,
      ),
    );
    return _cachedDetector!;
  }

  // Timer và trạng thái xử lý realtime
  Timer? _validationTimer;
  bool _isValidating = false;
  CameraImage? _latestImage;

  Timer? _noFaceTimer;
  DateTime? _lastFaceDetectedTime;

  final List<double> _headYawHistory = [];
  final List<double> _headPitchHistory = [];
  int _frozenFrameCount = 0;

  bool _hasDetectedBlink = false;
  final List<bool> _eyeStateHistory = [];
  int _consecutiveEyesOpen = 0;
  int _consecutiveEyesClosed = 0;

  VoidCallback? onAutoCapture;

  // === TỐI ƯU HÓA CHO THIẾT BỊ ANDROID CẤU HÌNH YẾU ===
  bool _isProcessingFrame = false;
  int _skippedFrames = 0;
  DateTime? _lastProcessedTime;

  Duration _currentInterval = const Duration(milliseconds: 300);
  final Duration _minInterval = const Duration(milliseconds: 200);
  final Duration _maxInterval = const Duration(milliseconds: 800);

  final List<int> _processingTimes = [];
  static const int _performanceHistorySize = 10;

  bool get isAndroid => FaceCheckinConstants.isAndroid;
  bool get isIOS => FaceCheckinConstants.isIOS;

  // Các ngưỡng cấu hình riêng cho Android và iOS
  double get minFaceSize =>
      isAndroid ? FaceCheckinConstants.minFacePixelSizeAndroid : FaceCheckinConstants.minFacePixelSizeIOS;

  double get maxYaw => isAndroid ? FaceCheckinConstants.maxYawAndroid : FaceCheckinConstants.maxYawIOS;

  double get maxRoll => isAndroid ? FaceCheckinConstants.maxRollAndroid : FaceCheckinConstants.maxRollIOS;

  double get maxPitch => isAndroid ? FaceCheckinConstants.maxPitchAndroid : FaceCheckinConstants.maxPitchIOS;

  double get facingForwardThreshold =>
      isAndroid ? FaceCheckinConstants.facingForwardThresholdAndroid : FaceCheckinConstants.facingForwardThresholdIOS;

  double get turnLeftThreshold =>
      isAndroid ? FaceCheckinConstants.turnLeftThresholdAndroid : FaceCheckinConstants.turnLeftThresholdIOS;

  double get turnRightThreshold =>
      isAndroid ? FaceCheckinConstants.turnRightThresholdAndroid : FaceCheckinConstants.turnRightThresholdIOS;

  /// Khởi tạo controller: load model liveness, lấy vị trí hiện tại, parse danh sách công ty
  Future<void> init(bool isRegister, String strCompany) async {
    guideText.value = FaceMessages.bringFaceIntoFrame;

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

      await _updateAddressWithCache(cachedPosition!);
    } catch (e) {
      guideText.value = FaceMessages.initFailed;
      debugPrint('Khởi tạo controller thất bại: $e');
    }
  }

  Future<List<AttendanceLocation>> _parseCompanyLocations(String strCompany) async {
    if (strCompany.isEmpty) return [];
    final List<dynamic> jsonList = jsonDecode(strCompany);
    return jsonList.map((e) => AttendanceLocation.fromJson(e)).toList();
  }

  /// Cập nhật địa chỉ từ vị trí, ưu tiên dùng cache nếu vị trí thay đổi không đáng kể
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
    await getAddressFromPosition(pos);
  }

  /// Bắt đầu quá trình theo dõi khuôn mặt realtime từ luồng camera
  Future<void> startRealtimeFaceValidation(CameraController cam) async {
    if (_isValidating) return;
    _isValidating = true;
    isFaceValid.value = false;
    _faceHistory.clear();
    _hasCompletedChallenge = false;
    _isCapturing = false;
    currentChallenge = null;
    guideText.value = FaceMessages.bringFaceIntoFrame;
    _lastFaceDetectedTime = null;
    _headYawHistory.clear();
    _headPitchHistory.clear();
    _frozenFrameCount = 0;
    countdownSeconds.value = 0;
    _isCountingDown = false;

    _hasDetectedBlink = false;
    _eyeStateHistory.clear();
    _consecutiveEyesOpen = 0;
    _consecutiveEyesClosed = 0;

    // Reset trạng thái tối ưu hóa xử lý frame
    _isProcessingFrame = false;
    _skippedFrames = 0;
    _lastProcessedTime = null;
    _processingTimes.clear();
    _currentInterval = const Duration(milliseconds: 300);

    // Bắt đầu nhận luồng hình ảnh từ camera
    await cam.startImageStream((CameraImage image) {
      _handleImageStream(image, cam);
    });

    // Timer xử lý frame định kỳ (interval thay đổi linh hoạt theo hiệu năng)
    _validationTimer = Timer.periodic(_currentInterval, (_) async {
      if (_latestImage != null && !_isProcessingFrame && !isProcessing.value && !_isCapturing) {
        await _performRealtimeValidationOptimized(_latestImage!, cam);
        _latestImage = null;
      }
    });

    // Timer kiểm tra trường hợp mất khuôn mặt quá lâu
    _noFaceTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _checkNoFaceTimeout();
    });
  }

  /// Xử lý từng frame từ camera stream (có throttling và skip nếu đang bận)
  void _handleImageStream(CameraImage image, CameraController cam) {
    if (_isProcessingFrame) {
      _skippedFrames++;
      return;
    }

    // Giới hạn tần suất xử lý (ít nhất 100ms giữa 2 frame)
    if (_lastProcessedTime != null) {
      final elapsed = DateTime.now().difference(_lastProcessedTime!);
      if (elapsed < const Duration(milliseconds: 100)) {
        return;
      }
    }

    // Chỉ giữ frame mới nhất để xử lý
    _latestImage = image;
  }

  /// Xử lý validation realtime với tối ưu hóa (sử dụng isolate cho Android)
  Future<void> _performRealtimeValidationOptimized(CameraImage image, CameraController cam) async {
    if (_isProcessingFrame) return;

    _isProcessingFrame = true;
    final startTime = DateTime.now();

    try {
      final InputImage inputImage;

      if (isAndroid) {
        // Sử dụng compute (isolate) để không block UI thread trên Android
        inputImage = await compute(_buildInputImageAndroidIsolate, _ImageProcessData(image, cam));
      } else {
        inputImage = _buildInputImageIOS(image, cam);
      }

      // Phát hiện khuôn mặt với timeout bảo vệ
      final faces = await _detector
          .processImage(inputImage)
          .timeout(
            const Duration(milliseconds: 500),
            onTimeout: () {
              debugPrint('Phát hiện khuôn mặt timeout - bỏ qua frame này');
              return <Face>[];
            },
          );

      await _processFaceDetectionResult(faces);

      // Theo dõi hiệu năng và điều chỉnh interval nếu cần
      _trackPerformance(startTime);
    } catch (e) {
      debugPrint('Lỗi trong quá trình validation realtime tối ưu: $e');
    } finally {
      _isProcessingFrame = false;
      _lastProcessedTime = DateTime.now();
    }
  }

  /// Xử lý kết quả phát hiện khuôn mặt từ Google ML Kit
  Future<void> _processFaceDetectionResult(List<Face> faces) async {
    if (faces.isEmpty) {
      guideText.value =
          (isLivenessActive.value || _isCountingDown) ? FaceMessages.keepFaceInFrame : FaceMessages.noFaceDetected;
      return;
    }

    if (faces.length > 1) {
      _resetToInitialState();
      guideText.value = FaceMessages.onlyOneFaceAllowed;
      return;
    }

    _lastFaceDetectedTime = DateTime.now();
    final face = faces.first;

    // Kiểm tra chất lượng mắt trước
    final eyeError = _checkEyeQuality(face);
    if (eyeError != null) {
      guideText.value = eyeError;
      return;
    }

    // Kiểm tra chất lượng cơ bản của khuôn mặt
    final qualityError = _checkBasicFaceQuality(face);
    if (qualityError != null) {
      guideText.value = qualityError;
      return;
    }

    // Tạo trạng thái theo dõi khuôn mặt
    final state = FaceTrackingState(
      headYaw: face.headEulerAngleY,
      headPitch: face.headEulerAngleX,
      headRoll: face.headEulerAngleZ,
      leftEyeOpen: face.leftEyeOpenProbability,
      rightEyeOpen: face.rightEyeOpenProbability,
      timestamp: DateTime.now(),
      isAndroid: isAndroid,
    );

    _faceHistory.add(state);
    if (_faceHistory.length > _historySize) _faceHistory.removeAt(0);

    // Nếu đang đếm ngược chụp ảnh → kiểm tra chống giả mạo
    if (_isCountingDown) {
      if (!_checkAntiSpoofing(state)) {
        _resetToInitialState();
        guideText.value = FaceMessages.cheatDetected;
        Get.snackbar(
          FaceMessages.securityAlertTitle,
          FaceMessages.securityAlertMessage,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade100,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
        );
      }
      return;
    }

    // Chưa kích hoạt liveness → kiểm tra sẵn sàng
    if (!isLivenessActive.value) {
      _checkReadyForLiveness(state);
    }
    // Đã kích hoạt liveness → kiểm tra hành động người dùng
    else {
      _validateLivenessAction(state);
    }
  }

  /// Kiểm tra điều kiện để bắt đầu thử thách liveness (nhìn thẳng ổn định)
  void _checkReadyForLiveness(FaceTrackingState state) {
    if (state.isFacingForward && _faceHistory.length >= 3) {
      final recent = _faceHistory.sublist(_faceHistory.length - 3);
      if (recent.every((s) => s.isFacingForward)) {
        _startLivenessChallenge();
      }
    } else {
      final warningThreshold =
          isAndroid ? FaceCheckinConstants.warningYawThresholdAndroid : FaceCheckinConstants.warningYawThresholdIOS;
      guideText.value =
          (state.headYaw != null && state.headYaw!.abs() > warningThreshold)
              ? FaceMessages.lookStraightAtCamera
              : FaceMessages.keepFaceInFrame;
    }
  }

  /// Theo dõi thời gian xử lý frame và tự động điều chỉnh tần suất xử lý
  void _trackPerformance(DateTime startTime) {
    final processingTime = DateTime.now().difference(startTime).inMilliseconds;
    _processingTimes.add(processingTime);

    if (_processingTimes.length > _performanceHistorySize) {
      _processingTimes.removeAt(0);
    }

    if (_processingTimes.length >= 5) {
      final avgTime = _processingTimes.reduce((a, b) => a + b) / _processingTimes.length;

      Duration newInterval;
      if (avgTime > 400) {
        newInterval = _maxInterval;
        debugPrint(
          'Hiệu năng thấp: trung bình ${avgTime.toInt()}ms - tăng interval lên ${_maxInterval.inMilliseconds}ms',
        );
      } else if (avgTime < 200) {
        newInterval = _minInterval;
      } else {
        newInterval = Duration(
          milliseconds: (avgTime * 1.5).toInt().clamp(_minInterval.inMilliseconds, _maxInterval.inMilliseconds),
        );
      }

      if ((newInterval.inMilliseconds - _currentInterval.inMilliseconds).abs() > 50) {
        _currentInterval = newInterval;
        _updateTimerInterval();
      }
    }

    if (processingTime > 500) {
      debugPrint('Xử lý frame chậm: ${processingTime}ms, đã bỏ qua: $_skippedFrames frame');
    }

    _skippedFrames = 0;
  }

  /// Cập nhật lại timer với interval mới
  void _updateTimerInterval() {
    _validationTimer?.cancel();
    _validationTimer = Timer.periodic(_currentInterval, (_) async {
      if (_latestImage != null && !_isProcessingFrame && !isProcessing.value && !_isCapturing) {
        await _performRealtimeValidationOptimized(_latestImage!, cameraCtrl.value!);
        _latestImage = null;
      }
    });
    debugPrint('Đã cập nhật interval timer mới: ${_currentInterval.inMilliseconds}ms');
  }

  /// Dừng toàn bộ quá trình theo dõi khuôn mặt realtime
  Future<void> stopRealtimeFaceValidation(CameraController cam) async {
    // Bước 1: Dừng timer TRƯỚC
    _validationTimer?.cancel();
    _validationTimer = null;
    _noFaceTimer?.cancel();
    _noFaceTimer = null;
    _countdownTimer?.cancel();
    _countdownTimer = null;

    // Bước 2: Đánh dấu đang dừng
    _isValidating = false;

    // Bước 3: ĐỢI isolate hiện tại xử lý xong (quan trọng!)
    int waitCount = 0;
    while (_isProcessingFrame && waitCount < 20) {
      await Future.delayed(const Duration(milliseconds: 100));
      waitCount++;
    }

    if (_isProcessingFrame) {}

    // Bước 4: Clear latestImage để tránh xử lý nữa
    _latestImage = null;

    // Bước 5: Đợi một chút để ensure không có timer nào fire
    await Future.delayed(const Duration(milliseconds: 50));

    // Bước 6: MỚI dừng camera stream
    try {
      if (cam.value.isStreamingImages) {
        await cam.stopImageStream();
      }
    } catch (e) {}

    isFaceValid.value = false;
    isLivenessActive.value = false;
    _faceHistory.clear();
    _isCapturing = false;
    _lastFaceDetectedTime = null;
    _isCountingDown = false;
    countdownSeconds.value = 0;

    _hasDetectedBlink = false;
    _eyeStateHistory.clear();
    _consecutiveEyesOpen = 0;
    _consecutiveEyesClosed = 0;

    _isProcessingFrame = false;
    _skippedFrames = 0;
    _lastProcessedTime = null;
  }

  /// Kiểm tra nếu mất khuôn mặt quá lâu thì reset trạng thái
  void _checkNoFaceTimeout() {
    if (_lastFaceDetectedTime != null && (isLivenessActive.value || _isCountingDown)) {
      final timeSinceLastFace = DateTime.now().difference(_lastFaceDetectedTime!);

      if (timeSinceLastFace >= FaceCheckinConstants.noFaceTimeoutCheck) {
        _resetToInitialState();
        guideText.value = FaceMessages.faceLost;
      }
    }
  }

  /// Reset về trạng thái ban đầu (chưa phát hiện khuôn mặt, chưa liveness)
  void _resetToInitialState() {
    isLivenessActive.value = false;
    livenessProgress.value = 0.0;
    currentChallenge = null;
    _hasCompletedChallenge = false;
    _challengeStartTime = null;
    isFaceValid.value = false;
    _faceHistory.clear();
    _lastFaceDetectedTime = null;
    _headYawHistory.clear();
    _headPitchHistory.clear();
    _frozenFrameCount = 0;
    _countdownTimer?.cancel();
    _countdownTimer = null;
    countdownSeconds.value = 0;
    _isCountingDown = false;

    _hasDetectedBlink = false;
    _eyeStateHistory.clear();
    _consecutiveEyesOpen = 0;
    _consecutiveEyesClosed = 0;
  }

  String? _checkEyeQuality(Face face) {
    final leftEye = face.leftEyeOpenProbability;
    final rightEye = face.rightEyeOpenProbability;

    if (leftEye == null || rightEye == null) {
      return FaceMessages.eyesNotDetected;
    }

    if (!isLivenessActive.value && !_isCountingDown) {
      if (leftEye < 0.3 || rightEye < 0.3) {
        return FaceMessages.pleaseOpenEyes;
      }
    }

    return null;
  }

  String? _checkBasicFaceQuality(Face face) {
    final box = face.boundingBox;

    if (box.width < minFaceSize || box.height < minFaceSize) {
      return FaceMessages.faceTooSmall;
    }

    final yaw = face.headEulerAngleY;
    if (yaw != null && yaw.abs() > maxYaw) {
      return FaceMessages.faceTurnedAway;
    }

    final roll = face.headEulerAngleZ;
    if (roll != null && roll.abs() > maxRoll) {
      return FaceMessages.faceTooTilted;
    }

    final pitch = face.headEulerAngleX;
    if (pitch != null && pitch.abs() > maxPitch) {
      return FaceMessages.lookAtCamera;
    }

    return null;
  }

  /// Bắt đầu thử thách liveness (nháy mắt → quay đầu trái/phải)
  void _startLivenessChallenge() {
    currentChallenge = LivenessChallenge.random();
    isLivenessActive.value = true;
    livenessProgress.value = 0.0;
    _challengeStartTime = DateTime.now();
    _hasCompletedChallenge = false;
    _hasDetectedBlink = false;
    _eyeStateHistory.clear();
    _consecutiveEyesOpen = 0;
    _consecutiveEyesClosed = 0;

    guideText.value = currentChallenge!.instruction;

    // debugPrint('🎯 Bắt đầu thử thách: ${currentChallenge!.action} - "${currentChallenge!.instruction}"');
    // debugPrint('📊 ${LivenessChallenge.getDebugInfo()}');
  }

  /// Xác thực hành động liveness (sau khi nháy mắt thành công)
  void _validateLivenessAction(FaceTrackingState state) {
    if (currentChallenge == null || _hasCompletedChallenge) return;

    if (_challengeStartTime != null &&
        DateTime.now().difference(_challengeStartTime!) > FaceCheckinConstants.challengeTimeout) {
      _resetToInitialState();
      guideText.value = FaceMessages.challengeTimeout;
      return;
    }

    bool actionCompleted = false;

    switch (currentChallenge!.action) {
      case LivenessAction.blinkOnly:
        _detectBlink(state);
        if (_hasDetectedBlink) {
          actionCompleted = true;
        }
        break;

      case LivenessAction.turnLeft:
        if (state.isTurnedLeft) {
          livenessProgress.value += 0.2;
          if (livenessProgress.value >= 0.7) {
            actionCompleted = true;
          }
        }
        break;

      case LivenessAction.turnRight:
        if (state.isTurnedRight) {
          livenessProgress.value += 0.2;
          if (livenessProgress.value >= 0.7) {
            actionCompleted = true;
          }
        }
        break;
    }

    if (actionCompleted) {
      _hasCompletedChallenge = true;
      isFaceValid.value = true;
      debugPrint('✅ Hoàn thành thử thách: ${currentChallenge!.action}');
      _startCountdownToCapture();
    } else {
      if (currentChallenge!.action != LivenessAction.blinkOnly) {
        final percent = (livenessProgress.value * 100).toInt();
        guideText.value = '${currentChallenge!.instruction} ($percent%)';
      }
    }
  }

  /// Phát hiện hành động nháy mắt dựa trên lịch sử trạng thái mắt
  void _detectBlink(FaceTrackingState state) {
    final bothOpen = state.bothEyesOpen;
    final bothClosed = state.bothEyesClosed;

    if (bothOpen) {
      _consecutiveEyesOpen++;
      _consecutiveEyesClosed = 0;
      _eyeStateHistory.add(true);
    } else if (bothClosed) {
      _consecutiveEyesClosed++;
      _consecutiveEyesOpen = 0;
      _eyeStateHistory.add(false);
    } else {
      _consecutiveEyesOpen = 0;
      _consecutiveEyesClosed = 0;
    }

    if (_eyeStateHistory.length > FaceCheckinConstants.eyeHistorySize) {
      _eyeStateHistory.removeAt(0);
    }

    if (_eyeStateHistory.length < FaceCheckinConstants.minFramesForBlinkPattern) {
      guideText.value = currentChallenge!.instruction;
      return;
    }

    bool foundBlink = false;

    for (int i = 0; i < _eyeStateHistory.length - 2; i++) {
      if (_eyeStateHistory[i] && !_eyeStateHistory[i + 1] && _eyeStateHistory[i + 2]) {
        foundBlink = true;
        break;
      }
    }

    if (!foundBlink && _eyeStateHistory.length >= FaceCheckinConstants.minFramesForExtendedCheck) {
      bool hasOpenPhase = false;
      bool hasClosedPhase = false;
      bool hasReopenPhase = false;

      for (int i = 0; i < _eyeStateHistory.length; i++) {
        if (!hasOpenPhase && _eyeStateHistory[i]) {
          hasOpenPhase = true;
        } else if (hasOpenPhase && !hasClosedPhase && !_eyeStateHistory[i]) {
          hasClosedPhase = true;
        } else if (hasOpenPhase && hasClosedPhase && _eyeStateHistory[i]) {
          hasReopenPhase = true;
          break;
        }
      }

      if (hasOpenPhase && hasClosedPhase && hasReopenPhase) {
        foundBlink = true;
      }
    }

    if (foundBlink) {
      _hasDetectedBlink = true;
      debugPrint('👁️ Phát hiện nháy mắt thành công');
    } else {
      if (_consecutiveEyesClosed >= 1) {
        guideText.value = FaceMessages.blinkInstructionCloseEyes;
      } else if (_consecutiveEyesOpen >= 2) {
        guideText.value = FaceMessages.blinkInstructionOpenEyes;
      } else {
        guideText.value = currentChallenge!.instruction;
      }
    }
  }

  /// Bắt đầu đếm ngược để tự động chụp ảnh
  void _startCountdownToCapture() {
    _isCountingDown = true;
    countdownSeconds.value = FaceCheckinConstants.autoCaptureCountdownSeconds;
    guideText.value =
        '${FaceMessages.holdStillCapturingIn} ${countdownSeconds.value}${FaceMessages.pleaseTryAgain.contains('s') ? 's' : ''}';

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      countdownSeconds.value--;

      if (countdownSeconds.value > 0) {
        guideText.value =
            '${FaceMessages.holdStillCapturingIn} ${countdownSeconds.value}${FaceMessages.pleaseTryAgain.contains('s') ? 's' : ''}';
      } else {
        timer.cancel();
        _isCountingDown = false;

        if (onAutoCapture != null && !_isCapturing) {
          _isCapturing = true;
          guideText.value = FaceMessages.capturingPhoto;
          onAutoCapture!();
        }
      }
    });
  }

  // ==================== PHẦN CHỤP ẢNH & XỬ LÝ SAU CHỤP ====================

  /// Chụp ảnh, xử lý, crop, kiểm tra chất lượng và chuyển tiếp
  Future<void> capturePhoto(
    CameraController cam,
    bool isRegister,
    BuildContext context,
    Function startCheckIn,
    Function registerFace,
  ) async {
    if (isProcessing.value) {
      debugPrint('⚠️ Đang xử lý, bỏ qua capture');
      return;
    }

    isProcessing.value = true;
    showRetryButton.value = false;
    captureStage.value = 'capturing';

    debugPrint('📸 Bắt đầu capture...');

    // FIX: Dừng realtime validation AN TOÀN
    await stopRealtimeFaceValidation(cam);

    // FIX: Đợi thêm để đảm bảo camera ổn định
    await Future.delayed(const Duration(milliseconds: 100));

    try {
      guideText.value = FaceMessages.capturingPhoto;

      // Tắt flash
      try {
        await cam.setFlashMode(FlashMode.off);
      } catch (e) {
        debugPrint('⚠️ Không thể tắt flash: $e');
      }

      // Chụp ảnh
      debugPrint('📸 Đang chụp ảnh...');
      final XFile picture = await cam.takePicture();
      debugPrint('✅ Đã chụp xong: ${picture.path}');

      final bytes = await File(picture.path).readAsBytes();
      debugPrint('✅ Đọc bytes xong: ${bytes.length} bytes');

      // FIX: Downsample trong isolate
      debugPrint('🔄 Đang downsample...');
      final downsampledFile = await _downsampleInIsolate(bytes, picture.path);
      debugPrint('✅ Downsample xong: ${downsampledFile.path}');

      showLivePreview.value = false;
      capturedImagePath.value = downsampledFile.path;

      guideText.value = FaceMessages.detectingFace;
      captureStage.value = 'detecting';

      // Phát hiện khuôn mặt
      debugPrint('👤 Đang phát hiện khuôn mặt...');
      final inputImage = InputImage.fromFile(downsampledFile);
      final faces = await _detector.processImage(inputImage);
      debugPrint('✅ Phát hiện ${faces.length} khuôn mặt');

      if (faces.isEmpty) {
        throw FaceDetectionException(FaceMessages.capturedNoFaceTitle);
      }

      final face = faces.length > 1 ? _getLargestFace(faces) : faces.first;

      final qualityError = _checkFaceQualityWithSecurity(face);
      if (qualityError != null) {
        throw FaceDetectionException(qualityError);
      }

      guideText.value = FaceMessages.finalizingImage;
      captureStage.value = 'finalizing';

      // FIX: Xử lý song song nhưng có timeout
      debugPrint('🔄 Đang crop & lấy vị trí...');
      final results = await Future.wait([
        _cropAndEnhanceInIsolate(downsampledFile, face),
        _getLocationIfNeeded(),
      ]).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timeout khi xử lý ảnh hoặc lấy vị trí');
        },
      );

      final croppedFile = results[0] as File;
      final pos = results[1] as Position;
      debugPrint('✅ Crop xong: ${croppedFile.path}');

      // FIX: Cleanup temp files NGAY
      _cleanupTempFiles([picture.path, downsampledFile.path]);

      if (!context.mounted) {
        throw Exception('Context không hợp lệ');
      }

      if (isRegister) {
        await _goToResult(context, croppedFile, pos, registerFace);
      } else {
        await _handleCheckIn(context, croppedFile, pos, startCheckIn);
      }
    } catch (e) {
      debugPrint('❌ Lỗi capture: $e');
      _handleCaptureError(e);
      resetToLivePreview();
    } finally {
      isProcessing.value = false;
      captureStage.value = 'idle';
      _isCapturing = false;

      if (showRetryButton.value || errorType.value.isNotEmpty) {
        guideText.value = FaceMessages.pleaseTryAgain;
      }

      debugPrint('✅ capturePhoto hoàn tất');
    }
  }

  Future<File> _downsampleInIsolate(Uint8List bytes, String originalPath) async {
    return await compute(_downsampleWorker, _DownsampleData(bytes, originalPath));
  }

  static Future<File> _downsampleWorker(_DownsampleData data) async {
    final image = img.decodeImage(data.bytes);
    if (image == null) return File(data.originalPath);

    final resized =
        image.width > FaceCheckinConstants.maxImageWidthDownsample
            ? img.copyResize(image, width: FaceCheckinConstants.maxImageWidthDownsample)
            : image;

    final tempPath = data.originalPath.replaceFirst('.jpg', '_downsampled.jpg');
    final file = File(tempPath);
    await file.writeAsBytes(img.encodeJpg(resized, quality: FaceCheckinConstants.jpegQualityDownsampled));

    return file;
  }

  void _cleanupTempFiles(List<String> paths) {
    for (final path in paths) {
      unawaited(_cleanupTempFile(path));
    }
  }

  Future<File> _cropAndEnhanceInIsolate(File file, Face face) async {
    final bytes = await file.readAsBytes();
    return await compute(_cropWorker, _CropData(bytes, file.path, face.boundingBox));
  }

  static Future<File> _cropWorker(_CropData data) async {
    final image = img.decodeImage(data.bytes);
    if (image == null) return File(data.path);

    const expand = FaceCheckinConstants.faceCropExpandRatio;
    final box = data.boundingBox;
    final expandW = box.width * expand;
    final expandH = box.height * expand;

    final x = (box.left - expandW / 2).toInt().clamp(0, image.width - 1);
    final y = (box.top - expandH / 2).toInt().clamp(0, image.height - 1);
    final w = (box.width + expandW).toInt().clamp(0, image.width - x);
    final h = (box.height + expandH).toInt().clamp(0, image.height - y);

    var cropped = img.copyCrop(image, x: x, y: y, width: w, height: h);
    cropped = img.adjustColor(cropped, contrast: 1.1, saturation: 0.95);

    final resized = img.copyResizeCropSquare(cropped, size: FaceCheckinConstants.finalImageSize);

    final outputPath = data.path.replaceFirst('.jpg', '_final.jpg');
    await File(outputPath).writeAsBytes(img.encodeJpg(resized, quality: FaceCheckinConstants.jpegQualityFinal));

    return File(outputPath);
  }

  /// Giảm kích thước ảnh nhanh để xử lý nhẹ hơn
  Future<File> _quickDownsample(Uint8List bytes, String originalPath) async {
    final image = img.decodeImage(bytes);
    if (image == null) return File(originalPath);

    final resized =
        image.width > FaceCheckinConstants.maxImageWidthDownsample
            ? img.copyResize(image, width: FaceCheckinConstants.maxImageWidthDownsample)
            : image;

    final tempPath = originalPath.replaceFirst('.jpg', '_downsampled.jpg');
    final file = File(tempPath);
    await file.writeAsBytes(img.encodeJpg(resized, quality: FaceCheckinConstants.jpegQualityDownsampled));

    return file;
  }

  /// Cắt và cải thiện ảnh khuôn mặt (crop + điều chỉnh sáng/màu)
  Future<File> _cropAndEnhanceOptimized(File file, Face face) async {
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) return file;

    const expand = FaceCheckinConstants.faceCropExpandRatio;
    final box = face.boundingBox;
    final expandW = box.width * expand;
    final expandH = box.height * expand;

    final x = (box.left - expandW / 2).toInt().clamp(0, image.width - 1);
    final y = (box.top - expandH / 2).toInt().clamp(0, image.height - 1);
    final w = (box.width + expandW).toInt().clamp(0, image.width - x);
    final h = (box.height + expandH).toInt().clamp(0, image.height - y);

    var cropped = img.copyCrop(image, x: x, y: y, width: w, height: h);

    cropped = img.adjustColor(cropped, contrast: 1.1, saturation: 0.95);

    final resized = img.copyResizeCropSquare(cropped, size: FaceCheckinConstants.finalImageSize);

    final outputPath = file.path.replaceFirst('.jpg', '_final.jpg');
    await File(outputPath).writeAsBytes(img.encodeJpg(resized, quality: FaceCheckinConstants.jpegQualityFinal));

    return File(outputPath);
  }

  Face _getLargestFace(List<Face> faces) {
    return faces.reduce((a, b) {
      final areaA = a.boundingBox.width * a.boundingBox.height;
      final areaB = b.boundingBox.width * b.boundingBox.height;
      return areaA > areaB ? a : b;
    });
  }

  /// Lấy vị trí hiện tại, ưu tiên cache nếu chưa hết hạn
  Future<Position> _getLocationIfNeeded() async {
    final now = DateTime.now();
    if (lastLocationUpdate == null ||
        now.difference(lastLocationUpdate!) > FaceCheckinConstants.locationCacheValidDuration) {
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

  void resetToLivePreview() {
    showLivePreview.value = true;
    final oldPath = capturedImagePath.value;
    capturedImagePath.value = null;

    _resetToInitialState();

    if (oldPath != null) unawaited(_cleanupTempFile(oldPath));
  }

  Future<void> _cleanupTempFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Lỗi khi xóa file tạm: $e');
    }
  }

  String? _checkFaceQualityWithSecurity(Face face) {
    final box = face.boundingBox;

    if (box.width < 10 || box.height < 10) {
      return FaceMessages.capturedFaceTooSmallTitle;
    }

    final yaw = face.headEulerAngleY;
    final maxYawVal = isAndroid ? FaceCheckinConstants.capturedMaxYawAndroid : FaceCheckinConstants.capturedMaxYawIOS;
    if (yaw != null && yaw.abs() > maxYawVal) {
      return FaceMessages.capturedBadAngleTitle;
    }

    final roll = face.headEulerAngleZ;
    final maxRollVal =
        isAndroid ? FaceCheckinConstants.capturedMaxRollAndroid : FaceCheckinConstants.capturedMaxRollIOS;
    if (roll != null && roll.abs() > maxRollVal) {
      return FaceMessages.capturedBadAngleTitle;
    }

    final pitch = face.headEulerAngleX;
    final maxPitchVal =
        isAndroid ? FaceCheckinConstants.capturedMaxPitchAndroid : FaceCheckinConstants.capturedMaxPitchIOS;
    if (pitch != null && pitch.abs() > maxPitchVal) {
      return FaceMessages.capturedBadAngleTitle;
    }

    return null;
  }

  void _handleCaptureError(dynamic e) {
    String title = FaceMessages.capturedNoFaceTitle;
    String guidance = FaceMessages.capturedNoFaceGuide;

    if (e is FaceDetectionException) {
      errorType.value = 'face';
      final msg = e.message;

      if (msg == FaceMessages.capturedFaceTooSmallTitle) {
        title = FaceMessages.capturedFaceTooSmallTitle;
        guidance = FaceMessages.capturedFaceTooSmallGuide;
      } else if (msg == FaceMessages.capturedBadAngleTitle) {
        title = FaceMessages.capturedBadAngleTitle;
        guidance = FaceMessages.capturedBadAngleGuide;
      } else {
        title = FaceMessages.capturedNoFaceTitle;
        guidance = FaceMessages.capturedNoFaceGuide;
      }
    } else if (e is LivenessCheckException) {
      errorType.value = 'liveness';
      title = 'Không xác thực được khuôn mặt';
      guidance = '• Thử lại trong điều kiện ánh sáng tốt hơn\n• Thực hiện hành động theo hướng dẫn';
    } else if (e is NetworkException) {
      errorType.value = 'network';
      title = 'Lỗi kết nối';
      guidance = '• Kiểm tra Internet\n• Thử lại sau';
    } else {
      errorType.value = 'unknown';
      title = 'Lỗi không xác định';
      guidance = '• Thử lại\n• Nếu lỗi lặp lại: khởi động lại ứng dụng';
    }

    _showErrorWithGuidance(title, guidance);
    guideText.value = FaceMessages.pleaseTryAgain;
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

    Future.delayed(const Duration(seconds: 3), () {
      if (Get.context!.mounted && !isProcessing.value) {
        resetAndRetry();
      }
    });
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
    guideText.value = FaceMessages.bringFaceIntoFrame;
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
      debugPrint('Lỗi lấy địa chỉ: $e');
    }
    return addressMap.value;
  }

  /// Reset trạng thái và thử lại từ đầu
  Future<void> resetAndRetry() async {
    _resetToInitialState();

    isProcessing.value = false;
    showRetryButton.value = false;
    errorType.value = '';
    isFaceValid.value = false;
    capturedImagePath.value = null;
    showLivePreview.value = true;
    guideText.value = FaceMessages.bringFaceIntoFrame;

    _isProcessingFrame = false;
    _skippedFrames = 0;
    _lastProcessedTime = null;
    _latestImage = null;

    final cam = cameraCtrl.value;
    if (cam != null) {
      try {
        if (cam.value.isStreamingImages) {
          await cam.stopImageStream();
        }
      } catch (_) {}
    }

    if (cam != null && cam.value.isInitialized) {
      await startRealtimeFaceValidation(cam);
    } else {
      debugPrint('Camera chưa sẵn sàng khi retry');
    }
    update();
  }

  @override
  void onClose() {
    _validationTimer?.cancel();
    _noFaceTimer?.cancel();
    _countdownTimer?.cancel();
    _cachedDetector?.close();
    liveness.dispose();

    // Reset deck khi đóng controller (tùy chọn)
    // LivenessChallenge.resetDeck();

    super.onClose();
  }

  // ==================== XỬ LÝ INPUT IMAGE CHO ML KIT ====================

  InputImage _buildInputImageIOS(CameraImage image, CameraController cam) {
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final size = Size(image.width.toDouble(), image.height.toDouble());

    final rotation = InputImageRotationValue.fromRawValue(cam.description.sensorOrientation);
    if (rotation == null) throw Exception('Hướng xoay cảm biến không hợp lệ');

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) throw Exception('Định dạng hình ảnh không hợp lệ');

    final metadata = InputImageMetadata(
      size: size,
      rotation: rotation,
      format: format,
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }

  static InputImage _buildInputImageAndroidIsolate(_ImageProcessData data) {
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in data.image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final size = Size(data.image.width.toDouble(), data.image.height.toDouble());

    final sensorOrientation = data.sensorOrientation;
    final isFront = data.isFrontCamera;
    final deviceOrientation = data.deviceOrientation;

    int rotationCompensation = _calculateRotation(deviceOrientation);

    rotationCompensation =
        isFront
            ? (sensorOrientation + rotationCompensation) % 360
            : (sensorOrientation - rotationCompensation + 360) % 360;

    final rotation = _getRotationFromOrientation(rotationCompensation);

    final metadata = InputImageMetadata(
      size: size,
      rotation: rotation,
      format: InputImageFormat.nv21,
      bytesPerRow: data.image.planes.isNotEmpty ? data.image.planes[0].bytesPerRow : 0,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }

  static int _calculateRotation(DeviceOrientation orientation) {
    switch (orientation) {
      case DeviceOrientation.portraitUp:
        return 0;
      case DeviceOrientation.landscapeLeft:
        return 90;
      case DeviceOrientation.portraitDown:
        return 180;
      case DeviceOrientation.landscapeRight:
        return 270;
    }
  }

  static InputImageRotation _getRotationFromOrientation(int orientation) {
    switch (orientation) {
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  // ==================== CHỐNG GIẢ MẠO (ANTI-SPOOFING) ====================

  /// Kiểm tra các dấu hiệu giả mạo (ảnh tĩnh, video lặp, chuyển động bất thường...)
  bool _checkAntiSpoofing(FaceTrackingState state) {
    if (state.headYaw == null || state.headPitch == null) return false;

    _headYawHistory.add(state.headYaw!);
    _headPitchHistory.add(state.headPitch!);

    if (_headYawHistory.length > FaceCheckinConstants.headMovementHistorySize) {
      _headYawHistory.removeAt(0);
    }
    if (_headPitchHistory.length > FaceCheckinConstants.headMovementHistorySize) {
      _headPitchHistory.removeAt(0);
    }

    if (_headYawHistory.length < FaceCheckinConstants.minHistoryForVariance) return true;

    final yawMean = _headYawHistory.reduce((a, b) => a + b) / _headYawHistory.length;
    final pitchMean = _headPitchHistory.reduce((a, b) => a + b) / _headPitchHistory.length;

    final yawVariance =
        _headYawHistory.map((v) => math.pow(v - yawMean, 2)).reduce((a, b) => a + b) / _headYawHistory.length;
    final pitchVariance =
        _headPitchHistory.map((v) => math.pow(v - pitchMean, 2)).reduce((a, b) => a + b) / _headPitchHistory.length;

    final yawStd = math.sqrt(yawVariance);
    final pitchStd = math.sqrt(pitchVariance);

    // Phát hiện frame bị "đóng băng" (không thay đổi)
    if (yawStd < FaceCheckinConstants.minHeadMovementStdDev && pitchStd < FaceCheckinConstants.minHeadMovementStdDev) {
      _frozenFrameCount++;
      if (_frozenFrameCount > FaceCheckinConstants.frozenFrameThreshold) {
        debugPrint('Chống giả mạo: Phát hiện frame bị đóng băng');
        return false;
      }
    } else {
      _frozenFrameCount = 0;
    }

    // Phát hiện chuyển động đều bất thường (có thể là video lặp)
    if (_headYawHistory.length >= 10) {
      final last5 = _headYawHistory.sublist(_headYawHistory.length - 5);
      final diffs = <double>[];
      for (int i = 1; i < last5.length; i++) {
        diffs.add((last5[i] - last5[i - 1]).abs());
      }

      final avgChange = diffs.reduce((a, b) => a + b) / diffs.length;

      if (avgChange > FaceCheckinConstants.suspiciousUniformChangeMin &&
          avgChange < FaceCheckinConstants.suspiciousUniformChangeMax) {
        final isUniform = diffs.every((d) => (d - avgChange).abs() < FaceCheckinConstants.uniformChangeTolerance);
        if (isUniform) {
          debugPrint('Chống giả mạo: Phát hiện xoay đều bất thường');
          return false;
        }
      }
    }

    // Phát hiện chuyển động quá nhanh (không tự nhiên)
    if (_headYawHistory.length >= 3) {
      final last3 = _headYawHistory.sublist(_headYawHistory.length - 3);
      final change = (last3.last - last3.first).abs();

      if (change > FaceCheckinConstants.tooFastMovementThreshold) {
        debugPrint('Chống giả mạo: Phát hiện chuyển động quá nhanh');
        return false;
      }
    }

    return true;
  }
}

// Data class dùng cho isolate (Android)
class _ImageProcessData {
  final CameraImage image;
  final int sensorOrientation;
  final bool isFrontCamera;
  final DeviceOrientation deviceOrientation;

  _ImageProcessData(this.image, CameraController cam)
    : sensorOrientation = cam.description.sensorOrientation,
      isFrontCamera = cam.description.lensDirection == CameraLensDirection.front,
      deviceOrientation = cam.value.deviceOrientation;
}

// ========== DATA CLASSES ==========

class _DownsampleData {
  final Uint8List bytes;
  final String originalPath;

  _DownsampleData(this.bytes, this.originalPath);
}

class _CropData {
  final Uint8List bytes;
  final String path;
  final Rect boundingBox;

  _CropData(this.bytes, this.path, this.boundingBox);
}
