import 'dart:async';
import 'dart:io';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class NetworkController extends GetxController {
  final isConnected = true.obs;
  late StreamSubscription _subscription;
  bool _isDialogShown = false;
  Timer? _debounceTimer;

  bool get isRegistered => Get.isRegistered<NetworkController>();

  @override
  void onInit() {
    super.onInit();
    // Lắng nghe navigation để xử lý dialog persistence
    // Sử dụng Get.routing.current thay vì ever(Get.routing.obs, ...)
    // vì Get.routing.obs có thể gây lặp không mong muốn.
    // Logic hiển thị lại dialog đã được chuyển sang _scheduleDialogShow
    // và `_handleRouteChange` được dùng chủ yếu để debug.
    ever(Get.routing.current.obs, (String? currentRoute) {
      if (currentRoute != null && currentRoute.isNotEmpty) {
        _handleRouteChange(currentRoute);
      }
    });

    _subscription = Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        _handleConnectivityChange(result);
      });
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      _initCheck();
    });
  }

  /// Xử lý khi route thay đổi (chủ yếu debug và trigger logic show dialog)
  void _handleRouteChange(String newRoute) {
    // Khi route thay đổi, nếu vẫn mất mạng, cần kiểm tra và show lại dialog
    if (!isConnected.value) {
      _scheduleDialogShow();
    }
  }

  void _handleConnectivityChange(ConnectivityResult result) async {
    if (result == ConnectivityResult.none) {
      isConnected.value = false;
      _showNoInternetDialogPersistent();
    } else {
      bool hasInternet = await _hasInternetAccess();
      isConnected.value = hasInternet;

      if (!hasInternet) {
        _showNoInternetDialogPersistent();
      } else {
        _dismissDialogIfShown();
      }
    }
  }

  Future<void> _initCheck() async {
    final result = await Connectivity().checkConnectivity();

    if (result == ConnectivityResult.none) {
      isConnected.value = false;
      _showNoInternetDialogPersistent();
    } else {
      bool hasInternet = await _hasInternetAccess();
      isConnected.value = hasInternet;
      if (!hasInternet) {
        _showNoInternetDialogPersistent();
      }
    }
  }

  /// Show dialog persistent - sẽ tự động hiển thị lại khi route thay đổi
  void _showNoInternetDialogPersistent() {
    // Sử dụng post frame callback và check context/key multiple times
    _scheduleDialogShow();
  }

  /// Lên lịch show dialog với retry logic
  void _scheduleDialogShow({int attempt = 0}) {
    if (attempt > 10) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isDialogShown || isConnected.value) return;

      // Sử dụng Get.context hoặc Get.key.currentContext để đảm bảo có context
      final context = Get.context ?? Get.key.currentContext;
      if (context == null || !context.mounted) {
        Future.delayed(const Duration(milliseconds: 200), () {
          _scheduleDialogShow(attempt: attempt + 1);
        });
        return;
      }

      _showNoInternetDialog();
    });
  }

  void _showNoInternetDialog() {
    if (_isDialogShown) return;
    final context = Get.context ?? Get.key.currentContext;
    if (context == null) return;

    _isDialogShown = true;

    Get.dialog(
      PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          icon: const Icon(
            Icons.wifi_off_rounded,
            size: 64,
            color: Colors.red,
          ),
          title: const Text(
            'Không có kết nối mạng',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Vui lòng kiểm tra kết nối internet của bạn và thử lại.',
                style: TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _retryConnection(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Thử lại'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
      useSafeArea: true,
      // Đảm bảo dialog tự đóng khi có mạng
    ).then((_) {
      _isDialogShown = false;
      // Nếu vẫn không có mạng và dialog bị đóng, show lại
      if (!isConnected.value) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!isConnected.value && !_isDialogShown) {
            _showNoInternetDialogPersistent();
          }
        });
      }
    });
  }

  void _retryConnection() async {
    Get.dialog(
      const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Đang kiểm tra...'),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    await Future.delayed(const Duration(seconds: 1));
    final result = await Connectivity().checkConnectivity();

    Get.back(); // Đóng loading

    if (result == ConnectivityResult.none) {
      isConnected.value = false;
      _showSnackbar(
        'Lỗi kết nối',
        'Vẫn không có kết nối mạng',
        Colors.red,
      );
    } else {
      bool hasInternet = await _hasInternetAccess();
      isConnected.value = hasInternet;

      if (hasInternet) {
        _dismissDialog();
        _showSnackbar(
          'Thành công',
          'Đã kết nối internet',
          Colors.green,
        );
      } else {
        _showSnackbar(
          'Lỗi kết nối',
          'Không thể truy cập internet',
          Colors.red,
        );
      }
    }
  }

  void _showSnackbar(String title, String message, Color color) {
    // Đảm bảo không show snackbar nếu đang show dialog
    if (_isDialogShown) return;

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: color,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  void _dismissDialog() {
    if (_isDialogShown && Get.isDialogOpen == true) {
      Get.back();
      _isDialogShown = false;
    }
  }

  void _dismissDialogIfShown() {
    if (_isDialogShown && isConnected.value) {
      _dismissDialog();
      _showSnackbar(
        'Kết nối khôi phục',
        'Đã có internet trở lại',
        Colors.green,
      );
    }
  }

  Future<bool> _hasInternetAccess() async {
    try {
      // Sử dụng lookup đến google.com để kiểm tra internet thực tế
      final result = await InternetAddress.lookup('google.com').timeout(const Duration(seconds: 5));
      bool hasAccess = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      return hasAccess;
    } on SocketException catch (e) {
      return false;
    } on TimeoutException catch (e) {
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Public method để check manually với callback
  Future<bool> checkConnectionWithCallback() async {
    await _initCheck();
    return isConnected.value;
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    _subscription.cancel();
    _dismissDialog();
    super.onClose();
  }
}
