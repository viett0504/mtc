import 'dart:async';
import 'dart:io';

import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/mixins/allow_screenshot_mixin.dart';
import 'package:base_getx/core/sources/services/brightness_channel.dart';
import 'package:base_getx/presentation/face/check_in_controller.dart';
import 'package:base_getx/presentation/face/service/permission_service.dart';
import 'package:base_getx/presentation/face/widgets/dialog_custom_screen.dart';
import 'package:base_getx/presentation/main/controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:camera/camera.dart';
import 'package:face_checkin_library/new_face/face_check_in_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class FaceCheckInPage extends StatefulWidget {
  final String? strListCompany;

  const FaceCheckInPage({super.key, this.strListCompany});

  @override
  State<FaceCheckInPage> createState() => _FaceCheckInPageState();
}

class _FaceCheckInPageState extends State<FaceCheckInPage> with WidgetsBindingObserver, AllowScreenshotMixin {
  late final CheckInController _controller;
  final mainController = MainController.call;

  CameraController? cameraController;
  Future<void>? _cameraInitFuture;

  static const MethodChannel _channelCamera = MethodChannel('camera_permission_checker');
  static const MethodChannel _channelLocation = MethodChannel('location_permission_checker');
  static const MethodChannel _channelMic = MethodChannel('microphone_permission_checker');

  bool _isInitializing = false;
  bool _isWaitingForSettings = false;
  int _iosPermissionRetryCount = 0;
  static const int _maxIOSRetries = 3;
  bool _isShowingDialog = false;
  DateTime? _lastPermissionCheck;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(CheckInController());
    WidgetsBinding.instance.addObserver(this);
    _initializeApp();
    BrightnessChannel.setMaxBrightness();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    cameraController?.dispose();
    BrightnessChannel.restoreBrightness();
    super.dispose();
  }

  Future<bool> _checkAndRequestPermissions() async {
    try {
      if (Platform.isIOS) {
        return await _checkIOSPermissions();
      } else if (Platform.isAndroid) {
        return await _checkAndroidPermissions();
      }
      return false;
    } catch (e) {
      return false;
    }
  }
  Future<bool> _checkIOSPermissions() async {
    bool cameraGranted = await _requestIOSPermission(_channelCamera, 'Camera');
    bool micGranted = await _requestIOSPermission(_channelMic, 'Microphone');
    bool locationGranted = await _requestIOSPermission(_channelLocation, 'Location');

    if (cameraGranted && micGranted && locationGranted) {
      _iosPermissionRetryCount = 0;
      return true;
    }

    if (_iosPermissionRetryCount < _maxIOSRetries) {
      _iosPermissionRetryCount++;
      await Future.delayed(const Duration(milliseconds: 1500));

      cameraGranted = await _checkIOSPermissionStatus(_channelCamera, 'Camera');
      micGranted = await _checkIOSPermissionStatus(_channelMic, 'Microphone');
      locationGranted = await _checkIOSPermissionStatus(_channelLocation, 'Location');

      if (cameraGranted && micGranted && locationGranted) {
        _iosPermissionRetryCount = 0;
        return true;
      }
    }

    if (!cameraGranted || !micGranted || !locationGranted) {
      if (mounted && !_isShowingDialog) {
        _isWaitingForSettings = true;
        _isShowingDialog = true;

        List<String> missingPermissions = [];
        if (!cameraGranted) missingPermissions.add('Camera');
        if (!micGranted) missingPermissions.add('Microphone');
        if (!locationGranted) missingPermissions.add('Vị trí');

        await DialogCustom.showLocationErrorDialog(
          title: "Quyền bị từ chối",
          message:
              "Ứng dụng cần quyền ${missingPermissions.join(', ')} để hoạt động. Vui lòng cấp quyền trong Cài đặt.",
          context: context,
          onOpenSettings: () async {
            Navigator.of(context).pop();
            _isShowingDialog = false;
            await PermissionService.openSettings();
          },
          onExit: () {
            _isWaitingForSettings = false;
            _iosPermissionRetryCount = 0;
            _isShowingDialog = false;
            _goBack();
          },
        );
      }
      return false;
    }

    return true;
  }

  Future<bool> _checkIOSPermissionStatus(MethodChannel channel, String type) async {
    try {
      final checkMethod = 'check${type}Permission';
      final status = await channel.invokeMethod<String>(checkMethod) ?? "error";
      return status.contains("authorized") || status.contains("granted");
    } catch (e) {
      return false;
    }
  }
  Future<bool> _checkAndroidPermissions() async {
    if (_lastPermissionCheck != null) {
      final timeSinceLastCheck = DateTime.now().difference(_lastPermissionCheck!);
      if (timeSinceLastCheck.inSeconds < 2) {
        return false;
      }
    }

    _lastPermissionCheck = DateTime.now();

    bool cameraGranted = await PermissionService.checkCameraPermission();
    if (!cameraGranted) {
      if (mounted && !_isShowingDialog) {
        await _showPermissionDialog(
          title: "Quyền Camera bị từ chối",
          message: "Ứng dụng cần quyền Camera để chụp ảnh check-in. Vui lòng cấp quyền trong Cài đặt.",
          onOpenSettings: () async {
            Navigator.of(context).pop();
            await PermissionService.openSettings();
          },
        );
      }
      return false;
    }

    bool micGranted = await PermissionService.checkMicrophonePermission();
    if (!micGranted) {
      if (mounted && !_isShowingDialog) {
        await _showPermissionDialog(
          title: "Quyền Microphone bị từ chối",
          message: "Ứng dụng cần quyền Microphone để hoạt động đúng. Vui lòng cấp quyền trong Cài đặt.",
          onOpenSettings: () async {
            Navigator.of(context).pop();
            await PermissionService.openSettings();
          },
        );
      }
      return false;
    }

    bool gpsEnabled = await PermissionService.isGPSEnabled();
    if (!gpsEnabled) {
      if (mounted && !_isShowingDialog) {
        await _showPermissionDialog(
          title: "GPS chưa được bật",
          message: "Ứng dụng cần GPS để xác định vị trí check-in. Vui lòng bật GPS trong cài đặt.",
          onOpenSettings: () async {
            Navigator.of(context).pop();
            await PermissionService.openLocationSettings();
          },
        );
      }
      return false;
    }

    bool locationGranted = await PermissionService.checkLocationPermission();
    if (!locationGranted) {
      if (mounted && !_isShowingDialog) {
        await _showPermissionDialog(
          title: "Quyền Vị trí bị từ chối",
          message: "Ứng dụng cần quyền Vị trí để xác định vị trí check-in. Vui lòng cấp quyền trong Cài đặt.",
          onOpenSettings: () async {
            Navigator.of(context).pop();
            await PermissionService.openSettings();
          },
        );
      }
      return false;
    }

    return true;
  }

  Future<void> _showPermissionDialog({
    required String title,
    required String message,
    required VoidCallback onOpenSettings,
  }) async {
    if (_isShowingDialog) return;

    _isShowingDialog = true;
    _isWaitingForSettings = true;

    await DialogCustom.showLocationErrorDialog(
      title: title,
      message: message,
      context: context,
      onOpenSettings: () {
        onOpenSettings();
        _isShowingDialog = false;
      },
      onExit: () {
        _isWaitingForSettings = false;
        _isShowingDialog = false;
        _goBack();
      },
    );
  }

  Future<bool> _requestIOSPermission(MethodChannel channel, String type) async {
    try {
      final checkMethod = 'check${type}Permission';
      final requestMethod = 'request${type}Permission';

      final status = await channel.invokeMethod<String>(checkMethod) ?? "error";

      if (status.contains("authorized") || status.contains("granted")) {
        return true;
      }

      if (status.contains("notDetermined")) {
        await channel.invokeMethod<String>(requestMethod) ?? "error";
        await Future.delayed(const Duration(milliseconds: 2000));

        final finalStatus = await channel.invokeMethod<String>(checkMethod) ?? "error";
        final granted = finalStatus.contains("authorized") || finalStatus.contains("granted");
        return granted;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw Exception("No cameras available");
      }

      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      await cameraController?.dispose();

      final resolution = Platform.isAndroid
          ? ResolutionPreset.medium // Tối ưu cho Android yếu
          : ResolutionPreset.high; // iOS xử lý tốt hơn

      final imageFormat = Platform.isAndroid
          ? ImageFormatGroup.nv21 // Tối ưu cho ML Kit trên Android
          : ImageFormatGroup.bgra8888; // Tối ưu cho iOS

      cameraController = CameraController(
        camera,
        resolution,
        enableAudio: false,
        imageFormatGroup: imageFormat,
      );

      _cameraInitFuture = cameraController!.initialize();
      await _cameraInitFuture;

      if (!cameraController!.value.isInitialized) {
        throw Exception("Camera initialization failed - not initialized");
      }
      if (Platform.isAndroid) {
        try {
          await cameraController!.setFocusMode(FocusMode.auto);
          await cameraController!.setExposureMode(ExposureMode.auto);
          await cameraController!.setFlashMode(FlashMode.off);
        } catch (e) {}
      }
    } catch (e) {
      _cameraInitFuture = null;
      cameraController?.dispose();
      cameraController = null;
      rethrow;
    }
  }

  Future<void> _initializeApp() async {
    if (mounted) {
      setState(() {
        _isInitializing = true;
      });
    }

    try {
      final hasPermissions = await _checkAndRequestPermissions();

      if (!hasPermissions) {
        if (mounted) {
          setState(() {
            _isInitializing = false;
          });
        }
        return;
      }
      await _initializeCamera();
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      if (mounted) {
        _showCameraErrorDialog();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  void _showCameraErrorDialog() {
    DialogCustom.showPermissionErrorDialog(
      message: "Không thể khởi tạo camera. Vui lòng thử lại sau.",
      context: context,
      onRetry: () async {
        Navigator.of(context).pop();
        _goBack();
      },
      onExit: _goBack,
    );
  }

  Future<void> _restartInitialization() async {
    if (_isShowingDialog) return;

    _isWaitingForSettings = false;
    _iosPermissionRetryCount = 0;

    await cameraController?.dispose();
    cameraController = null;
    _cameraInitFuture = null;

    if (mounted) {
      setState(() {});
    }

    await Future.delayed(const Duration(milliseconds: 100));
    await _initializeApp();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;

        if (_isWaitingForSettings && !_isShowingDialog) {
          _restartInitialization();
        } else if (cameraController != null && !cameraController!.value.isInitialized) {
          _initializeCamera().then((_) {
            if (mounted) setState(() {});
          });
        }
      });
    } else if (state == AppLifecycleState.paused) {
      cameraController?.pausePreview();
      _isShowingDialog = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cameraReady = cameraController?.value.isInitialized ?? false;

    if (!cameraReady || _isInitializing) {
      return Scaffold(
        appBar: const CustomAppBar(
          'Khởi tạo Camera',
        ),
        backgroundColor: const Color(0xFFF5F7FA),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF667EEA).withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 50),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Khởi tạo Camera',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Vui lòng chờ trong giây lát',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 40),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  Text(
                    _isInitializing ? 'Đang khởi tạo...' : 'Đang tải camera...',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 20),
                  if (!_isInitializing)
                    ElevatedButton.icon(
                      onPressed: _restartInitialization,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Thử lại"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        backgroundColor: const Color(0xFF667EEA),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return CheckInScreen(
      cameraInitFuture: _cameraInitFuture!,
      cameraController: cameraController!,
      registerFace: !(mainController.faceData?.data!.faceIdRegistered ?? false),
      startCheckIn: (crop, pos) async {
        EasyLoading.show(maskType: EasyLoadingMaskType.black, dismissOnTap: false);
        try {
          await _controller.checkInFaceId(crop, pos, context);
        } finally {
          EasyLoading.dismiss();
        }
      },
      strCompany: widget.strListCompany,
      registerFaceId: (file) async {
        await _controller.registerFace(file, context);
      },
      widgetHistory: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Get.toNamed(Routes.attendanceHistory),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              child: const Icon(Icons.history_rounded, color: Colors.white, size: 28),
            ),
          ),
        ),
      ),
    );
  }

  void _goBack() {
    if (mounted && Navigator.canPop(context)) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }
}
