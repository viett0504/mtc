import 'dart:ui';

import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/config/notification/fcm_helper.dart';
import 'package:base_getx/config/router/app_navigator.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_themes.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/sources/services/screenshot_protector.dart';
import 'package:base_getx/presentation/news_detail/controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

final injector = Injection.locator;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

//   final allInfo = await DeviceInfoService.getAllDeviceInfo();
//   print("allInfo: $allInfo");

//   final osInfo = await DeviceInfoService.getOSInfo();
//   print("osInfo: $osInfo");

//   final hardwareInfo = await DeviceInfoService.getHardwareInfo();
//   print("hardwareInfo: $hardwareInfo");

//   final memoryInfo = await DeviceInfoService.getMemoryInfo();
//   print('RAM Usage: ${memoryInfo.usagePercentage.toStringAsFixed(1)}%');
//   print('Total RAM: ${memoryInfo.totalRAMGB} GB');
//   print('Used RAM: ${memoryInfo.usedRAMGB} GB');
//   print('Available RAM: ${memoryInfo.availableRAMGB} GB');

//   final cpuInfo = await DeviceInfoService.getCPUInfo();
//   print("cpuInfo: $cpuInfo");

//   final gpuInfo = await DeviceInfoService.getGPUInfo();
//   print("gpuInfo: $gpuInfo");

//   final batteryInfo = await DeviceInfoService.getBatteryInfo();
//   print("batteryInfo: $batteryInfo");

  try {
    await Firebase.initializeApp();
    await Injection.configDependencies();
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await initializeDateFormatting('vi_VN', null);
    await FcmHelper.setupFcmNotification();
    await FcmHelper.checkInitialMessage();
    await ScreenshotProtector.enableProtection();
    // Xoá cache tin tức hết hạn
    await NewsController.clearExpiredCache();
  } catch (e) {
    debugPrint('Loi khoi tao: $e');
  }
  runApp(const MyApp());

  // Xử lý thông báo khi app đang chạy (foreground)
  FcmHelper.handlingInteraction();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      navigatorKey: navigatorKey,
      title: AppConstants.appTitle,
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
            boldText: false,
            alwaysUse24HourFormat: true,
          ),
          child: FlutterEasyLoading(
            child: child,
          ),
        );
      },
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.stylus,
          PointerDeviceKind.unknown,
        },
      ),
      checkerboardOffscreenLayers: false,
      checkerboardRasterCacheImages: false,
    );
  }
}
