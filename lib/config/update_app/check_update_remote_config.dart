import 'package:base_getx/utils/widgets/force_update_dialog.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/material.dart';
import 'dart:io';

Future<void> checkUpdateFromRemoteConfig(BuildContext context) async {
  try {
    final remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Duration.zero,
      ),
    );

    await remoteConfig.fetchAndActivate();
    final platform = Platform.isAndroid ? 'android' : 'ios';
    final latestVersion = remoteConfig.getString('latest_${platform}_version');
    final updateUrl = remoteConfig.getString('update_url_$platform');
    final updateMessage = remoteConfig.getString('update_message_$platform');
    // Lấy version hiện tại
    final info = await PackageInfo.fromPlatform();
    final currentVersion = info.version;
    if (latestVersion.isNotEmpty && _isVersionLower(currentVersion, latestVersion)) {
      if (context.mounted) {
        _showForceUpdateDialog(
          context,
          currentVersion: currentVersion,
          requiredVersion: latestVersion,
          latestVersion: latestVersion,
          updateUrl: updateUrl,
          message: updateMessage,
        );
      }
    }
  } catch (e) {
    debugPrint(' Lỗi khi kiểm tra phiên bản: $e');
  }
}

bool _isVersionLower(String current, String required) {
  if (current.isEmpty || required.isEmpty) return false;

  try {
    final c = current.split('.').map(int.parse).toList();
    final r = required.split('.').map(int.parse).toList();

    final maxLength = c.length > r.length ? c.length : r.length;

    for (int i = 0; i < maxLength; i++) {
      final cv = i < c.length ? c[i] : 0;
      final rv = i < r.length ? r[i] : 0;

      if (cv < rv) return true;
      if (cv > rv) return false;
    }
    return false;
  } catch (e) {
    debugPrint(' Lỗi parse version: $e');
    return false;
  }
}

void _showForceUpdateDialog(
  BuildContext context, {
  required String currentVersion,
  required String requiredVersion,
  required String latestVersion,
  required String updateUrl,
  String message = '',
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => ForceUpdateDialog(
      currentVersion: currentVersion,
      requiredVersion: requiredVersion,
      latestVersion: latestVersion,
      updateUrl: updateUrl,
      message: message,
    ),
  );
}
