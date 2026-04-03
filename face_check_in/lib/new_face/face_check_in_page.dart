import 'package:camera/camera.dart';
import 'package:face_checkin_library/widget/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';

import 'widgets/camera_frame.dart';
import 'controllers/face_check_in_controller.dart';

class CheckInScreen extends StatefulWidget {
  final Future<void> cameraInitFuture;
  final CameraController cameraController;
  final bool registerFace;
  final Function(dynamic crop, dynamic pos) startCheckIn;
  final Function(dynamic file) registerFaceId;
  final String? strCompany;
  final Widget? widgetHistory;

  const CheckInScreen({
    super.key,
    required this.cameraInitFuture,
    required this.cameraController,
    required this.registerFace,
    required this.startCheckIn,
    required this.registerFaceId,
    this.strCompany,
    this.widgetHistory,
  });

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> with WidgetsBindingObserver {
  late final FaceCheckInController _controller;
  bool _isCameraReady = false;
  bool _isInitializing = true;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = Get.put(FaceCheckInController());
    _controller.onAutoCapture = _handleAutoCapture;
    _initializeEverything();
  }

  void _handleAutoCapture() {
    if (!mounted || _isDisposed || !_isCameraReady) return;

    _controller.capturePhoto(
      widget.cameraController,
      widget.registerFace,
      context,
      widget.startCheckIn,
      widget.registerFaceId,
    );
  }

  Future<void> _initializeEverything() async {
    try {
      await Future.wait([_ensureCameraReady(), _controller.init(widget.registerFace, widget.strCompany ?? '')]);
      if (_isCameraReady && !_isDisposed) {
        final ctrl = Get.find<FaceCheckInController>();
        ctrl.cameraCtrl.value = widget.cameraController;
        await _controller.startRealtimeFaceValidation(widget.cameraController);
      }
    } catch (e) {
      debugPrint('Initialization error: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;

    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      _ensureCameraReady().then((_) {
        if (_isCameraReady && !_isDisposed) {
          _controller.startRealtimeFaceValidation(widget.cameraController);
        }
      });
    } else if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      if (_isCameraReady) {
        _controller.stopRealtimeFaceValidation(widget.cameraController);
      }
    }
  }

  Future<void> _ensureCameraReady() async {
    if (_isDisposed) return;

    try {
      await widget.cameraInitFuture;

      if (_isDisposed) return;

      if (widget.cameraController.value.isInitialized) {
        if (mounted) {
          setState(() {
            _isCameraReady = true;
            _isInitializing = false;
          });
        }

        _setupCameraListener();
      } else {
        await Future.delayed(const Duration(milliseconds: 200));

        if (_isDisposed || !mounted) return;

        if (widget.cameraController.value.isInitialized) {
          setState(() {
            _isCameraReady = true;
            _isInitializing = false;
          });
          _setupCameraListener();
        } else {
          setState(() {
            _isInitializing = false;
          });
          _showCameraError();
        }
      }
    } catch (e) {
      if (_isDisposed || !mounted) return;

      setState(() {
        _isInitializing = false;
      });
      _showCameraError();
    }
  }

  void _showCameraError() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Không thể khởi động camera. Vui lòng kiểm tra quyền truy cập.'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _setupCameraListener() {
    widget.cameraController.addListener(_onCameraStateChange);
  }

  void _onCameraStateChange() {
    if (_isDisposed || !mounted) return;

    final isReady = widget.cameraController.value.isInitialized;
    if (isReady != _isCameraReady) {
      setState(() {
        _isCameraReady = isReady;
      });
      if (isReady) {
        _controller.startRealtimeFaceValidation(widget.cameraController);
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    widget.cameraController.removeListener(_onCameraStateChange);
    _controller.stopRealtimeFaceValidation(widget.cameraController);
    _controller.onAutoCapture = null;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        widget.registerFace ? 'Đăng ký khuôn mặt' : 'Chấm công',
        actions: [
          widget.widgetHistory ??
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.history, color: Colors.white),
              ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isInitializing) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Đang khởi động camera...', style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }

    if (!_isCameraReady) {
      return _buildCameraErrorWidget();
    }

    return CameraFrame(
      controller: widget.cameraController,
      onCapture: () async {
        if (_controller.showRetryButton.value || _controller.errorType.value.isNotEmpty) {
          _controller.resetToLivePreview();
          _controller.guideText.value = 'Đưa khuôn mặt vào khung hình';
          _controller.showRetryButton.value = false;
          _controller.errorType.value = '';

          await _controller.startRealtimeFaceValidation(widget.cameraController);
        }
      },
      address: _controller.addressMap,
      guideText: _controller.guideText,
      position: _controller.currentPosition,
      listCompanyPosition: _controller.listCompanyPosition,
      isProcessing: _controller.isProcessing,
      showRetryButton: _controller.showRetryButton,
      onRefreshLocation: _handleRefreshLocation,
      isLivenessActive: _controller.isLivenessActive,
      livenessProgress: _controller.livenessProgress,
      isFaceValid: _controller.isFaceValid,
      countdownSeconds: _controller.countdownSeconds,
    );
  }

  Widget _buildCameraErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.camera_alt_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Không thể truy cập camera', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Vui lòng cấp quyền truy cập camera trong cài đặt',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _ensureCameraReady,
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRefreshLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 8),
      );
      _controller.cachedPosition = pos;
      _controller.currentPosition.value = pos;
      _controller.getAddressFromPosition(pos);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể cập nhật vị trí. Vui lòng kiểm tra GPS.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
