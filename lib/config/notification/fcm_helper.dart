import 'dart:convert';

import 'package:base_getx/config/notification/notification_router_helper.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FcmHelper {
  // Instance quản lý Firebase Messaging.
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  // Instance quản lý Local Notifications (để hiển thị thông báo khi app đang chạy).
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  // Dữ liệu thông báo ban đầu (initial) đang chờ xử lý.
  static Map<String, dynamic>? pendingInitialNotificationData;

  // Kênh thông báo Android mặc định (được dùng khi app đang ở foreground).
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'default_channel_id',
    'Thông báo mặc định',
    description: 'Kênh thông báo dùng khi app đang mở',
    importance: Importance.high,
  );

  /// Hàm khởi tạo chính cho FCM và Local Notifications.
  /// Gọi trong main() sau Firebase.initializeApp().
  static Future<void> setupFcmNotification() async {
    try {
      // 1. Khởi tạo cấu hình cho Local Notifications.
      await _initLocalNotifications();

      // 2. Lấy trạng thái quyền thông báo hiện tại.
      NotificationSettings settings = await _messaging.getNotificationSettings();
      //   debugPrint('[FCM] Permission: ${settings.authorizationStatus}');

      // 3. Xin lại quyền nếu chưa được xác định hoặc bị từ chối.
      if (settings.authorizationStatus == AuthorizationStatus.notDetermined ||
          settings.authorizationStatus == AuthorizationStatus.denied) {
        settings = await _messaging.requestPermission();
        // debugPrint('[FCM] Requested, new: ${settings.authorizationStatus}');

        if (settings.authorizationStatus != AuthorizationStatus.authorized &&
            settings.authorizationStatus != AuthorizationStatus.provisional) {
          //   debugPrint('[FCM] Permission denied by user');
          return;
        }
      }

      // 4. Cấu hình hiển thị thông báo khi app ở foreground (chủ yếu cho iOS).
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // 5. iOS: Chờ APNs token sẵn sàng (nếu cần) trước khi lấy FCM token.
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        String? apnsToken;
        int retry = 0;
        while (apnsToken == null && retry < 5) {
          apnsToken = await _messaging.getAPNSToken();
          if (apnsToken == null) {
            // debugPrint('[FCM] Waiting for APNs token...');
            await Future.delayed(const Duration(milliseconds: 500));
          }
          retry++;
        }
        // debugPrint('[FCM] APNs token: $apnsToken');
      }

      // 6. Lấy FCM token và lưu vào PreferenceSource.
      final token = await _messaging.getToken();
      if (token != null) {
        // debugPrint("[FCM] Token: $token");
        PreferenceSource.call.putFcmToken(token);
      } else {
        // debugPrint('[FCM] Token is null');
      }

      // 7. Thiết lập lắng nghe sự kiện Token refresh.
      _messaging.onTokenRefresh.listen(
        (newToken) {
          //   debugPrint("[FCM] Token refreshed: $newToken");
          PreferenceSource.call.putFcmToken(newToken);
        },
        onError: (err) => debugPrint('[FCM] Token refresh error: $err'),
      );

      // 8. Thiết lập lắng nghe thông báo khi app ở Foreground.
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        // debugPrint('Foreground push: ${message.toMap()}');
        _showInAppNotification(message); // Hiển thị thông báo bằng Local Notification
      });

      // 9. Thiết lập handler cho thông báo khi app ở Background/Terminated.
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    } catch (e, stack) {
      debugPrint('[FCM] Setup error: $e\n$stack');
    }
  }

  // Khởi tạo và cấu hình Flutter Local Notifications.
  static Future<void> _initLocalNotifications() async {
    // Cấu hình khởi tạo cho Android (sử dụng icon mặc định).
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    // Cấu hình khởi tạo cho iOS.
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);

    await _localNotifications.initialize(
      settings,
      // Xử lý khi user nhấn vào thông báo (app ở foreground)
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        // debugPrint('Notification tapped (foreground): $payload');
        if (payload != null) {
          try {
            final data = jsonDecode(payload) as Map<String, dynamic>;
            NotificationRouterHelper.handleNotificationFromMap(data);
          } catch (e) {
            debugPrint('Error parsing payload: $e');
          }
        }
      },
      // Xử lý khi user nhấn vào thông báo (app ở background/terminated)
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // Tạo kênh thông báo cho Android.
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  // Hiển thị thông báo bằng Local Notification khi app đang chạy (Foreground).
  static void _showInAppNotification(RemoteMessage message) {
    final notification = message.notification;
    final android = notification?.android;

    if (notification != null && android != null) {
      _localNotifications.show(
        notification.hashCode,
        notification.title ?? 'Thông báo',
        notification.body ?? '',
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.max,
            priority: Priority.high,

            // Thêm hiển thị nội dung lớn rõ hơn (BigTextStyleInformation).
            styleInformation: BigTextStyleInformation(
              notification.body ?? '',
              contentTitle: notification.title ?? 'Thông báo',
            ),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: jsonEncode(message.data), // Đính kèm data vào payload
      );
    }
  }

  // Thiết lập lắng nghe và xử lý tương tác (tapped) với thông báo.
  static Future<void> handlingInteraction() async {
    try {
      // 1. Xử lý thông báo đã mở ứng dụng từ trạng thái Terminated (đã đóng).
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageOpen(initialMessage);
      }

      // 2. Lắng nghe thông báo đã mở ứng dụng từ trạng thái Background.
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpen);
    } catch (e) {
      debugPrint('[FCM] Interaction error: $e');
    }
  }

  // Xử lý chung khi người dùng nhấn vào thông báo (mở app).
  static void _handleMessageOpen(RemoteMessage message) {
    // debugPrint('Notification opened: ${message.toMap()}');
    // Đợi 500ms để đảm bảo Navigator/Router đã sẵn sàng.
    Future.delayed(const Duration(milliseconds: 500), () {
      NotificationRouterHelper.handleNotificationFromMap(message.data);
    });
  }

  // Kiểm tra và lưu thông báo khởi tạo (nếu có) khi app khởi động.
  static Future<void> checkInitialMessage() async {
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      //   debugPrint('Received initial FCM message');
      pendingInitialNotificationData = initialMessage.data;
    }
  }
}

// ========================================================================
// HÀM XỬ LÝ ĐỘC LẬP (TOP-LEVEL FUNCTIONS)
// ========================================================================

// Xử lý khi user nhấn vào thông báo khi app ở trạng thái Background/Terminated.
// Cần annotation @pragma('vm:entry-point').
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  final payload = response.payload;
//   debugPrint('Notification tapped (background): $payload');

  if (payload != null) {
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      NotificationRouterHelper.handleNotificationFromMap(data);
    } catch (e) {
      debugPrint('Error parsing background payload: $e');
    }
  }
}

// Xử lý khi nhận thông báo ở isolate background (app ở Background/Terminated).
// Cần annotation @pragma('vm:entry-point').
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Lưu ý: Không thể truy cập UI trong isolate này.
//   debugPrint('Background FCM message: ${message.toMap()}');
}
