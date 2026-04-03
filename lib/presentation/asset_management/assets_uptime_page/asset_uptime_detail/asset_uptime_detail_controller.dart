import 'package:base_getx/core/models/list_asset_detail/asset_detail_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class AssetUptimeDetailController extends GetxController with GetSingleTickerProviderStateMixin {
  final Rxn<AssetDetails> assetDetail = Rxn<AssetDetails>();

  late final TextEditingController uptimeController;
  late final TextEditingController dateController;
  late final TextEditingController lastUptimeController;
  late final TabController tabController;

  final isTodayUpdated = false.obs;
  final isUpdateFormVisible = false.obs;
  final Rx<DateTime> selectedDateTime = DateTime.now().obs;
  final RxInt lastRecordedValue = 0.obs;

//   bool get isKmMode => assetDetail.value?.operatingIndex?.uomUnit?.toLowerCase() == 'km';

//   bool get isHourMode => assetDetail.value?.operatingIndex?.uomUnit?.toLowerCase() == 'giờ';

  AssetUptimeDetailController({required int initialAssetId});

  @override
  void onInit() {
    super.onInit();
    uptimeController = TextEditingController();
    dateController = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(DateTime.now()),
    );
    lastUptimeController = TextEditingController();
    tabController = TabController(length: 2, vsync: this);

    final int assetId = Get.arguments;
    fetchAssetDetail(assetId);
  }

  @override
  void onClose() {
    uptimeController.dispose();
    dateController.dispose();
    lastUptimeController.dispose();
    tabController.dispose();
    super.onClose();
  }

  DateTime? get lastOperatingUpdateDate {
    if (assetDetail.value?.operatingHistory != null && assetDetail.value!.operatingHistory!.isNotEmpty) {
      try {
        final sortedHistory = assetDetail.value!.operatingHistory!.where((h) => h.date != null).toList()
          ..sort(
            (a, b) => DateFormat('yyyy-MM-dd').parse(a.date!).compareTo(DateFormat('yyyy-MM-dd').parse(b.date!)),
          );

        final lastEntry = sortedHistory.lastOrNull;
        if (lastEntry != null && lastEntry.date != null) {
          return DateFormat('yyyy-MM-dd').parse(lastEntry.date!);
        }
      } catch (e) {
        print('Error parsing last operating update date: $e');
        return null;
      }
    }
    return null;
  }

  double get latestAccumulatedValue {
    if (assetDetail.value?.operatingHistory != null && assetDetail.value!.operatingHistory!.isNotEmpty) {
      return assetDetail.value!.operatingHistory!.fold<double>(
        0.0,
        (sum, history) => sum + (history.hours ?? 0.0),
      );
    }
    return 0.0;
  }

  List<Map<String, dynamic>> getFormattedUptimeHistory() {
    final history = assetDetail.value?.operatingHistory?.map((history) {
          return {
            'date': history.date ?? '',
            'uptime': '${history.hours ?? 0} ',
            'cumulative': '${history.value ?? 0} ',
            'head_value': '${history.headValue ?? 0}  ',
            // 'last_value': '${history.lastValue ?? 0}  ',
          };
        }).toList() ??
        [];
    return history;
  }

  List<FlSpot> getChartSpots(List<Map<String, dynamic>> uptimeHistory) {
    final spots = uptimeHistory.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;

      final uptime = int.tryParse(data['uptime'].trim()) ?? 0;
      return FlSpot(index.toDouble(), uptime.toDouble());
    }).toList();

    return spots;
  }

  Future<void> fetchAssetDetail(int assetId) async {
    try {
      final apiService = ApiService.call();
      final response = await apiService.getAssetDetailById(assetId);

      if (response is ListAssetDetail) {
        if (response.status == 'success' && response.data != null) {
          assetDetail.value = response.data!;
          _checkIfTodayIsUpdated();
        } else {
          CustomSnackbar.showCustomSnackBar(
            Get.context!,
            'Không tìm thấy chi tiết tài sản',
            SnackbarType.error,
          );
        }
      } else if (response is Map<String, dynamic>) {
        final ListAssetDetail parsedResponse = ListAssetDetail.fromJson(response);
        if (parsedResponse.status == 'success' && parsedResponse.data != null) {
          assetDetail.value = parsedResponse.data!;
          _checkIfTodayIsUpdated();
        } else {
          CustomSnackbar.showCustomSnackBar(
            Get.context!,
            'Phản hồi chi tiết tài sản không hợp lệ (lỗi parsing).',
            SnackbarType.error,
          );
        }
      } else {
        CustomSnackbar.showCustomSnackBar(
          Get.context!,
          'Phản hồi chi tiết tài sản không mong đợi.',
          SnackbarType.error,
        );
      }
    } catch (e) {
      CustomSnackbar.showCustomSnackBar(
        Get.context!,
        'Lỗi khi tải chi tiết tài sản: $e',
        SnackbarType.error,
      );
    }
  }

  Future<void> _fetchUpdatedAsset() async {
    try {
      final apiService = ApiService.call();
      final response = await apiService.getAssetDetailById(assetDetail.value!.id!);

      if (response is ListAssetDetail) {
        if (response.status == 'success' && response.data != null) {
          assetDetail.value = response.data!;
          _checkIfTodayIsUpdated();
        }
      }
    } catch (e) {
      print("Lỗi khi tải lại chi tiết tài sản: $e");
    }
  }

  Future<void> handleUpdate() async {
    if (assetDetail.value == null) {
      CustomSnackbar.showCustomSnackBar(
        Get.context!,
        'Dữ liệu tài sản chưa được tải.',
        SnackbarType.error,
      );
      return;
    }

    final newUptime = uptimeController.text;
    final lastUptime = lastUptimeController.text;
    if (newUptime.isNotEmpty || lastUptime.isNotEmpty) {
      final headValue = int.tryParse(newUptime) ?? 0;
      final lastValue = int.tryParse(lastUptime) ?? 0;
      final newDate = DateFormat('yyyy-MM-dd').format(selectedDateTime.value);

      if (lastUptime.isEmpty || lastValue == 0) {
        CustomSnackbar.showCustomSnackBar(
          Get.context!,
          'Số ghi cuối không hợp lệ',
          SnackbarType.error,
        );
        return;
      }
      final Map<String, dynamic> updateBody = {
        'operating_date': newDate,
        'operating_hours': lastValue,
      };
      try {
        final apiService = ApiService.call();
        final response = await apiService.updateAssetTime(
          assetDetail.value!.id!,
          updateBody,
        );
        if (response is Map<String, dynamic> && response['result']?['status'] == 'error') {
          EasyLoading.showError(response['result']['message']);
        } else {
          CustomSnackbar.showCustomSnackBar(
            Get.context!,
            'Cập nhật thành công',
            SnackbarType.success,
          );
          await _fetchUpdatedAsset();
        }
      } catch (e) {
        CustomSnackbar.showCustomSnackBar(
          Get.context!,
          'Cập nhật thất bại',
          SnackbarType.error,
        );
      }
      uptimeController.clear();
      lastUptimeController.clear();
      dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
      isUpdateFormVisible.value = false;
    }
  }

  void toggleUpdateForm() {
    if (assetDetail.value == null) return;
    isUpdateFormVisible.value = !isUpdateFormVisible.value;
    if (isUpdateFormVisible.value) {
      final lastHistoryEntry = assetDetail.value?.operatingHistory?.lastOrNull;
      final headValue = lastHistoryEntry?.headValue ?? 0.0;
      uptimeController.text = headValue.toInt().toString();
      lastRecordedValue.value = headValue.toInt();
    } else {
      uptimeController.clear();
      lastUptimeController.clear();
      dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
      lastRecordedValue.value = 0;
    }
  }

  void _checkIfTodayIsUpdated() {
    if (assetDetail.value?.operatingHistory == null || assetDetail.value!.operatingHistory!.isEmpty) {
      isTodayUpdated.value = false;
      return;
    }
    final todayString = DateFormat('yyyy-MM-dd').format(DateTime.now());
    isTodayUpdated.value = assetDetail.value!.operatingHistory!.any((history) => history.date == todayString);
  }

  void updateSelectedDateWithCurrentTime(DateTime pickedDate) {
    final now = DateTime.now();
    selectedDateTime.value = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      now.hour,
      now.minute,
      now.second,
    );
    dateController.text = DateFormat('dd/MM/yyyy').format(selectedDateTime.value);
  }
}
