import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_navigator.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Biến toàn cục để theo dõi trạng thái dialog
bool _isErrorDialogShowing = false;
DateTime? _lastErrorTime;
const _errorDebounceMs = 500; // 500ms debounce

void showErrorDialog(String message, {VoidCallback? onConfirm}) {
  final context = navigatorKey.currentContext;
  if (context == null) return;

  // Kiểm tra xem đã có dialog đang hiển thị chưa
  if (_isErrorDialogShowing) {
    debugPrint('⚠️ Error dialog already showing, skipping: $message');
    return;
  }

  // Kiểm tra debounce time (tránh show liên tục trong thời gian ngắn)
  final now = DateTime.now();
  if (_lastErrorTime != null) {
    final diff = now.difference(_lastErrorTime!).inMilliseconds;
    if (diff < _errorDebounceMs) {
      debugPrint('⚠️ Error dialog debounced, skipping: $message');
      return;
    }
  }

  // Đánh dấu đang hiển thị dialog
  _isErrorDialogShowing = true;
  _lastErrorTime = now;

  showDialog(
    context: context,
    barrierDismissible: false, // Không cho dismiss bằng cách tap bên ngoài
    builder: (_) => WillPopScope(
      onWillPop: () async => false, // Không cho back
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(Assets.images.icons.icError.path),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  message,
                  style: const TextStyle(fontSize: 14, color: Colors.black),
                  textAlign: TextAlign.center,
                ),
              ),
              const Divider(thickness: 0.5, color: Color(0xFFE7E7E8)),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  _isErrorDialogShowing = false; // Reset flag
                  onConfirm?.call();
                },
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.only(top: 8),
                  child: const Text(
                    'Xác nhận',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ).then((_) {
    // Đảm bảo reset flag khi dialog đóng
    _isErrorDialogShowing = false;
  });
}

// Helper function để reset error dialog state (dùng khi cần)
void resetErrorDialogState() {
  _isErrorDialogShowing = false;
  _lastErrorTime = null;
}
