import 'package:base_getx/core/models/device_info/battery_info.dart';
import 'package:base_getx/core/models/device_info/cpu_info.dart';
import 'package:base_getx/core/models/device_info/display_info.dart';
import 'package:base_getx/core/models/device_info/gpu_info.dart';
import 'package:base_getx/core/models/device_info/hardware_info.dart';
import 'package:base_getx/core/models/device_info/memory_info.dart';
import 'package:base_getx/core/models/device_info/os_info.dart';
import 'package:base_getx/core/models/device_info/storage_info.dart';
import 'package:flutter/services.dart';

/// Service để lấy thông tin thiết bị từ Native Android
class DeviceInfoService {
  static const MethodChannel _channel = MethodChannel('device_info_native');

  /// Lấy tất cả thông tin thiết bị
  static Future<Map<String, dynamic>> getAllDeviceInfo() async {
    try {
      final result = await _channel.invokeMethod('getAllDeviceInfo');
      return Map<String, dynamic>.from(result);
    } catch (e) {
      print('Error getting all device info: $e');
      return {};
    }
  }

  /// Lấy thông tin hệ điều hành
  static Future<OSInfo> getOSInfo() async {
    try {
      final result = await _channel.invokeMethod('getOSInfo');
      return OSInfo.fromMap(Map<String, dynamic>.from(result));
    } catch (e) {
      print('Error getting OS info: $e');
      return OSInfo.empty();
    }
  }

  /// Lấy thông tin phần cứng
  static Future<HardwareInfo> getHardwareInfo() async {
    try {
      final result = await _channel.invokeMethod('getHardwareInfo');
      return HardwareInfo.fromMap(Map<String, dynamic>.from(result));
    } catch (e) {
      print('Error getting hardware info: $e');
      return HardwareInfo.empty();
    }
  }

  /// Lấy thông tin bộ nhớ RAM
  static Future<MemoryInfo> getMemoryInfo() async {
    try {
      final result = await _channel.invokeMethod('getMemoryInfo');
      return MemoryInfo.fromMap(Map<String, dynamic>.from(result));
    } catch (e) {
      print('Error getting memory info: $e');
      return MemoryInfo.empty();
    }
  }

  /// Lấy thông tin bộ nhớ trong
  static Future<StorageInfo> getStorageInfo() async {
    try {
      final result = await _channel.invokeMethod('getStorageInfo');
      return StorageInfo.fromMap(Map<String, dynamic>.from(result));
    } catch (e) {
      print('Error getting storage info: $e');
      return StorageInfo.empty();
    }
  }

  /// Lấy thông tin màn hình
  static Future<DisplayInfo> getDisplayInfo() async {
    try {
      final result = await _channel.invokeMethod('getDisplayInfo');
      return DisplayInfo.fromMap(Map<String, dynamic>.from(result));
    } catch (e) {
      print('Error getting display info: $e');
      return DisplayInfo.empty();
    }
  }

  /// Lấy thông tin GPU
  static Future<GPUInfo> getGPUInfo() async {
    try {
      final result = await _channel.invokeMethod('getGPUInfo');
      return GPUInfo.fromMap(Map<String, dynamic>.from(result));
    } catch (e) {
      print('Error getting GPU info: $e');
      return GPUInfo.empty();
    }
  }

  /// Lấy thông tin CPU
  static Future<CPUInfo> getCPUInfo() async {
    try {
      final result = await _channel.invokeMethod('getCPUInfo');
      return CPUInfo.fromMap(Map<String, dynamic>.from(result));
    } catch (e) {
      print('Error getting CPU info: $e');
      return CPUInfo.empty();
    }
  }

  /// Lấy thông tin pin
  static Future<BatteryInfo> getBatteryInfo() async {
    try {
      final result = await _channel.invokeMethod('getBatteryInfo');
      return BatteryInfo.fromMap(Map<String, dynamic>.from(result));
    } catch (e) {
      print('Error getting battery info: $e');
      return BatteryInfo.empty();
    }
  }
}

// ============================================================================
// DATA MODELS
// ============================================================================

// ============================================================================
// EXAMPLE USAGE
// ============================================================================

/* 
void main() async {
  // Lấy tất cả thông tin
  final allInfo = await DeviceInfoService.getAllDeviceInfo();
  print(allInfo);

  // Hoặc lấy từng loại thông tin
  final osInfo = await DeviceInfoService.getOSInfo();
  print(osInfo);

  final hardwareInfo = await DeviceInfoService.getHardwareInfo();
  print(hardwareInfo);

  final memoryInfo = await DeviceInfoService.getMemoryInfo();
  print('RAM Usage: ${memoryInfo.usagePercentage.toStringAsFixed(1)}%');

  final cpuInfo = await DeviceInfoService.getCPUInfo();
  print(cpuInfo);

  final gpuInfo = await DeviceInfoService.getGPUInfo();
  print(gpuInfo);

  final batteryInfo = await DeviceInfoService.getBatteryInfo();
  print(batteryInfo);
}
*/
