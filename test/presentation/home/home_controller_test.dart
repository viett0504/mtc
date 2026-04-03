import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/models/location/attendance_location.dart';
import 'package:base_getx/core/repository/blog_repo.dart';
import 'package:base_getx/core/repository/face_repo.dart';
import 'package:base_getx/core/repository/notification_repo.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/presentation/home/controller.dart';
import 'package:base_getx/presentation/notification/controller/notification_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ─── Fake NotificationRepository ─────────────────────────────────────────────

class FakeNotificationRepository extends Fake implements NotificationRepository {}

// ─── Fake BlogRepository ──────────────────────────────────────────────────────

class FakeBlogRepository extends Fake implements BlogRepository {
  // Results per category slug
  final Map<String, BlogFeedResponse> results = {};
  Exception? exception;

  bool getCalled = false;
  final List<String> calledSlugs = [];

  @override
  Future<BlogFeedResponse> getListBannerWp({
    required String categorySlug,
    int page = 1,
    int perPage = 10,
  }) async {
    getCalled = true;
    calledSlugs.add(categorySlug);
    if (exception != null) throw exception!;
    return results[categorySlug] ?? BlogFeedResponse(posts: []);
  }
}

// ─── Fake FaceRepository ──────────────────────────────────────────────────────

class FakeFaceRepository extends Fake implements FaceRepository {
  List<AttendanceLocation> locationsResult = [];
  Exception? locationsException;
  bool locationsCalled = false;

  @override
  Future<List<AttendanceLocation>> getAttendanceLocations() async {
    locationsCalled = true;
    if (locationsException != null) throw locationsException!;
    return locationsResult;
  }
}

// ─── Fake UserRepository ──────────────────────────────────────────────────────

class FakeUserRepository extends Fake implements UserRepository {
  @override
  String get userImg => '';
  @override
  int get userId => 1;
  @override
  String get accessToken => 'fake-token';
  @override
  bool get isLogin => true;
  @override
  String get userLogin => '{"partner_id": 0}';
}

// ─── Fake PreferenceSource ────────────────────────────────────────────────────

class FakePreferenceSource extends Fake implements PreferenceSource {
  String? savedLocationJson;
  bool putCalled = false;
  Exception? putException;

  @override
  Future<bool> putLocationCompany(String listCompany) async {
    putCalled = true;
    savedLocationJson = listCompany;
    if (putException != null) throw putException!;
    return true;
  }

  @override
  bool get isLogin => true;
  @override
  String get accessToken => 'fake-token';
  @override
  int get userId => 1;
  @override
  String get fcmToken => '';
  @override
  String get userImage => '';
}

// ─── Fake NotificationController ─────────────────────────────────────────────

class FakeNotificationController extends NotificationController {
  bool getNotificationCalled = false;
  int fakeTotal = 0;
  Exception? notificationException;

  @override
  void onInit() {
    // Skip network calls
  }

  @override
  Future<void> getNotification({
    NotificationState? state,
    bool isRefresh = false,
  }) async {
    getNotificationCalled = true;
    if (notificationException != null) throw notificationException!;
    totalRecord.value = fakeTotal;
  }
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

BlogFeedPost _makePost({int id = 1, String title = 'Tin tức'}) => BlogFeedPost(
      id: id,
      title: title,
      url: 'https://example.com/$id',
      featuredImage: null,
    );

BlogFeedResponse _makeResponse({List<BlogFeedPost>? posts}) =>
    BlogFeedResponse(posts: posts ?? []);

AttendanceLocation _makeLocation({int id = 1}) => AttendanceLocation(
      id: id,
      name: 'VP $id',
      lat: 21.0,
      long: 105.0,
      epsilon: 100.0,
    );

// ─── Test setup helpers ───────────────────────────────────────────────────────

void _registerDeps({
  required FakeBlogRepository blogRepo,
  required FakeFaceRepository faceRepo,
  required FakePreferenceSource prefSource,
}) {
  void unregisterIfExist<T extends Object>() {
    if (Injection.locator.isRegistered<T>()) {
      Injection.locator.unregister<T>();
    }
  }

  unregisterIfExist<BlogRepository>();
  unregisterIfExist<FaceRepository>();
  unregisterIfExist<UserRepository>();
  unregisterIfExist<PreferenceSource>();
  unregisterIfExist<NotificationRepository>();

  Injection.locator.registerSingleton<BlogRepository>(blogRepo);
  Injection.locator.registerSingleton<FaceRepository>(faceRepo);
  Injection.locator.registerSingleton<UserRepository>(FakeUserRepository());
  Injection.locator.registerSingleton<PreferenceSource>(prefSource);
  Injection.locator.registerSingleton<NotificationRepository>(FakeNotificationRepository());
}

void _unregisterDeps() {
  void unregisterIfExist<T extends Object>() {
    if (Injection.locator.isRegistered<T>()) {
      Injection.locator.unregister<T>();
    }
  }
  unregisterIfExist<BlogRepository>();
  unregisterIfExist<FaceRepository>();
  unregisterIfExist<UserRepository>();
  unregisterIfExist<PreferenceSource>();
  unregisterIfExist<NotificationRepository>();
}

// ─── Main ─────────────────────────────────────────────────────────────────────

void main() {
  late HomeController controller;
  late FakeBlogRepository fakeBlogRepo;
  late FakeFaceRepository fakeFaceRepo;
  late FakePreferenceSource fakePrefSource;
  late FakeNotificationController fakeNotificationController;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeBlogRepo = FakeBlogRepository();
    fakeFaceRepo = FakeFaceRepository();
    fakePrefSource = FakePreferenceSource();

    // 1) Register GetIt deps FIRST — NotificationController constructor needs NotificationRepository
    _registerDeps(
      blogRepo: fakeBlogRepo,
      faceRepo: fakeFaceRepo,
      prefSource: fakePrefSource,
    );

    // 2) THEN create FakeNotificationController (which extends NotificationController)
    fakeNotificationController = FakeNotificationController();

    // 3) Register it with Get so HomeController._loadNotificationCount() finds it
    Get.put<NotificationController>(fakeNotificationController, permanent: true);

    // 4) Create HomeController last
    controller = Get.put(HomeController());
  });

  tearDown(() {
    Get.reset();
    _unregisterDeps();
  });


  // ── Initialization ──────────────────────────────────────────────────────────
  group('HomeController - Initialization', () {
    test('indexCarousel is 0 initially', () {
      expect(controller.indexCarousel, 0);
    });

    test('indexTab is 0 initially', () {
      expect(controller.indexTab, 0);
    });

    test('notificationCount is 0 initially', () {
      expect(controller.notificationCount.value, 0);
    });

    test('listNewsNS is empty initially', () {
      expect(controller.listNewsNS, isEmpty);
    });

    test('listNewsMKT is empty initially', () {
      expect(controller.listNewsMKT, isEmpty);
    });

    test('isLoadingNews is false initially', () {
      expect(controller.isLoadingNews.value, isFalse);
    });

    test('isLoadingLocations is false initially', () {
      expect(controller.isLoadingLocations.value, isFalse);
    });

    test('newsLoadError is null initially', () {
      expect(controller.newsLoadError.value, isNull);
    });

    test('locationsLoadError is null initially', () {
      expect(controller.locationsLoadError.value, isNull);
    });
  });

  // ── setCarouselAt ───────────────────────────────────────────────────────────
  group('HomeController - setCarouselAt', () {
    test('updates indexCarousel to given value', () {
      controller.setCarouselAt(3);
      expect(controller.indexCarousel, 3);
    });

    test('updates indexCarousel to 0', () {
      controller.setCarouselAt(5);
      controller.setCarouselAt(0);
      expect(controller.indexCarousel, 0);
    });

    test('consecutive calls update correctly', () {
      controller.setCarouselAt(1);
      controller.setCarouselAt(2);
      controller.setCarouselAt(3);
      expect(controller.indexCarousel, 3);
    });
  });

  // ── setTabAt ────────────────────────────────────────────────────────────────
  group('HomeController - setTabAt', () {
    test('updates indexTab to given value', () {
      controller.setTabAt(1);
      expect(controller.indexTab, 1);
    });

    test('updates indexTab to 0', () {
      controller.setTabAt(2);
      controller.setTabAt(0);
      expect(controller.indexTab, 0);
    });

    test('consecutive calls update correctly', () {
      controller.setTabAt(1);
      controller.setTabAt(2);
      expect(controller.indexTab, 2);
    });
  });

  // ── refreshBanners ──────────────────────────────────────────────────────────
  group('HomeController - refreshBanners', () {
    test('success: populates listNewsNS with NS banner posts', () async {
      fakeBlogRepo.results['ban-tin-nhan-su'] = _makeResponse(
        posts: [_makePost(id: 1, title: 'Tin NS 1'), _makePost(id: 2, title: 'Tin NS 2')],
      );
      fakeBlogRepo.results['ban-tin-marketing'] = _makeResponse(posts: []);

      await controller.refreshBanners();

      expect(controller.listNewsNS.length, 2);
      expect(controller.listNewsNS.first.title, 'Tin NS 1');
    });

    test('success: populates listNewsMKT with MKT banner posts', () async {
      fakeBlogRepo.results['ban-tin-nhan-su'] = _makeResponse(posts: []);
      fakeBlogRepo.results['ban-tin-marketing'] = _makeResponse(
        posts: [_makePost(id: 10, title: 'MKT 1')],
      );

      await controller.refreshBanners();

      expect(controller.listNewsMKT.length, 1);
      expect(controller.listNewsMKT.first.title, 'MKT 1');
    });

    test('success: calls both NS and MKT slugs', () async {
      fakeBlogRepo.results['ban-tin-nhan-su'] = _makeResponse(posts: [_makePost()]);
      fakeBlogRepo.results['ban-tin-marketing'] = _makeResponse(posts: [_makePost(id: 2)]);

      await controller.refreshBanners();

      expect(fakeBlogRepo.calledSlugs, containsAll(['ban-tin-nhan-su', 'ban-tin-marketing']));
    });

    test('success: empty posts response does not update lists', () async {
      // pre-populate from a previous load
      controller.listNewsNS.addAll([_makePost()]);
      fakeBlogRepo.results['ban-tin-nhan-su'] = _makeResponse(posts: []);
      fakeBlogRepo.results['ban-tin-marketing'] = _makeResponse(posts: []);

      await controller.refreshBanners();

      // Empty posts → list unchanged (controller only calls assignAll if posts.isNotEmpty)
      expect(controller.listNewsNS.length, 1);
    });

    test('success: isLoadingNews resets to false after load', () async {
      fakeBlogRepo.results['ban-tin-nhan-su'] = _makeResponse(posts: []);
      fakeBlogRepo.results['ban-tin-marketing'] = _makeResponse(posts: []);

      await controller.refreshBanners();

      expect(controller.isLoadingNews.value, isFalse);
    });

    test('error: sets newsLoadError on exception', () async {
      fakeBlogRepo.exception = Exception('Network error');

      await controller.refreshBanners();

      expect(controller.newsLoadError.value, isNotNull);
      expect(controller.newsLoadError.value, contains('tin tức'));
    });

    test('error: isLoadingNews resets to false after error', () async {
      fakeBlogRepo.exception = Exception('Error');

      await controller.refreshBanners();

      expect(controller.isLoadingNews.value, isFalse);
    });

    test('error: clears newsLoadError on successful reload after error', () async {
      fakeBlogRepo.exception = Exception('Error');
      await controller.refreshBanners();
      expect(controller.newsLoadError.value, isNotNull);

      fakeBlogRepo.exception = null;
      fakeBlogRepo.results['ban-tin-nhan-su'] = _makeResponse(posts: []);
      fakeBlogRepo.results['ban-tin-marketing'] = _makeResponse(posts: []);

      await controller.refreshBanners();
      expect(controller.newsLoadError.value, isNull);
    });
  });

  // ── refreshAttendanceLocations ──────────────────────────────────────────────
  group('HomeController - refreshAttendanceLocations', () {
    test('success: fetches locations and saves to preference', () async {
      fakeFaceRepo.locationsResult = [_makeLocation(id: 1), _makeLocation(id: 2)];

      await controller.refreshAttendanceLocations();

      expect(fakeFaceRepo.locationsCalled, isTrue);
      expect(fakePrefSource.putCalled, isTrue);
    });

    test('success: saved JSON string is non-empty', () async {
      fakeFaceRepo.locationsResult = [
        AttendanceLocation(id: 5, name: 'VP HN', lat: 21.0, long: 105.0, epsilon: 50.0),
      ];

      await controller.refreshAttendanceLocations();

      expect(fakePrefSource.savedLocationJson, isNotNull);
      expect(fakePrefSource.savedLocationJson!.contains('VP HN'), isTrue);
    });

    test('success: empty locations saves empty JSON array', () async {
      fakeFaceRepo.locationsResult = [];

      await controller.refreshAttendanceLocations();

      expect(fakePrefSource.savedLocationJson, '[]');
    });

    test('success: isLoadingLocations resets to false', () async {
      fakeFaceRepo.locationsResult = [];

      await controller.refreshAttendanceLocations();

      expect(controller.isLoadingLocations.value, isFalse);
    });

    test('error: sets locationsLoadError on exception', () async {
      fakeFaceRepo.locationsException = Exception('GPS error');

      await controller.refreshAttendanceLocations();

      expect(controller.locationsLoadError.value, isNotNull);
    });

    test('error: isLoadingLocations resets to false on error', () async {
      fakeFaceRepo.locationsException = Exception('Error');

      await controller.refreshAttendanceLocations();

      expect(controller.isLoadingLocations.value, isFalse);
    });

    test('error: clears locationsLoadError on successful reload', () async {
      fakeFaceRepo.locationsException = Exception('Error');
      await controller.refreshAttendanceLocations();
      expect(controller.locationsLoadError.value, isNotNull);

      fakeFaceRepo.locationsException = null;
      fakeFaceRepo.locationsResult = [];
      await controller.refreshAttendanceLocations();

      expect(controller.locationsLoadError.value, isNull);
    });
  });

  // ── refreshNotificationCount ────────────────────────────────────────────────
  group('HomeController - refreshNotificationCount', () {
    test('success: updates notificationCount from NotificationController', () async {
      fakeNotificationController.fakeTotal = 5;

      await controller.refreshNotificationCount();

      expect(controller.notificationCount.value, 5);
    });

    test('success: notificationCount remains 0 when total is 0', () async {
      fakeNotificationController.fakeTotal = 0;

      await controller.refreshNotificationCount();

      expect(controller.notificationCount.value, 0);
    });

    test('error: sets notificationCount to 0 on exception', () async {
      controller.notificationCount.value = 10;
      fakeNotificationController.notificationException = Exception('Network error');

      await controller.refreshNotificationCount();

      expect(controller.notificationCount.value, 0);
    });

    test('calls getNotification on notification controller', () async {
      fakeNotificationController.fakeTotal = 3;

      await controller.refreshNotificationCount();

      expect(fakeNotificationController.getNotificationCalled, isTrue);
    });
  });

  // ── hasLoadedInitialData ─────────────────────────────────────────────────────
  group('HomeController - hasLoadedInitialData', () {
    test('refreshBanners does not skip when hasLoadedInitialData is true', () async {
      controller.hasLoadedInitialData.value = true;
      fakeBlogRepo.results['ban-tin-nhan-su'] = _makeResponse(
        posts: [_makePost(id: 99, title: 'Force Reload')],
      );
      fakeBlogRepo.results['ban-tin-marketing'] = _makeResponse(posts: []);

      // refreshBanners always loads (not guarded by hasLoadedInitialData)
      await controller.refreshBanners();

      expect(controller.listNewsNS.length, 1);
      expect(fakeBlogRepo.getCalled, isTrue);
    });
  });

  // ── refreshAllData ──────────────────────────────────────────────────────────
  group('HomeController - refreshAllData (via separate load methods)', () {
    // Since refreshAllData calls Get.showSnackbar which crashes in testMode,
    // we verify the individual sub-calls that it orchestrates.

    test('refreshBanners + refreshAttendanceLocations both work independently', () async {
      fakeBlogRepo.results['ban-tin-nhan-su'] = _makeResponse(posts: [_makePost()]);
      fakeBlogRepo.results['ban-tin-marketing'] = _makeResponse(posts: []);
      fakeFaceRepo.locationsResult = [_makeLocation()];

      await controller.refreshBanners();
      await controller.refreshAttendanceLocations();

      expect(fakeBlogRepo.getCalled, isTrue);
      expect(fakeFaceRepo.locationsCalled, isTrue);
    });

    test('refreshNotificationCount + refreshBanners work sequentially', () async {
      fakeNotificationController.fakeTotal = 7;
      fakeBlogRepo.results['ban-tin-nhan-su'] = _makeResponse(posts: [_makePost(id: 200)]);
      fakeBlogRepo.results['ban-tin-marketing'] = _makeResponse(posts: []);

      await controller.refreshNotificationCount();
      await controller.refreshBanners();

      expect(controller.notificationCount.value, 7);
      expect(fakeBlogRepo.getCalled, isTrue);
    });
  });

  // ── Model tests ──────────────────────────────────────────────────────────────
  group('BlogFeedPost model', () {
    test('constructs with all fields', () {
      final post = BlogFeedPost(id: 1, title: 'Hello', url: 'https://example.com');
      expect(post.id, 1);
      expect(post.title, 'Hello');
      expect(post.url, 'https://example.com');
      expect(post.featuredImage, isNull);
    });

    test('constructs with nulls', () {
      final post = BlogFeedPost();
      expect(post.id, isNull);
      expect(post.title, isNull);
    });
  });

  group('BlogFeedResponse model', () {
    test('posts is accessible', () {
      final res = BlogFeedResponse(posts: [_makePost(id: 1)]);
      expect(res.posts?.length, 1);
    });

    test('empty posts is null safe', () {
      final res = BlogFeedResponse();
      expect(res.posts?.isNotEmpty ?? false, isFalse);
    });
  });
}
