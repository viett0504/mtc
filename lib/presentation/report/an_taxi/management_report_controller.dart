import 'package:base_getx/common/utils/formatter.dart';
import 'package:base_getx/core/models/report/management_report_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

enum TypeReport { day, month }

extension TypeReportExtension on TypeReport {
  String getName() {
    switch (this) {
      case TypeReport.day:
        return "Realtime";
      case TypeReport.month:
        return "Theo tháng";
    }
  }

  String getValue() {
    switch (this) {
      case TypeReport.day:
        return "day";
      case TypeReport.month:
        return "month";
    }
  }
}

class ManagementReportController extends GetxController {
  Rx<List<Detail>?> reportData = Rx<List<Detail>?>(null);
  RxBool isLoading = false.obs;
  RxBool isShowTip = false.obs;
  RxBool isInitStart = true.obs;
  RxnString error = RxnString(null);
  Rx<TypeReport> typeReport = TypeReport.day.obs;
  Rx<DateTime?> monthSelected = (null as DateTime?).obs;

  Rx<DateTime?> startDate = (null as DateTime?).obs;
  Rx<DateTime?> endDate = (null as DateTime?).obs;

  @override
  void onInit() {
    super.onInit();
    ever(typeReport, (value) {
      if (typeReport.value == TypeReport.day) {
        startDate.value = null;
        endDate.value = null;
      } else if (typeReport.value == TypeReport.month) {
        monthSelected.value = null;
      }
      isInitStart.value = true;
    });
  }

  Future<void> fetchReportData() async {
    isLoading.value = true;
    error.value = null;
    reportData.value = null;
    Future.delayed(const Duration(seconds: 15), () {
      if (isLoading.value) {
        isShowTip.value = true;
      }
    });

    try {
      final ApiService apiService = ApiService.call();

      String? fromDate;
      String? toDate;

      if (typeReport.value == TypeReport.day) {
        fromDate = startDate.value?.toIso8601String().split('T')[0];
        toDate = endDate.value?.toIso8601String().split('T')[0];
      } else if (typeReport.value == TypeReport.month) {
        // mode theo tháng: dùng monthSelected -> tính ngày đầu & cuối tháng
        final DateTime? month = monthSelected.value;
        if (month != null) {
          final DateTime firstDayOfMonth = DateTime(month.year, month.month, 1);
          final DateTime lastDayOfMonth = DateTime(month.year, month.month + 1, 0); // ngày cuối tháng

          fromDate = firstDayOfMonth.toIso8601String().split('T')[0];
          toDate = lastDayOfMonth.toIso8601String().split('T')[0];
        } else {
          // chưa chọn tháng thì thôi, không call API
          isLoading.value = false;
          isShowTip.value = false;
          return;
        }
      }

      final List<dynamic> rawData = await apiService.getAntaxiMobileReport(
        fromDate,
        toDate,
        typeReport.value.getValue(), // vẫn gửi 'day' / 'month' nếu API còn dùng
      );

      final List<Detail> data =
      rawData.map((item) => Detail.fromJson(item as Map<String, dynamic>)).toList();
      reportData.value = data;
    } catch (e) {
      error.value = 'Không thể tải dữ liệu báo cáo';
    } finally {
      isLoading.value = false;
      isShowTip.value = false;
    }
  }


  void updateDateRange(DateTime start, DateTime end) {
    startDate.value = start;
    endDate.value = end;
    fetchReportData();
  }

  void updateStartDate(DateTime start) {
    startDate.value = start;
    endDate.value = null;
    isInitStart.value = true;
  }

  void updateEndDate(DateTime end) {
    endDate.value = end;
    if (startDate.value == null) return;
    endDate.value = end;
    isInitStart.value = false;
    fetchReportData();
  }

  void changeMontDate({required DateTime selectedMonth}) {
    isInitStart.value = false;
    monthSelected.value = selectedMonth;
    isInitStart.value = false;
    fetchReportData();
  }

  Detail? findDetailById(List<Detail>? details, int id) {
    if (details == null || details.isEmpty) {
      return null;
    }
    try {
      return details.firstWhere((d) => d.id == id);
    } catch (e) {
      return null;
    }
  }

  String get totalProfitBeforeTax {
    final detail = findDetailById(reportData.value, 305);
    return formatCurrency(detail?.nowValue);
  }

  String get totalExpenses {
    final detail = findDetailById(reportData.value, 304);
    return formatCurrency(detail?.nowValue);
  }

  String get totalRevenue {
    final detail = findDetailById(reportData.value, 303);
    return formatCurrency(detail?.nowValue);
  }

  List<Detail> get detailItems {
    const summaryIds = {303, 304, 305};
    return reportData.value?.where((item) => !summaryIds.contains(item.id)).toList() ?? [];
  }
}
