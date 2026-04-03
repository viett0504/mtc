import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/core/models/leave_balance/leave_balance_model.dart';
import 'package:base_getx/core/models/leave_type/leave_type.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/post_data/post_data.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';

class LeaveRequestRepo {
  LeaveRequestRepo();

  static LeaveRequestRepo get call => Injection.locator<LeaveRequestRepo>();

  Future<LeaveBalanceModel> getLeaveBalance() async {
    final userId = UserRepository.call.userId;
    final body = {
      "employee_id": userId,
    };
    return ApiService.call().leaveBalance(body);
  }

  Future<ListData<LeaveType>> getLeaveType(String dateTime) {
    final body = {
      "params": {
        "args": const [],
        "kwargs": {
          "date": dateTime,
        },
      },
    };
    return ApiService.call().getLeaveType(body);
  }

  Future<LeaveDetail> getLeaveDetail(id) {
    return ApiService.call().getLeaveDetail(id);
  }

  Future<ResponseData<dynamic>> createLeaveRequest(
    int typeID,
    DateTime dateFrom,
    DateTime dateTo,
    String reason,
    List<List<dynamic>> listApproverIds,
  ) async {
    final userId = UserRepository.call.userId;
    final requestDateFromStr = dateFrom.toUtc().dayMonthYearPost();
    final requestDateToStr = dateTo.toUtc().dayMonthYearPost();
    final dateFromStr = dateFrom.toUtc().fullDateTimeQuery();
    final dateToStr = dateTo.toUtc().fullDateTimeQuery();
    final leaveRequest = LeaveRequestCreate(
      holidayStatusId: typeID,
      holidayType: 'employee',
      requestDateFrom: requestDateFromStr,
      requestDateTo: requestDateToStr,
      dateFrom: dateFromStr,
      dateTo: dateToStr,
      name: reason,
      employeeId: userId,
      approverIds: listApproverIds,
    );
    final postBody = PostData<LeaveRequestCreate>(data: leaveRequest);
    return ApiService.call().createLeaveRequest(postBody.toJson(leaveRequest.toJson()));
  }

  Future<ResponseData<dynamic>> getApprover(
    int typeID,
    DateTime dateFrom,
    DateTime dateTo,
  ) async {
    final userId = UserRepository.call.userId;
    final requestDateFromStr = dateFrom.toUtc().dayMonthYearPost();
    final requestDateToStr = dateTo.toUtc().dayMonthYearPost();
    final dateFromStr = dateFrom.toUtc().fullDateTimeQuery();
    final dateToStr = dateTo.toUtc().fullDateTimeQuery();
    final leaveRequest = LeaveRequestCreate(
      holidayStatusId: typeID,
      holidayType: 'employee',
      requestDateFrom: requestDateFromStr,
      requestDateTo: requestDateToStr,
      dateFrom: dateFromStr,
      dateTo: dateToStr,
      employeeId: userId,
    );
    final postBody = PostData<LeaveRequestCreate>(data: leaveRequest);
    return ApiService.call().getApprover(postBody.toJson(leaveRequest.toJson()));
  }

  Future<ResponseData<dynamic>> createLeaveSpecify(
    DateTime dateFrom,
    DateTime dateTo,
    String reason,
  ) async {
    final userId = UserRepository.call.userId;
    final dateFromStr = dateFrom.toUtc().fullDateTimeQuery();
    final dateToStr = dateTo.toUtc().fullDateTimeQuery();
    final leaveRequest = LeaveRequestCreate(
      holidayStatusId: 4,
      requestUnitHours: true,
      holidayType: 'employee',
      dateFrom: dateFromStr,
      dateTo: dateToStr,
      name: reason,
      employeeId: userId,
    );
    final postBody = PostData<LeaveRequestCreate>(data: leaveRequest);
    return ApiService.call().createLeaveSpecify(postBody.toJson(leaveRequest.toJson()));
  }

  Future<ListData<Leave>> getLeaveList(
    DateTime? startDate,
    DateTime? endDate,
    LeaveState status, {
    int page = 1,
    int size = 20,
  }) {
    final userId = UserRepository.call.userId;
    const query = "{id, holiday_status_id{id, name}, name, date_from, date_to, state, number_of_days}";
    final statusFilter = status == LeaveState.total ? '' : ',["state","=","${status.state}"]';
    String result = '';
    if (startDate != null) {
      result += ',["request_date_from",">=","${startDate.dayMonthYearPost()}"]';
    }

    if (endDate != null) {
      result += ',["request_date_from","<=","${endDate.dayMonthYearPost()}"]';
    }
    result +=
        ',["holiday_status_id.is_training", "=", ${false}],["holiday_status_id.is_wfh", "=",${false}], ["holiday_status_id.is_business_trip", "=", ${false}]';
    var listUserId = [];
    listUserId.add(userId);
    final filter = '[["employee_ids","in",$listUserId]$statusFilter$result]';
    return ApiService.call().getLeaveList(query, filter, page, size);
  }

  Future<ListData<Leave>> getNeedApprovedLeave(
    DateTime? startDate,
    DateTime? endDate,
    bool? isMyLeave,
    ManagerLeaveState statusManager, {
    int page = 1,
    int size = 20,
  }) {
    const query =
        "{id, holiday_status_id{id, name}, name, employee_id{id,name},request_date_from, request_date_to, date_from, date_to, state, approver_ids{user_id{id,name}, state}}";

    String? myState = statusManager == ManagerLeaveState.total ? null : '"${statusManager.state}"';

    String result = '';
    if (startDate != null) {
      result += '["request_date_from",">=","${startDate.dayMonthYearPost()}"]';
    }
    if (endDate != null) {
      result += ',["request_date_from","<=","${endDate.dayMonthYearPost()}"]';
    }
    final filter = '[$result]';
    if (statusManager == ManagerLeaveState.draft) {
      return ApiService.call().getNeedApprovedLeave(query, filter, page, size);
    } else {
      return ApiService.call().getHistoryApproved(myState, query, filter, page, size);
    }
  }

  Future<ResponseData<dynamic>> approveLeave(int id) {
    const body = {
      "params": {
        "args": [],
        "kwargs": {},
      },
    };
    return ApiService.call().approveLeave(id, body);
  }

  Future<ResponseData<dynamic>> refuseLeave(int id, String reason) {
    final body = {
      "params": {
        "args": [reason],
        "kwargs": {},
      },
    };
    return ApiService.call().refuseLeave(id, body);
  }

  Future<ResponseData<dynamic>> cancelLeave(int id, String reason) {
    final body = {
      "params": {
        "args": [reason],
        "kwargs": {},
      },
    };
    return ApiService.call().cancelLeave(id, body);
  }

  Future<ResponseData<dynamic>> deleteLeave(int id) {
    final body = {
      "params": {
        "args": [],
        "kwargs": {},
      },
    };
    return ApiService.call().actionCancelLeave(id, body);
  }
}
