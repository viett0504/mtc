import 'dart:async';

import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/models/overtime/overtime.dart';
import 'package:base_getx/core/models/post_data/post_data.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping_v2/attendance_response.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';

class TimeKeepingRepo {
  TimeKeepingRepo();

  static TimeKeepingRepo get call => Injection.locator<TimeKeepingRepo>();

  Future<ResponseData<dynamic>> createOT(
    DateTime otDate,
    double startTime,
    double endTime,
    String reason,
    String title,
    User userLevelOne,
    User userLevelTwo,
    String typeOT,
  ) async {
    final List<List<dynamic>> approverLines = [
      [
        0,
        0,
        {"user_id": userLevelOne.userId, "required": true},
      ],
    ];

    if (userLevelTwo.userId != userLevelOne.userId) {
      approverLines.add([
        0,
        0,
        {"user_id": userLevelTwo.userId, "required": true},
      ]);
    }

    final userId = UserRepository.call.userId;
    final otDateStr = otDate.toUtc().dayMonthYearPost();
    final otCreate = OTCreate(
      deadline: DateTime.now().add(const Duration(days: 2)).fullDateTimeQuery(),
      title: title,
      description: reason,
      employeeId: userId,
      currencyId: 24,
      overtimePlanIds: [
        [
          0,
          0,
          {
            "employee_id": userId,
            "reason_id": 1,
            "date": otDateStr,
            "time_start": startTime,
            "time_end": endTime,
            "overtime_type_id": int.parse(typeOT),
          }
        ]
      ],
      requestApprovalUserLineIds: approverLines,
    );
    final postBody = PostData<OTCreate>(data: otCreate);
    return ApiService.call().postOTCreate(postBody.toJson(otCreate.toJson()));
  }

  Future<List<TimeKeeping>> getTimeKeeping(DateTime from, DateTime to) async {
    final fromStr = from.dayMonthYearPost();
    final toStr = to.dayMonthYearPost();
    final postData = PostData();
    final result = await ApiService.call().getTimeKeeping(
      postData.toJson({'date_from': fromStr, 'date_to': toStr}),
    );
    return result.result;
  }

  Future<ListData<OverTime>> getOverTime(
    DateTime? dateFrom,
    DateTime? dateTo,
    OTStatus status, {
    int page = 1,
    int size = 20,
  }) async {
    final statusFilter = status == OTStatus.all ? '["state","!=","draft"]' : '["state","=","${status.key}"]';
    final dateFilters = [
      if (dateFrom != null) '["date",">=","${dateFrom.dayMonthYearPost()}"]',
      if (dateTo != null) '["date","<=","${dateTo.dayMonthYearPost()}"]',
    ];

    final filters = [
      statusFilter,
      if (dateFilters.isNotEmpty) ...dateFilters,
    ];

    final filter = filters.isNotEmpty ? '$filters' : null;
    return ApiService.call().getOverTime(filter, page, size);
  }

  Future<ListData<OverTime>> getManagerApproveOT(
    DateTime? dateFrom,
    DateTime? dateTo,
    OTManagerStatus status, {
    int page = 1,
    int size = 20,
  }) async {
    final statusFilter = status == OTManagerStatus.all ? '["state","!=","draft"]' : '["my_state","=","${status.key}"]';
    final dateFilters = [
      if (dateFrom != null) '["date",">=","${dateFrom.dayMonthYearPost()}"]',
      if (dateTo != null) '["date","<=","${dateTo.dayMonthYearPost()}"]',
    ];

    final filters = [
      statusFilter,
      if (dateFilters.isNotEmpty) ...dateFilters,
    ];

    final filter = filters.isNotEmpty ? '$filters' : null;
    return ApiService.call().getManagerApproveOT(filter, page, size);
  }

  Future<ListData<OverTime>> getManagerHistoryApprovedOT(
    DateTime? dateFrom,
    DateTime? dateTo,
    OTManagerStatus status, {
    int page = 1,
    int size = 20,
  }) async {
    final statusFilter = status == OTManagerStatus.all ? '["pending", "approved", "refused"]' : '["${status.key}"]';
    final dateFromFilter = dateFrom != null ? '["date",">=","${dateFrom.dayMonthYearPost()}"]' : null;

    final dateToFilter = dateTo != null ? '["date","<=","${dateTo.dayMonthYearPost()}"]' : null;
    final filter = dateFromFilter != null && dateToFilter != null
        ? '[$dateFromFilter,$dateToFilter]'
        : dateFromFilter != null
            ? '[$dateFromFilter]'
            : dateToFilter != null
                ? '[$dateToFilter]'
                : null;
    return ApiService.call().getManagerHistoryApprovedOT(statusFilter, filter, page, size);
  }

  Future<ApprovalRequest> getOvertimeDetail(id) {
    return ApiService.call().getOvertimeDetail(id);
  }

  Future<TimeKeepingDetail> getTimeKeepingDetail(DateTime dateTime) async {
    final dateStr = dateTime.dayMonthYearPost();
    final postData = PostData();
    final result = await ApiService.call().getTimeKeepingDetail(
      postData.toJson({"date": dateStr}),
    );

    return result.result;
  }

  Future<AttendanceResponse> getTimeWork(
    String startDate,
    String endDate,
  ) async {
    // UserLogin userLogin =
    //     UserLogin.userLoginFromJson(UserRepository.call.userLogin);
    // DateTime now = DateTime.now();
    // DateTime startOfMonth = DateTime(now.year, now.month, 1);
    // DateTime endOfMonth = DateTime(now.year, now.month + 1, 0); // ngày 0 của tháng sau chính là ngày cuối tháng hiện tại
    //
    // String startDate = startOfMonth.toIso8601String().split('T').first; // yyyy-MM-dd
    // String endDate = endOfMonth.toIso8601String().split('T').first;
    var userId = UserRepository.call.userId;
    // var userId = 62837;
    var data = {
      "params": {
        "args": [userId, startDate, endDate],
        "kwargs": {},
      },
    };
    final result = await ApiService.call().getTimeWork(data);
    return result;
  }

  Future<List<TimeKeepingDetail>> getListTimeKeepingDetail(
    DateTime from,
    DateTime to,
  ) async {
    final fromStr = from.dayMonthYearPost();
    final toStr = to.dayMonthYearPost();
    final postData = PostData();
    final result = await ApiService.call().getListTimeKeepingDetail(
      postData.toJson({'date_from': fromStr, 'date_to': toStr}),
    );
    return result.result;
  }

  Future<ResponseData<dynamic>> approveOT(int id) {
    const body = {
      "params": {
        "data ": {},
      },
    };
    return ApiService.call().approveRequest(id, body);
  }

  Future<ResponseData<dynamic>> refuseOT(int id, String reason) {
    final body = {
      "params": {
        "args": [reason],
        "kwargs": {},
      },
    };
    return ApiService.call().refuseRequest(id, body);
  }

  Future<ResponseData<dynamic>> cancelOT(int id, String reason) {
    final body = {
      "params": {
        "args": [reason],
        "kwargs": {},
      },
    };
    return ApiService.call().cancelRequest(id, body);
  }

  Future<List<LeaveTypeModel>> fetchLeaveTypes() async {
    try {
      final result = await ApiService.call().getLeaveTypes({
        "params": {"args": [], "kwargs": {}},
      });
      final list = result['result'];
      if (list is List) {
        return list.map((item) => LeaveTypeModel.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }
}
