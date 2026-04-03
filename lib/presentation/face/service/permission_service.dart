import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<bool> checkCameraPermission() async {
    if (Platform.isIOS) {
      return true;
    }

    var status = await Permission.camera.status;
    if (status.isDenied) {
      status = await Permission.camera.request();
    }
    return status.isGranted;
  }

  static Future<bool> checkLocationPermission() async {
    // Kiểm tra quyền location
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  static Future<bool> checkMicrophonePermission() async {
    var status = await Permission.microphone.status;
    if (status.isDenied) {
      status = await Permission.microphone.request();
    }
    return status.isGranted;
  }

  /// Kiểm tra GPS có được bật hay không (chỉ Android)
  static Future<bool> isGPSEnabled() async {
    if (!Platform.isAndroid) {
      return true; // iOS không cần kiểm tra riêng GPS
    }
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Mở cài đặt GPS (chỉ Android)
  static Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  /// Mở trang cài đặt app để user cấp quyền thủ công
  static Future<void> openSettings() async {
    await openAppSettings();
  }

  /// Lấy vị trí GPS chính xác bằng cách tính trung bình từ 3 lần đo
  /// Phương pháp này giúp giảm sai số GPS
  Future<Position> getAverageLocation() async {
    final positions = <Position>[];

    // Lấy GPS 3 lần để tính trung bình
    for (int i = 0; i < 3; i++) {
      try {
        // Sử dụng độ chính xác cao nhất với timeout 10 giây
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.bestForNavigation,
          timeLimit: const Duration(seconds: 10),
        );
        positions.add(position);

        // Nghỉ 300ms giữa các lần đo để GPS ổn định
        if (i < 2) await Future.delayed(const Duration(milliseconds: 300));
      } catch (e) {
        // Nếu GPS độ chính xác cao thất bại, dùng độ chính xác trung bình
        try {
          final fallbackPosition = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 5),
          );
          positions.add(fallbackPosition);
        } catch (fallbackError) {
          debugPrint('Lỗi GPS fallback: $fallbackError');
        }
      }
    }

    if (positions.isEmpty) {
      throw Exception('Không thể lấy vị trí GPS');
    }

    // Tính toán vị trí trung bình để giảm sai số
    final lat = positions.map((e) => e.latitude).reduce((a, b) => a + b) / positions.length;
    final lng = positions.map((e) => e.longitude).reduce((a, b) => a + b) / positions.length;
    final accuracy = positions.map((e) => e.accuracy).reduce((a, b) => a + b) / positions.length;
    return Position(
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
      accuracy: accuracy,
      altitude: positions.first.altitude,
      altitudeAccuracy: positions.first.altitudeAccuracy,
      heading: positions.first.heading,
      speed: positions.first.speed,
      speedAccuracy: positions.first.speedAccuracy,
      headingAccuracy: positions.first.headingAccuracy,
    );
  }
}
