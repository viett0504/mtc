import 'dart:core';

import 'package:base_getx/core/repository/attendance_history_repo.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:base_getx/core/models/attendance_history/attendance_history_model.dart';

class AttendanceHistoryController extends GetxController {
  final RefreshController refreshController = RefreshController(initialRefresh: false);
  final RxList<Result> records = <Result>[].obs;
  final RxBool isFetching = true.obs;
  int currentPage = 1;
  bool hasMore = true;
  bool isLoading = false;
  final int employeeId = 62837;

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    isFetching.value = true;

    currentPage = 1;
    final data = await AttendanceHistoryRepo.call.attendanceHistory(
      page: currentPage,
      employeeId: employeeId,
    );
    final result = data?.result ?? [];

    records.assignAll(result);
    hasMore = result.length >= 20;
    isFetching.value = false;
  }

  Future<void> onRefresh() async {
    await fetchInitialData();
    refreshController.refreshCompleted();
  }

  Future<void> onLoadMore() async {
    if (!hasMore || isLoading) {
      refreshController.loadNoData();
      return;
    }

    isLoading = true;
    currentPage++;

    final data = await AttendanceHistoryRepo.call.attendanceHistory(
      page: currentPage,
      employeeId: employeeId,
    );
    final newData = data?.result ?? [];

    records.addAll(newData);
    hasMore = newData.length >= 20;
    isLoading = false;

    if (newData.isEmpty) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
  }
  Map<String,List<Result>> groupbyDate(List<Result> records){
    final Map<String,List<Result>> grouped={};
    for (final record in records){
      final key=DateFormat('dd/MM/yyyy').format(record.timestamp??DateTime.now());
      if(!grouped.containsKey(key)){
        grouped[key]=[];
      }
      grouped[key]!.add(record);
  }
    return grouped;
  }



  @override
  void onClose() {
    refreshController.dispose();
    super.onClose();
  }
}
