import 'dart:convert';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/models/location/attendance_location.dart';
import 'package:base_getx/core/repository/face_repo.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/presentation/notification/controller/notification_controller.dart';
import 'package:carousel_slider/carousel_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  static HomeController get call => Get.find();

  // ==================== REPOSITORIES ====================
  BlogRepository get _blogRepository => BlogRepository.call;
  UserRepository get _userRepository => UserRepository.call;
  FaceRepository get _faceRepo => FaceRepository.call;
  PreferenceSource get preferenceSource => Injection.locator<PreferenceSource>();

  // Expose userRepository nếu cần thiết
  UserRepository get userRepository => _userRepository;

  // ==================== STATE MANAGEMENT ====================
  final sliderController = CarouselSliderController();

  final _indexCarousel = 0.obs;
  final _indexTab = 0.obs;
  final notificationCount = 0.obs;

  final _listNewsNS = <BlogFeedPost>[].obs;
  final _listNewsMKT = <BlogFeedPost>[].obs;

  // Loading states
  final isLoadingNews = false.obs;
  final isLoadingLocations = false.obs;
  final hasLoadedInitialData = false.obs;

  // Error states
  final newsLoadError = Rxn<String>();
  final locationsLoadError = Rxn<String>();

  // ==================== GETTERS ====================
  int get indexCarousel => _indexCarousel.value;
  int get indexTab => _indexTab.value;
  List<BlogFeedPost> get listNewsNS => _listNewsNS;
  List<BlogFeedPost> get listNewsMKT => _listNewsMKT;

  // ==================== LIFECYCLE ====================
  @override
  void onInit() {
    super.onInit();
    // Load data ngầm, KHÔNG block UI
    _initializeHomeDataSilently();
  }

  // ==================== INITIALIZATION ====================
  /// Khởi tạo dữ liệu NGẦM (không show loading overlay)
  /// Vì MainPage đã show loading rồi
  Future<void> _initializeHomeDataSilently() async {
    if (hasLoadedInitialData.value) return;

    try {
      // Load tất cả dữ liệu song song NGẦM
      await Future.wait(
        [
          _loadNotificationCount(),
          _loadBanners(),
          _loadAttendanceLocations(),
        ],
        eagerError: false,
      );

      hasLoadedInitialData.value = true;
    } catch (e) {
      // Nếu có lỗi, set flag để có thể retry
      hasLoadedInitialData.value = true; // Vẫn set true để không block UI
    }
  }

  // ==================== CAROUSEL CONTROL ====================
  void setCarouselAt(int index) => _indexCarousel.value = index;

  // ==================== TAB CONTROL ====================
  void setTabAt(int index) {
    _indexTab.value = index;
  }

  // ==================== NOTIFICATIONS ====================
  Future<void> _loadNotificationCount() async {
    try {
      final noti = Get.isRegistered<NotificationController>()
          ? Get.find<NotificationController>()
          : Get.put(NotificationController(), permanent: true);

      await noti.getNotification(
        state: NotificationState.not_viewed,
        isRefresh: true,
      );

      // notificationCount.value = noti.notViewedNotifications.length;
      notificationCount.value = noti.totalRecord.value;

      debugPrint('UNREAD COUNT = ${notificationCount.value}');
    } catch (e) {
      notificationCount.value = 0;
      debugPrint('Load notification count error: $e');
    }
  }


  Future<void> refreshNotificationCount() async {
    await _loadNotificationCount();
  }

  // ==================== BANNERS ====================
  Future<void> _loadBanners() async {
    isLoadingNews.value = true;
    newsLoadError.value = null;

    try {
      // Load 2 loại banner song song
      await Future.wait([
        _fetchBannerNS(),
        _fetchBannerMKT(),
      ]);
    } catch (e) {
      newsLoadError.value = 'Không thể tải tin tức. Vui lòng thử lại.';
    } finally {
      isLoadingNews.value = false;
    }
  }

  Future<void> _fetchBannerNS() async {
    try {
      final result = await _blogRepository.getListBannerWp(
        categorySlug: "ban-tin-nhan-su",
        page: 1,
        perPage: 1000,
      );

      if (result.posts?.isNotEmpty ?? false) {
        _listNewsNS.assignAll(result.posts!);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _fetchBannerMKT() async {
    try {
      final result = await _blogRepository.getListBannerWp(
        categorySlug: "ban-tin-marketing",
        page: 1,
        perPage: 1000,
      );

      if (result.posts?.isNotEmpty ?? false) {
        _listNewsMKT.assignAll(result.posts!);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Refresh banners
  Future<void> refreshBanners() async {
    await _loadBanners();
  }

  // ==================== ATTENDANCE LOCATIONS ====================
  Future<void> _loadAttendanceLocations() async {
    isLoadingLocations.value = true;
    locationsLoadError.value = null;

    try {
      final locations = await _faceRepo.getAttendanceLocations();
      await _saveCompanyLocations(locations);
    } catch (e) {
      locationsLoadError.value = 'Không thể tải địa điểm chấm công.';
    } finally {
      isLoadingLocations.value = false;
    }
  }

  Future<void> _saveCompanyLocations(List<AttendanceLocation> list) async {
    try {
      final jsonString = jsonEncode(list.map((e) => e.toJson()).toList());
      await preferenceSource.putLocationCompany(jsonString);
    } catch (e) {
      throw Exception('Failed to save locations to storage');
    }
  }

  /// Refresh locations
  Future<void> refreshAttendanceLocations() async {
    await _loadAttendanceLocations();
  }

  // ==================== REFRESH ALL ====================
  /// Refresh tất cả dữ liệu của HomePage
  Future<void> refreshAllData() async {
    await Future.wait(
      [
        _loadNotificationCount(),
        _loadBanners(),
        _loadAttendanceLocations(),
      ],
      eagerError: false,
    );

    Get.showSnackbar(
      const GetSnackBar(
        message: 'Đã cập nhật dữ liệu',
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ==================== CLEANUP ====================
  @override
  void onClose() {
    // Cleanup carousel controller nếu cần
    super.onClose();
  }
}
