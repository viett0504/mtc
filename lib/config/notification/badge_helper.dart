// import 'package:flutter_app_badger/flutter_app_badger.dart';
// import 'package:flutter/foundation.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// /// Helper quản lý số badge (số đếm thông báo) trên app icon
// class BadgeHelper {
//   static const String _badgeCountKey = 'badge_count';

//   /// Kiểm tra thiết bị có hỗ trợ badge không
//   static Future<bool> isSupported() async {
//     try {
//       return await FlutterAppBadger.isAppBadgeSupported();
//     } catch (e) {
//       debugPrint('Loi kiem tra ho tro badge: $e');
//       return false;
//     }
//   }

//   /// Lấy số badge hiện tại từ storage
//   static Future<int> getBadgeCount() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       return prefs.getInt(_badgeCountKey) ?? 0;
//     } catch (e) {
//       debugPrint('Loi lay badge count: $e');
//       return 0;
//     }
//   }

//   /// Lưu số badge vào storage
//   static Future<void> _saveBadgeCount(int count) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setInt(_badgeCountKey, count);
//     } catch (e) {
//       debugPrint('Loi luu badge count: $e');
//     }
//   }

//   /// Đặt số badge cụ thể
//   static Future<void> setBadgeCount(int count) async {
//     try {
//       if (await isSupported()) {
//         if (count > 0) {
//           await FlutterAppBadger.updateBadgeCount(count);
//           debugPrint('Da set badge count: $count');
//         } else {
//           await FlutterAppBadger.removeBadge();
//           debugPrint('Da xoa badge');
//         }
//         await _saveBadgeCount(count);
//       } else {
//         debugPrint('Thiet bi khong ho tro badge');
//       }
//     } catch (e) {
//       debugPrint('Loi set badge count: $e');
//     }
//   }

//   /// Tăng badge lên 1
//   static Future<void> incrementBadgeCount() async {
//     try {
//       int currentCount = await getBadgeCount();
//       int newCount = currentCount + 1;
//       await setBadgeCount(newCount);
//     } catch (e) {
//       debugPrint('Loi tang badge count: $e');
//     }
//   }

//   /// Giảm badge xuống 1
//   static Future<void> decrementBadgeCount() async {
//     try {
//       int currentCount = await getBadgeCount();
//       int newCount = currentCount > 0 ? currentCount - 1 : 0;
//       await setBadgeCount(newCount);
//     } catch (e) {
//       debugPrint('Loi giam badge count: $e');
//     }
//   }

//   /// Xóa badge (set về 0)
//   static Future<void> clearBadge() async {
//     await setBadgeCount(0);
//   }

//   /// Thêm số lượng badge
//   static Future<void> addBadgeCount(int count) async {
//     try {
//       int currentCount = await getBadgeCount();
//       int newCount = currentCount + count;
//       await setBadgeCount(newCount);
//     } catch (e) {
//       debugPrint('Loi them badge count: $e');
//     }
//   }
// }
