import 'dart:convert';
import 'dart:io';

import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/post_data/post_data.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:camera/camera.dart';
import 'package:path/path.dart' as p;

class InoutRepo {
  InoutRepo();

  static InoutRepo get call => Injection.locator<InoutRepo>();

  Future<ListData<InOut>> getInOutHistories(
    DateTime from,
    DateTime to, {
    int page = 1,
    int size = 20,
  }) {
    // const query = "{id, employee_id{id, name}, check_in, check_out, valid_check_in, valid_check_out}";
    final userId = UserRepository.call.userId;
    final timeFrom = from.dayMonthYearPost();
    final timeTo = to.dayMonthYearPost();
    // final filter = '[["employee_id","=",$userId],["check_in",">=","$timeFrom"], ["check_in","<","$timeTo"]]';
    return ApiService.call().getInOutHistories(userId, timeFrom, timeTo, page, size);
  }

  Future<void> requestEditInOut(
    int id,
    DateTime dateIn,
    DateTime dateOut,
    String reason,
  ) {
    final dateInStr = dateIn.fullDateTimeQuery();
    final dateOutStr = dateOut.fullDateTimeQuery();
    final editInOutRequest = EditInOutRequest(
      approvalTypeId: 13,
      attendanceId: id,
      requestCheckin: dateInStr,
      requestCheckout: dateOutStr,
      description: reason,
      deadline: DateTime.now().add(const Duration(days: 5)).dayMonthYearPost(),
      employeeId: UserRepository.call.userId,
      currencyId: 24,
    );
    final body = PostData<EditInOutRequest>(data: editInOutRequest);
    return ApiService.call().postRequestEditInOut(body.toJson(editInOutRequest.toJson()));
  }

  Future<ListData<InOutRequest>> getInOutRequest(
    String state, {
    int page = 1,
    int size = 20,
  }) {
    const query =
        "{id,title,description, state,approval_type_id{id, name},employee_id{id, name}, request_checkin, request_checkout, attendance_id{id, valid_check_in, valid_check_out}, actual_check_in, actual_check_out}";
    final userId = UserRepository.call.userId;
    final filter = '[["employee_id","=",$userId], ["state","=","$state"]]';
    return ApiService.call().getInOutRequest(query, filter, page, size);
  }

  Future<ListData<MyInOutRequest>> getMyInOutRequest(
    String? state,
    bool? isMyRequest, {
    int page = 1,
    int size = 20,
  }) async {
    final userId = UserRepository.call.userId;
    const query =
        '{id, name, employee_id{id, name}, date, type, time, reason, state, approver_id{id, name}, attachment_url, approved_time, shift_id {id, name}, valid_checkin, valid_checkout,actual_checkin, actual_checkout}';
    final filter = '[["employee_id","=",$userId], ["state","=","$state"]]';
    final filterAdmin = '[["approver_id","=",$userId], ["state","=","$state"]]';
    return await ApiService.call().getMyInOutRequest(
      query,
      isMyRequest == true ? filter : filterAdmin,
      "create_date DESC",
      page,
      size,
    );
  }

  Future<ListData<MyInOutRequest>> getInOutManagerRequest(
    String state, {
    int page = 1,
    int size = 20,
  }) {
    return ApiService.call().getInOutManagerHistory('"$state"', page, size);
  }

  Future<void> refuseRequest(int id, String reason) {
    final body = {
      "params": {
        "kwargs": {"reason": reason},
      },
    };
    return ApiService.call().refuseInOutRequest(id, body);
  }

  Future<void> cancelRequest(int id, String reason) {
    final body = {
      "params": {
        "kwargs": {"reason": reason},
      },
    };
    return ApiService.call().cancelRequest(id, {});
  }

  Future<void> cancelRequestInOut(int id, String reason) {
    final body = {
      "params": {
        "kwargs": {"reason": reason},
      },
    };
    return ApiService.call().cancelRequestInOut(id, {});
  }

  Future<ResponseData<dynamic>> approveRequest(int id) {
    final body = {
      "params": {
        "data ": {},
      },
    };
    return ApiService.call().approveRequestTime(id, body);
  }

  Future<void> uploadImageInOut(List<XFile> files, int resId) async {
    final List<Map<String, dynamic>> dataList = [];
    for (final file in files) {
      final bytes = await File(file.path).readAsBytes();
      final base64Str = base64Encode(bytes);
      final mimeType = getExtension(file) ?? 'application/octet-stream';
      dataList.add({
        "name": file.name,
        "type": "binary",
        "mimetype": mimeType,
        "res_model": "hr.adjustment.time",
        "res_id": resId,
        "datas": base64Str,
      });
    }
    final body = {
      "params": {
        "data": dataList,
      },
    };
    return await ApiService.call().createAttachmentInOut(body);
  }

  Future<dynamic> createInOut({
    required String date,
    required String type,
    String? reason,
    int? approveId,
    String? time,
  }) async {
    final userId = UserRepository.call.userId;
    final body = {
      "params": {
        "data": {
          "employee_id": userId,
          "date": date,
          "type": type, // check_in hoặc check_out
          "reason": reason ?? "Quên chấm công",
          "approver_id": approveId,
          "time": time, //"2025-06-03 00:05"  // truyền UTC
        },
      },
    };
    return await ApiService.call().createInOut(body);
  }

  Future<ListData<User>> listUser(
    String keyword, {
    int? page = 1,
    int? pageSize = 10,
  }) async {
    const query = '{id,name,code,job_id{id,name},department_id{id,name},user_id}';
    final filter = '["|", ["code", "ilike", "$keyword"], ["name", "ilike", "$keyword"]]';
    return await ApiService.call().getUserManager(query, filter, page ?? 1, pageSize ?? 10);
  }

  Future<ListData<User>> searchApproverUsers(String keyword, {int? page = 1, int? pageSize = 10}) async {
    final result = await ApiService.call().searchApprovers(
      '{id,name,login,job_title}',
      '["|", ["employee_id.code", "ilike", "$keyword"], ["name", "ilike", "$keyword"]]',
      page ?? 1,
      pageSize ?? 20,
    );
    return result;
  }

  Future<dynamic> actionSend(int? id) async {
    return await ApiService.call().actionSend(id ?? 0, {});
  }

  String getExtension(XFile file) {
    final extension = p.extension(file.path); // ví dụ: ".jpg"
    print('Đuôi file là: $extension');
    return file.mimeType ?? 'image/${extension.replaceAll('.', '')}';
  }
}
