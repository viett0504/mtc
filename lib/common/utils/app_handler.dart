// app_handler.dart
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:get/get.dart';

class AppHandler {
  static void handleUnauthorized() {
    EasyLoading.showInfo('Phiên đăng nhập đã kết thúc');
    UserRepository.call.setLoginState(false);
    Future.delayed(const Duration(milliseconds: 300), () {
      Get.offAllNamed('/login');
    });
  }

  static bool get shouldShowLogs {
    return kDebugMode || AppConstants.subDomain == 'hrmtest';
  }
}
