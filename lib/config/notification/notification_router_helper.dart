import 'package:base_getx/config/notification/badge_helper.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/core/models/business/business_v2/business_model.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/core/models/notification/notification_model.dart';
import 'package:base_getx/core/models/overtime/overtime.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class NotificationRouterHelper {
  static void handleNotification(NotificationDataModel? data) {
    // print("datadatadata$data");
    if (data == null || data.type == null) {
      // Optional: Show warning hoặc không làm gì cả
      return;
    }

    // Giảm badge count khi xử lý thông báo
    // BadgeHelper.decrementBadgeCount();

    switch (data.type) {
      // Nếu là bản thân vào xem chi tiết đăng ký
      case 'leave':
        Get.toNamed(
          Routes.leaveRequestDetail,
          arguments: {
            "leave": Leave(id: data.leaveId ?? (data.recordId ?? -1)),
            "isMyRequest": data.role != 'manager' ? true : false,
          },
        );
        break;
      case 'overtime_detail':
        Get.toNamed(
          Routes.overTimeDetail,
          arguments: {
            "overtime": OverTime(id: data.recordId ?? -1),
            "isMyRequest": data.role != 'manager' ? true : false,
          },
        );
        break;

      case 'mission_detail':
        Get.toNamed(
          Routes.businessDetail,
          arguments: {
            "business": BusinessModel(id: data.recordId ?? -1, state: ''),
            "isMyRequest": data.role != 'manager' ? true : false,
            "isWorkFromHome": false,
          },
        );
        break;
      case 'hr.adjustment.time':
        Get.toNamed(
          Routes.requestInOutPage,
          arguments: data.role != 'manager' ? true : false,
        );
        break;
      case 'payment.request':
        Get.toNamed(
          Routes.detailRequestPage,
          arguments: {
            'id': data.approvalId ?? 0, // id phê duyệt
            'idPaymentRequest': data.recordId,
            'system_registry_id': data.systemRegistryId,
            'isMyRequest': data.role != 'manager' ? true : false,
          },
        );
        break;
      case 'training':
        Get.toNamed(
          Routes.businessDetail,
          arguments: {
            "business": BusinessModel(id: data.recordId ?? -1, state: ''),
            "isMyRequest": data.role != 'manager' ? true : false,
            "isWorkFromHome": false,
          },
        );
        break;
      case 'wfh':
        Get.toNamed(
          Routes.businessDetail,
          arguments: {
            "business": BusinessModel(id: data.recordId ?? -1, state: ''),
            "isMyRequest": data.role != 'manager' ? true : false,
            "isWorkFromHome": true,
          },
        );
        break;
      case 'business_trip':
        Get.toNamed(
          Routes.businessDetail,
          arguments: {
            "business": BusinessModel(id: data.recordId ?? -1, state: ''),
            "isMyRequest": data.role != 'manager' ? true : false,
            "isWorkFromHome": false,
          },
        );
        break;
      default:
        Get.toNamed(Routes.notifications);
        break;
    }
  }

  static void handleNotificationFromMap(Map<String, dynamic> data) {
    print("datadatadata$data");
    try {
      final model = NotificationDataModel.fromJson(data);
      handleNotification(model);
    } catch (e) {
      debugPrint('Loi xu ly notification map: $e');
    }
  }
}
