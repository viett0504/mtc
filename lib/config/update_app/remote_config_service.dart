import 'dart:io';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:get/get.dart';

class RemoteConfigService extends GetxService {
  static RemoteConfigService get instance => Get.find<RemoteConfigService>();

  final _remoteConfig = FirebaseRemoteConfig.instance;

  final RxBool useNewFaceCheckin = false.obs;

  Future<void> init() async {
    try {
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero,
        ),
      );

      await _remoteConfig.fetchAndActivate();
      _loadValues();
    } catch (e) {
      // Nếu có lỗi khi gọi Firebase, set giá trị mặc định là true
      //   print('Firebase Remote Config error: $e');
      useNewFaceCheckin.value = true;
    }
  }

  void _loadValues() {
    try {
      final allKeys = _remoteConfig.getAll();
      bool value = true;
      // if (Platform.isAndroid && allKeys.containsKey('use_new_face_checkin_android')) {
      //   value = _remoteConfig.getBool('use_new_face_checkin_android');
      // } else if (Platform.isIOS && allKeys.containsKey('use_new_face_checkin_ios')) {
      //   value = _remoteConfig.getBool('use_new_face_checkin_ios');
      // }
      if (Platform.isAndroid && allKeys.containsKey('use_new_face_checkin_android_staging')) {
        value = _remoteConfig.getBool('use_new_face_checkin_android_staging');
      } else if (Platform.isIOS && allKeys.containsKey('use_new_face_checkin_ios_staging')) {
        value = _remoteConfig.getBool('use_new_face_checkin_ios_staging');
      }
      useNewFaceCheckin.value = value;
    } catch (e) {
      // Nếu có lỗi khi load values, set giá trị mặc định là true
      //   print('Load values error: $e');
      useNewFaceCheckin.value = true;
    }
  }

  Future<void> refresh() async {
    try {
      await _remoteConfig.fetchAndActivate();
      _loadValues();
    } catch (e) {
      // Nếu có lỗi khi refresh, set giá trị mặc định là true
      print('Refresh Remote Config error: $e');
      useNewFaceCheckin.value = true;
    }
  }
}
