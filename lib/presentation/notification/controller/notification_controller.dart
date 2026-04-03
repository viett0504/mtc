import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/models/notification/notification_model.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/notification_repo.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

enum NotificationState {
  all,
  not_viewed,
  viewed,
}

class NotificationController extends GetxController {
  static NotificationController get call => Get.find();
  final _notificationRepo = NotificationRepository.call;

  UserRepository get _userRepository => UserRepository.call;
  var allNotifications = <NotificationModel>[].obs;
  var notViewedNotifications = <NotificationModel>[].obs;
  var viewedNotifications = <NotificationModel>[].obs;
  final RefreshController allRefreshController = RefreshController(initialRefresh: false);
  final RefreshController notViewedRefreshController = RefreshController(initialRefresh: false);
  final RefreshController viewedRefreshController = RefreshController(initialRefresh: false);
  int allPage = 1;
  int notViewedPage = 1;
  int viewedPage = 1;
  bool hasMoreAll = true;
  bool hasMoreNotViewed = true;
  bool hasMoreViewed = true;
  final totalRecord = 0.obs;

  var isLoading = true.obs;

  void initData() async {
    await Future.wait([
      getNotification(state: NotificationState.all), // all
      getNotification(state: NotificationState.not_viewed),
      getNotification(state: NotificationState.viewed),
    ]);
  }

  Future<void> markNotificationViewed(int id) async {
    return await _notificationRepo.markNotificationViewed(id);
  }

  Future<void> getNotification({
    NotificationState? state,
    bool isRefresh = false,
  }) async {
    try {
      if (isRefresh) {
        switch (state ?? NotificationState.all) {
          case NotificationState.all:
            allPage = 1;
            hasMoreAll = true;
            allNotifications.clear();
            break;
          case NotificationState.not_viewed:
            notViewedPage = 1;
            hasMoreNotViewed = true;
            notViewedNotifications.clear();
            break;
          case NotificationState.viewed:
            viewedPage = 1;
            hasMoreViewed = true;
            viewedNotifications.clear();
            break;
        }
      }

      var user = UserLogin.userLoginFromJson(_userRepository.userLogin);
      final currentPage = _getCurrentPage(state);
      final result = await _notificationRepo.getListNotification(
        user.partnerId,
        state: state?.name,
        page: currentPage,
      );

      final list = result.result;
      final records = result.totalRecord ?? 0;
      if(records > 0) {
        totalRecord.value = records;
      } else if (isRefresh) {
        totalRecord.value = list.length;
      }

      if (list.isEmpty) {
        _setHasMore(state, false);
        return;
      }

      switch (state ?? NotificationState.all) {
        case NotificationState.all:
          allNotifications.addAll(list);
          allPage++;
          break;
        case NotificationState.not_viewed:
          notViewedNotifications.addAll(list);
          notViewedPage++;
          break;
        case NotificationState.viewed:
          viewedNotifications.addAll(list);
          viewedPage++;
          break;
      }
    } catch (e) {
      print('Lỗi khi lấy thông báo: $e');
    } finally {
      isLoading.value = false;
    }
  }

  int _getCurrentPage(NotificationState? state) {
    switch (state ?? NotificationState.all) {
      case NotificationState.all:
        return allPage;
      case NotificationState.not_viewed:
        return notViewedPage;
      case NotificationState.viewed:
        return viewedPage;
    }
  }

  void _setHasMore(NotificationState? state, bool value) {
    switch (state ?? NotificationState.all) {
      case NotificationState.all:
        hasMoreAll = value;
        break;
      case NotificationState.not_viewed:
        hasMoreNotViewed = value;
        break;
      case NotificationState.viewed:
        hasMoreViewed = value;
        break;
    }
  }

  bool canLoadMore(NotificationState? state) {
    switch (state ?? NotificationState.all) {
      case NotificationState.all:
        return hasMoreAll;
      case NotificationState.not_viewed:
        return hasMoreNotViewed;
      case NotificationState.viewed:
        return hasMoreViewed;
    }
  }

  Map<String, List<NotificationModel>> groupByDate(
    List<NotificationModel> list,
  ) {
    final now = DateTime.now();
    final todayStr = DateFormat('dd.MM.yyyy').format(now);

    Map<String, List<NotificationModel>> grouped = {};

    for (var item in list) {
      final date = DateTime.tryParse(item.sendDate ?? '');
      if (date == null) continue;

      final key = DateFormat('dd.MM.yyyy').format(date);
      final groupKey = key == todayStr ? 'Hôm nay' : key;

      grouped.putIfAbsent(groupKey, () => []);
      grouped[groupKey]!.add(item);
    }

    // Sắp xếp theo ngày giảm dần (mới nhất lên trước)
    final sorted = Map.fromEntries(
      grouped.entries.toList()
        ..sort((a, b) {
          if (a.key == 'Hôm nay') return -1;
          if (b.key == 'Hôm nay') return 1;
          final aDate = DateFormat('dd.MM.yyyy').parse(a.key);
          final bDate = DateFormat('dd.MM.yyyy').parse(b.key);
          return bDate.compareTo(aDate);
        }),
    );

    return sorted;
  }
}
