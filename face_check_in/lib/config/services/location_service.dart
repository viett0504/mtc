// lib/services/location_service.dart
import 'dart:async';
import 'package:geolocator/geolocator.dart';

class LocationException implements Exception {
  final String message;
  final String? detailCode;

  LocationException(this.message, {this.detailCode});

  @override
  String toString() => '$message (code: $detailCode)';
}

class LocationService {
  /// Lấy vị trí với retry
  Future<Position> getLocationWithRetry({int maxRetries = 2}) async {
    // Kiểm tra permission
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw LocationException('Người dùng từ chối cấp quyền vị trí', detailCode: 'permission_denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw LocationException('Quyền vị trí bị từ chối vĩnh viễn', detailCode: 'permission_denied');
    }

    // Kiểm tra service
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationException('GPS chưa được bật', detailCode: 'service_disabled');
    }

    // Retry lấy GPS
    for (int i = 0; i < maxRetries; i++) {
      try {
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: i == 0 ? 8 : 15),
        );
      } on TimeoutException {
        if (i == maxRetries - 1) {
          throw LocationException('Không thể lấy tín hiệu GPS', detailCode: 'timeout');
        }
        await Future.delayed(const Duration(seconds: 2));
      } catch (e) {
        if (i == maxRetries - 1) rethrow;
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    throw LocationException('Không thể lấy vị trí sau $maxRetries lần thử');
  }
}
