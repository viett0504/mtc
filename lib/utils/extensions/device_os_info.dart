import 'dart:io';
import 'package:base_getx/core/models/user/device_info_data.dart';
import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  DeviceInfoService();

  // Khai báo cho GetX/GetIt injection (nếu cần)

  /// Helper lấy tên OS/Device
  Future<DeviceInfoData> getDeviceOSInfo() async {
    final deviceInfo = DeviceInfoPlugin();

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;

        return DeviceInfoData(
          osName: "Android",
          osVersion: androidInfo.version.release,
          deviceName: androidInfo.device,
          deviceId: androidInfo.id,
          model: androidInfo.model,
          manufacturer: androidInfo.manufacturer,
        );
      }

      if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;

        return DeviceInfoData(
          osName: "iOS",
          osVersion: iosInfo.systemVersion,
          deviceName: iosInfo.name,
          deviceId: iosInfo.identifierForVendor ?? "",
          model: iosInfo.utsname.machine,
          manufacturer: "Apple",
        );
      }
      return DeviceInfoData(
        osName: "Unknown",
        osVersion: "",
        deviceName: "",
        deviceId: "",
        model: "",
        manufacturer: "",
      );
    } catch (e) {
      //   debugPrint("[DEVICE] Lỗi khi lấy thông tin thiết bị: $e");
      return DeviceInfoData(
        osName: "Error",
        osVersion: "",
        deviceName: "",
        deviceId: "",
        model: "",
        manufacturer: "",
      );
    }
  }
}
