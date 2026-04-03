import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/notification/notification_model.dart';
import 'package:base_getx/core/repository/notification_repo.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/presentation/notification/controller/notification_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// ==================== FAKES ====================

class FakeNotificationRepository extends Fake implements NotificationRepository {
  bool getListNotificationCalled = false;
  bool markNotificationViewedCalled = false;
  int callCount = 0;

  @override
  Future<ListData<NotificationModel>> getListNotification(
    int partnerId, {
    String? state,
    int page = 1,
    int size = 20,
  }) async {
    getListNotificationCalled = true;
    callCount++;
    
    // Return empty list only if we want to test "no more data"
    if (page > 2) {
      return ListData<NotificationModel>(result: [], totalRecord: 2);
    }

    return ListData<NotificationModel>(
      result: [
        NotificationModel(
          id: page, 
          name: 'Notif $page', 
          message: 'Message $page', 
          sendDate: DateTime.now().toIso8601String(),
          state: state ?? 'all',
        ),
      ],
      totalRecord: 10,
    );
  }

  @override
  Future<void> markNotificationViewed(int id) async {
    markNotificationViewedCalled = true;
  }
}

class FakeUserRepository extends Fake implements UserRepository {
  @override
  String get userLogin => '{"partner_id": 1}';
}

// ==================== TEST SUITE ====================

void main() {
  late NotificationController controller;
  late FakeNotificationRepository fakeRepo;
  late FakeUserRepository fakeUserRepo;

  setUp(() {
    Get.reset();
    
    fakeRepo = FakeNotificationRepository();
    fakeUserRepo = FakeUserRepository();

    if (Injection.locator.isRegistered<NotificationRepository>()) {
      Injection.locator.unregister<NotificationRepository>();
    }
    Injection.locator.registerSingleton<NotificationRepository>(fakeRepo);

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeUserRepo);

    controller = Get.put(NotificationController());
  });

  tearDown(() {
    Get.reset();
  });

  group('NotificationController - Initialization', () {
    test('initData calls getNotification for all states', () async {
      controller.initData();
      // Wait for async calls inside void method
      await Future.delayed(Duration.zero);
      expect(fakeRepo.callCount, 3);
      expect(controller.allNotifications.isNotEmpty, isTrue);
      expect(controller.notViewedNotifications.isNotEmpty, isTrue);
      expect(controller.viewedNotifications.isNotEmpty, isTrue);
    });
  });

  group('NotificationController - Fetching Notifications', () {
    test('getNotification updates allNotifications correctly', () async {
      await controller.getNotification(state: NotificationState.all, isRefresh: true);
      expect(fakeRepo.getListNotificationCalled, isTrue);
      expect(controller.allNotifications.length, 1);
      expect(controller.allPage, 2);
    });

    test('getNotification handles empty list and hasMore', () async {
      // Simulate no more data
      controller.allPage = 3; 
      await controller.getNotification(state: NotificationState.all);
      expect(controller.hasMoreAll, isFalse);
    });
  });

  group('NotificationController - Logic', () {
    test('markNotificationViewed triggers repository', () async {
      await controller.markNotificationViewed(1);
      expect(fakeRepo.markNotificationViewedCalled, isTrue);
    });

    test('groupByDate groups notifications correctly', () {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      
      final list = [
        NotificationModel(id: 1, sendDate: now.toIso8601String()),
        NotificationModel(id: 2, sendDate: yesterday.toIso8601String()),
      ];

      final grouped = controller.groupByDate(list);
      expect(grouped.containsKey('Hôm nay'), isTrue);
      expect(grouped.containsKey(DateFormat('dd.MM.yyyy').format(yesterday)), isTrue);
    });

    test('canLoadMore returns correct state', () {
      controller.hasMoreAll = true;
      expect(controller.canLoadMore(NotificationState.all), isTrue);
      
      controller.hasMoreAll = false;
      expect(controller.canLoadMore(NotificationState.all), isFalse);
    });
  });
}
