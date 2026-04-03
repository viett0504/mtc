import 'dart:convert';
import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/business/business_v2/business_model.dart';
import 'package:base_getx/core/models/business/business_v2/business_trip_category.dart';
import 'package:base_getx/core/models/business/business_v2/detail_business_model.dart';
import 'package:base_getx/core/models/business/business_v2/list_data_common.dart';
import 'package:base_getx/core/models/business/business_v2/location_model.dart';
import 'package:base_getx/core/models/business/business_v2/transport_model.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/post_data/post_data.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';

class BusinessRepository {
  static BusinessRepository get call => Injection.locator<BusinessRepository>();

  Future<ListData<Business>> getBusinessList(
    BusinessType type, {
    String? startDate,
    String? endDate,
    int page = 1,
    int size = 20,
  }) async {
    final List<List<dynamic>> filters = [];

    if (startDate != null && startDate.isNotEmpty) {
      filters.add(["mission_plan_ids.date_start", ">=", startDate]);
    }

    if (endDate != null && endDate.isNotEmpty) {
      filters.add(["mission_plan_ids.date_start", "<=", endDate]);
    }

    if (type != BusinessType.all) {
      filters.add(["state", "=", type.key]);
    }

    final String? filterState = filters.isEmpty ? null : jsonEncode(filters); //

    return await ApiService.call().getBusinessList(filterState, page, size);
  }

  Future<LeaveDetailResponse> getBusinessDetail(id) {
    return ApiService.call().getBusinessDetail(
      id,
    );
  }

  //
  // Future<ResponseData> createBusiness(
  //   DateTime start,
  //   DateTime end,
  //   String reason,
  // ) async {
  //   final dateInStr = start.toUtc().fullDateTimeQuery();
  //   final dateOutStr = end.toUtc().fullDateTimeQuery();
  //   final deadline =
  //       DateTime.now().add(const Duration(days: 5)).fullDateTimeQuery();
  //   final businessCreate = BusinessCreate(
  //     deadline: deadline,
  //     title: reason,
  //     description: reason,
  //     employeeId: UserRepository.call.userId,
  //     currencyId: 24,
  //     missionPlanIds: [
  //       [
  //         0,
  //         0,
  //         MissionPlanIds(
  //           employeeId: UserRepository.call.userId,
  //           dateStart: dateInStr,
  //           dateEnd: dateOutStr,
  //         ).toJson(),
  //       ]
  //     ],
  //   );
  //
  //   final postBody = PostData(data: businessCreate);
  //   return ApiService.call()
  //       .createBusiness(postBody.toJson(businessCreate.toJson()));
  // }

  Future<ListData<Business>> getManagerApproveBusiness(
    BusinessManagerType status, {
    int page = 1,
    int size = 20,
  }) async {
    final statusFilter = status == BusinessManagerType.all ? null : '[["my_state","=","${status.key}"]]';
    return ApiService.call().getManagerApproveBusiness(statusFilter, page, size);
  }

  Future<ListData<Business>> getManagerHistoryBusiness(
    BusinessManagerType status, {
    int page = 1,
    int size = 20,
  }) async {
    final statusFilter = status == BusinessManagerType.all ? null : '"${status.key}"';
    return ApiService.call().getManagerHistoryBusiness(statusFilter, page, size);
  }

  Future<ResponseData<dynamic>> approveBusiness(int id) {
    const body = {
      "params": {"args": [], "kwargs": {}},
    };
    return ApiService.call().approveBusinessTrip(id, body);
  }

  Future<ResponseData<dynamic>> refuseBusiness(int id, String reason) {
    final body = {
      "params": {
        "args": [reason],
        "kwargs": {},
      },
    };
    return ApiService.call().refuseBusinessTrip(id, body);
  }

  Future<ResponseData<dynamic>> cancelBusiness(int id, String reason) {
    final body = {
      "params": {
        "args": [reason],
        "kwargs": {},
      },
    };
    return ApiService.call().cancelBusinessTrip(id, body);
  }

  //version 2
  Future<ListDataCommon<BusinessTripCategory>> getBusinessTripTypes() async {
    final response = await ApiService.call().getBusinessTripTypes();
    return response;
  }

  Future<ListDataCommon<LocationModel>> fetchLocations() async {
    final response = await ApiService.call().getBusinessTripLocations();
    return response;
  }

  Future<ListDataCommon<TransportModel>> fetchTransports() async {
    final response = await ApiService.call().getBusinessTransports();
    return response;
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

  Future<dynamic> createBusinessRaw(Map<String, dynamic> params) async {
    final response = ApiService.call().createBusinessTrip(params);
    return response;
  }

  Future<ListDataCommon<BusinessModel>> getMyBusinessTripRequests(
    BusinessType type, {
    String? startDate,
    String? endDate,
    bool? isWorkFromHome = false,
    int page = 1,
    int size = 10,
  }) async {
    var filter = '';
    bool notWorkFromHome = !(isWorkFromHome ?? false);
    String? fillterWorkFromHome = !notWorkFromHome ? '' : '"|",';
    if (type.key == 'all') {
      filter =
          '[$fillterWorkFromHome["holiday_status_id.is_business_trip","=",$notWorkFromHome],["holiday_status_id.is_training","=",$notWorkFromHome],["holiday_status_id.is_wfh","=",$isWorkFromHome],["request_date_from",">=","$startDate"],["request_date_to","<=","$endDate"],["state","!=","draft"]]';
    } else {
      filter =
          '[$fillterWorkFromHome["holiday_status_id.is_business_trip","=",$notWorkFromHome],["holiday_status_id.is_training","=",$notWorkFromHome],["holiday_status_id.is_wfh","=",$isWorkFromHome],["request_date_from",">=","$startDate"],["request_date_to","<=","$endDate"],["state","=","${type.key}"]]';
    }
    final response = ApiService.call().getMyBusinessTripRequests(filter, page, size);
    return response;
  }

  Future<ListDataCommon<BusinessModel>> getBusinessRequests(
    BusinessManagerType type, {
    String? startDate,
    String? endDate,
    bool? isWorkFromHome = false,
    int page = 1,
    int size = 10,
  }) async {
    // print(query);
    var filter = '';
    bool notWorkFromHome = !(isWorkFromHome ?? false);
    String? fillterWorkFromHome = !notWorkFromHome ? '' : '"|",';
    print('type.key');
    print(type.key);
    if (type.key == 'all') {
      filter =
          '[$fillterWorkFromHome["holiday_status_id.is_business_trip","=",$notWorkFromHome],["holiday_status_id.is_training","=",$notWorkFromHome],["holiday_status_id.is_wfh","=",$isWorkFromHome],["request_date_from",">=","$startDate"],["request_date_to","<=","$endDate"],["state","!=","draft"]]';
    } else {
      filter =
          '[$fillterWorkFromHome["holiday_status_id.is_business_trip","=",$notWorkFromHome],["holiday_status_id.is_training","=",$notWorkFromHome],["holiday_status_id.is_wfh","=",$isWorkFromHome],["request_date_from",">=","$startDate"],["request_date_to","<=","$endDate"],["state","=","${type.key}"]]';
    }
    final response = ApiService.call().getManagerApproveBusinessTrip(filter, page, size);
    return response;
  }

  Future<dynamic> deleteBusiness(int id) {
    return ApiService.call().deleteTrainingWorkFromHome(id);
  }
}
