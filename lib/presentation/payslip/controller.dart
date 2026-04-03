import 'package:base_getx/common/widget/snackbar_utils.dart';
import 'package:base_getx/core/models/payslip/payslip.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'dart:convert';
// import 'package:flutter_easyloading/flutter_easyloading.dart'; // Giả định import EasyLoading

class PayslipController extends GetxController {
  static PayslipController get call => Get.find<PayslipController>();
  final _payslipRepository = PayslipRepository.call;
  final _preferenceSource = PreferenceSource.call;
  final listController = RefreshController();

  final _startDate = Rx<DateTime>(
    DateTime.now().subtract(const Duration(days: 1)).copyWith(hour: 0, minute: 0, second: 0),
  );

  DateTime get startDate => _startDate.value;

  void setStartDate(DateTime date) => _startDate.value = date.copyWith(hour: 0, minute: 0, second: 0);

  final _endDate = Rx<DateTime>(DateTime.now().copyWith(hour: 23, minute: 59, second: 59));

  DateTime get endDate => _endDate.value;

  void setEndDate(DateTime date) => _endDate.value = date.copyWith(hour: 23, minute: 59, second: 59);

  final _currentWage = Rx(const DailyWage());
  // Biến _isLoading không cần thiết nếu dùng EasyLoading cho refresh thủ công
  // final _isLoading = false.obs;
  final _lastFetchTime = Rx<DateTime?>(null);
  bool _isFetching = false;

  DailyWage get currentWage => _currentWage.value;
  // Biến này được giữ lại cho loading ban đầu
  final _isInitialLoading = false.obs;
  bool get isInitialLoading => _isInitialLoading.value;

  static const _cacheDuration = Duration(hours: 8);

  @override
  void onInit() {
    super.onInit();
    _loadCachedData();
  }

  /// Tải dữ liệu đệm từ PreferenceSource (sử dụng _isInitialLoading)
  Future<void> _loadCachedData() async {
    _isInitialLoading.value = true;
    try {
      final cachedData = _preferenceSource.dailyWageCache;
      final cachedTimeStr = _preferenceSource.dailyWageCacheTime;

      if (cachedData.isNotEmpty && cachedTimeStr.isNotEmpty) {
        final cachedTime = DateTime.parse(cachedTimeStr);
        _lastFetchTime.value = cachedTime;

        final json = jsonDecode(cachedData);
        _currentWage.value = DailyWage.fromJson(json);

        if (_isCacheValid(cachedTime)) {
          return;
        } else {
          // Chỉ gọi hàm làm mới mà không hiển thị EasyLoading nếu đang load từ cache
          await getCurrentWage(forceRefresh: true, showEasyLoading: false);
        }
      } else {
        await getCurrentWage(forceRefresh: true, showEasyLoading: false);
      }
    } catch (e) {
      await getCurrentWage(forceRefresh: true, showEasyLoading: false);
    } finally {
      _isInitialLoading.value = false;
    }
  }

  // Các hàm _saveCachedData, _isCacheValid, _shouldRefresh không đổi
  Future<void> _saveCachedData(DailyWage wage) async {
    try {
      final jsonData = jsonEncode(wage.toJson());
      final now = DateTime.now().toIso8601String();

      await _preferenceSource.putDailyWageCache(jsonData);
      await _preferenceSource.putDailyWageCacheTime(now);
    } catch (e) {}
  }

  bool _isCacheValid(DateTime cachedTime) {
    final now = DateTime.now();
    final difference = now.difference(cachedTime);
    return difference < _cacheDuration;
  }

  bool get _shouldRefresh {
    if (_lastFetchTime.value == null) return true;
    return !_isCacheValid(_lastFetchTime.value!);
  }

  /// Get current wage with caching (Sử dụng EasyLoading)
  Future<void> getCurrentWage({bool forceRefresh = false, int retryCount = 0, bool showEasyLoading = true}) async {
    _showLoading();
    if (_isFetching) {
      return;
    }

    if (!forceRefresh && !_shouldRefresh) {
      return;
    }

    try {
      _isFetching = true;

      // [THAY ĐỔI] Hiển thị EasyLoading nếu không phải là load ngầm
      if (showEasyLoading) {
        _showLoading(status: 'Đang cập nhật...');
        // Thay thế bằng logic giả định nếu chưa có EasyLoading
        print('SHOWING EasyLoading...');
      }

      if (retryCount > 0) {
        await Future.delayed(Duration(milliseconds: 500 * retryCount));
      }

      final wage = await _payslipRepository.getPayslipToday();
      _currentWage.value = wage;
      _lastFetchTime.value = DateTime.now();

      // Thông báo cập nhật thành công (Chỉ khi refresh thủ công)
      if (forceRefresh && showEasyLoading) {
        _showSuccess('Cập nhật thành công!');
      }

      await _saveCachedData(wage);
    } catch (e) {
      if (showEasyLoading) {
        await Future.delayed(const Duration(milliseconds: 500));
        _dismissLoading();
      }

      if (e.toString().contains('concurrent update') && retryCount < 2) {
        _isFetching = false;
        return getCurrentWage(forceRefresh: forceRefresh, retryCount: retryCount + 1, showEasyLoading: showEasyLoading);
      }

      //   if (_currentWage.value.dateFrom.isEmpty) {
      //     // Get.snackbar(
      //     //   'Lỗi',
      //     //   'Không thể tải dữ liệu. Vui lòng thử lại sau.',
      //     //   snackPosition: SnackPosition.BOTTOM,
      //     // );
      //     SnackbarUtils.showError('Không thể tải dữ liệu. Vui lòng thử lại sau.');
      //   }
    } finally {
      _isFetching = false;
      // [THAY ĐỔI] Tắt EasyLoading
      if (showEasyLoading) {
        _dismissLoading();
      }
    }
  }

  /// Làm mới thủ công (kéo xuống để refresh)
  Future<void> refreshWage() async {
    // Gọi hàm với forceRefresh = true và showEasyLoading = true (mặc định)
    await getCurrentWage(forceRefresh: true);
  }

  // Các hàm clearCache và getCacheInfo không đổi
  Future<void> clearCache() async {
    try {
      await _preferenceSource.removeDailyWageCache();
      await _preferenceSource.removeDailyWageCacheTime();
      _currentWage.value = const DailyWage();
      _lastFetchTime.value = null;
    } catch (e) {}
  }

  String getCacheInfo() {
    if (_lastFetchTime.value == null) return 'Chưa có dữ liệu';

    final now = DateTime.now();
    final diff = now.difference(_lastFetchTime.value!);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;

    if (hours == 0) {
      return 'Cập nhật ${minutes}p trước';
    }
    return 'Cập nhật ${hours}h ${minutes}p trước';
  }

  void _showLoading({String? status}) {
    if (!Get.testMode) {
      EasyLoading.show(status: status);
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }

  void _showSuccess(String msg) {
    if (!Get.testMode) EasyLoading.showSuccess(msg);
  }

  void _showError(String msg) {
    if (!Get.testMode) EasyLoading.showError(msg);
  }
}
