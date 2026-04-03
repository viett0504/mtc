import 'package:base_getx/core/models/time_keeping/time_keeping.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping_v2/attendance_response.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class TimeKeepingController extends GetxController {
  // Getter tĩnh (static) của GetX để dễ dàng truy cập controller ở bất cứ đâu.
  static TimeKeepingController get call => Get.find();

  // Getter truy cập instance của Repository.
  TimeKeepingRepo get _timeKeepingRepo => TimeKeepingRepo.call;

  // Trạng thái chỉ mục (index) của tab đang được chọn.
  final _tabIndex = 0.obs;
  int get tabIndex => _tabIndex.value;

  // Dữ liệu thống kê tổng hợp của tháng.
  final _totalCalendar = {
    'workingDays': 20,
    'totalWorkingDays': 24,
    'workingHours': 160,
    'totalWorkingHours': 192,
    'leaveDays': 20,
    'totalLeaveDays': 24,
    'leaveHours': 160,
    'totalLeaveHours': 192,
    'lateComingDays': 5,
    'earlyLeavingDays': 2,
    'businessDays': 2,
    'totalBusinessDays': 4,
    'otDays': 3,
    'otHours': 12,
  }.obs;

  dynamic get totalCalendar => _totalCalendar;

  // Cập nhật chỉ mục tab đang được chọn.
  void setTabIndex(index) {
    _tabIndex.value = index;
  }

  // Danh sách chi tiết chấm công theo phiên bản cũ.
  final _listTimeKeeping = RxList<TimeKeeping>();
  List<TimeKeeping> get listTimeKeeping => _listTimeKeeping;

  // Ngày/tháng hiện tại đang được tập trung hiển thị trên lịch.
  DateTime focusDate = DateTime.now();
  // Dữ liệu phản hồi chấm công chi tiết theo phiên bản V2.
  final Rxn<AttendanceResponse> attendanceResponse = Rxn<AttendanceResponse>();

  // Cache (bộ nhớ đệm) lưu trữ dữ liệu chấm công V2 theo tháng.
  final Map<String, AttendanceResponse> _attendanceCache = {};

  // Cờ (flag) hiển thị trạng thái đang tải dữ liệu.
  final RxBool isLoading = true.obs;

  // Lưu trữ thời điểm cache được tạo/cập nhật cho mỗi tháng.
  final Map<String, DateTime> _cacheTimestamps = {};
  // Thời gian hết hạn của cache (30 phút).
  final Duration _cacheExpiry = const Duration(minutes: 30);

  // Tạo key cho cache dựa trên năm và tháng (format: YYYY-MM).
  String _getCacheKey(DateTime month) {
    return '${month.year}-${month.month.toString().padLeft(2, '0')}';
  }

  // Kiểm tra xem dữ liệu trong cache có tồn tại và còn hiệu lực hay không.
  bool _isCacheValid(String cacheKey) {
    if (!_attendanceCache.containsKey(cacheKey)) return false;

    if (_cacheTimestamps.containsKey(cacheKey)) {
      final cacheTime = _cacheTimestamps[cacheKey]!;
      // Nếu thời gian hiện tại - thời gian cache > thời gian hết hạn => Cache hết hạn
      if (DateTime.now().difference(cacheTime) > _cacheExpiry) {
        _attendanceCache.remove(cacheKey);
        _cacheTimestamps.remove(cacheKey);
        return false;
      }
    }

    return true;
  }

  // Lấy dữ liệu chấm công theo tháng cho phiên bản cũ (getTimeKeeping).
  Future<void> getTimeKeeping() async {
    final fromDate = focusDate.copyWith(day: 1);
    final toDate = focusDate.copyWith(month: fromDate.month + 1, day: 0);
    _listTimeKeeping.value = await _timeKeepingRepo.getTimeKeeping(fromDate, toDate);
  }

  // Lấy dữ liệu chấm công V2 theo tháng (getTimeV2).
  // forceRefresh: Bỏ qua cache và gọi API.
  Future<void> getTimeV2(DateTime month, {bool forceRefresh = false}) async {
    final cacheKey = _getCacheKey(month);

    //  Nếu có cache và không force refresh, dùng cache
    if (!forceRefresh && _isCacheValid(cacheKey)) {
      attendanceResponse.value = _attendanceCache[cacheKey];
      return;
    }

    try {
      showLoading();

      //   isLoading.value = true; // Bật cờ loading

      final startDate = DateTime(month.year, month.month, 1);
      final endDate = DateTime(month.year, month.month + 1, 0);

      // Gọi API lấy dữ liệu
      var data = await _timeKeepingRepo.getTimeWork(_formatDate(startDate), _formatDate(endDate));

      // Lưu kết quả vào cache và cập nhật timestamp
      _attendanceCache[cacheKey] = data;
      _cacheTimestamps[cacheKey] = DateTime.now();
      attendanceResponse.value = data; // Cập nhật trạng thái hiển thị
    } catch (e) {
      // Nếu lỗi và có cache cũ, hiển thị cache cũ (fallback)
      if (_attendanceCache.containsKey(cacheKey)) {
        attendanceResponse.value = _attendanceCache[cacheKey];
      }
    } finally {
      isLoading.value = false; // Tắt cờ loading
      dismissLoading();
    }
  }

  // Tách biệt logic UI để dễ dàng mock trong Unit Test
  void showLoading() => EasyLoading.show();
  void dismissLoading() => EasyLoading.dismiss();

  // Prefetch data cho tháng trước/sau để tối ưu UX.
  void prefetchAdjacentMonths(DateTime currentMonth) {
    final prevMonth = DateTime(currentMonth.year, currentMonth.month - 1);
    final nextMonth = DateTime(currentMonth.year, currentMonth.month + 1);

    // Chỉ prefetch nếu chưa có cache
    if (!_isCacheValid(_getCacheKey(prevMonth))) {
      getTimeV2(prevMonth);
    }
    if (!_isCacheValid(_getCacheKey(nextMonth))) {
      getTimeV2(nextMonth);
    }
  }

  //  Xóa toàn bộ cache.
  void clearCache() {
    _attendanceCache.clear();
    _cacheTimestamps.clear();
  }

  // Clear cache của tháng cụ thể.
  void clearCacheForMonth(DateTime month) {
    final cacheKey = _getCacheKey(month);
    _attendanceCache.remove(cacheKey);
    _cacheTimestamps.remove(cacheKey);
  }

  // Refresh data cho tháng hiện tại (dùng cho Pull to Refresh).
  Future<void> refreshCurrentMonth() async {
    clearCacheForMonth(focusDate); // Xóa cache tháng hiện tại
    await getTimeV2(focusDate, forceRefresh: true); // Force refresh
  }

  // Lấy chi tiết chấm công của một ngày cụ thể (hiển thị loading trước và dismiss sau).
  Future<TimeKeepingDetail> getTimeKeepingDetail(DateTime dateTime) async {
    showLoading();
    final result = await _timeKeepingRepo.getTimeKeepingDetail(dateTime);
    dismissLoading();
    return result;
  }

  // Định dạng DateTime thành chuỗi 'YYYY-MM-DD' cho API.
  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  // Danh sách chi tiết chấm công theo ngày (sau khi lấy và sắp xếp).
  final _listDetail = RxList<TimeKeepingDetail>();
  List<TimeKeepingDetail> get listDetail => _listDetail;

  // Lấy danh sách chi tiết chấm công trong tháng hiện tại.
  void getListTimeKeepingDetail() async {
    showLoading();
    final fromDate = focusDate.copyWith(day: 1);
    final toDate = focusDate.copyWith(month: fromDate.month + 1, day: 0);
    _listDetail.value = await _timeKeepingRepo.getListTimeKeepingDetail(fromDate, toDate);
    // Sắp xếp theo ngày giảm dần
    _listDetail.value.sort((a, b) => DateTime.parse(b.date).compareTo(DateTime.parse(a.date)));
    update();
    dismissLoading();
  }

  @override
  void onClose() {
    // Dọn dẹp cache khi controller bị dispose để tránh rò rỉ bộ nhớ.
    _attendanceCache.clear();
    _cacheTimestamps.clear();
    super.onClose();
  }
}
