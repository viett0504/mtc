import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/purchase/department_response.dart';
import 'package:base_getx/core/models/purchase/purchase_detail_model.dart';
import 'package:base_getx/core/models/purchase/purchase_request_list_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class PurchaseRepository {
  static PurchaseRepository get call => Injection.locator<PurchaseRepository>();

  Future<List<PurchaseRequestModel>> listMyPurchase({
    int page = 1,
    int size = 20,
    String? status,
    int? departmentId,
  }) async {
    const query =
        '{id, name,request_status,request_owner_id{id,name},department_id{id,name},don_vi_yeu_cau_id{id,name},don_vi_nhan_id{id,name},receiver_id{id,name}, receiver_phone,date_confirmed, expected_pickup_date,proposal_code, purpose,purpose_note, priority}';

    List<String> filters = [
      '["category_id.approval_type", "=", "equipment"]',
      '["request_status", "not in", ["new"]]',
    ];

    if (status != null && status.isNotEmpty) {
      filters.add('["request_status", "=", "$status"]');
    }

    if (departmentId != null && departmentId != 0) {
      filters.add('["department_id", "=", $departmentId]');
    }

    final filter = filters.toString();
    print('filter');
    print(filter);
    final response = await ApiService.call().listMyPurchaseRequest(query, filter, page, size);
    final data = PurchaseRequestListModel.fromJson(response).result;
    return data;
  }

  Future<List<PurchaseRequestModel>> listPurchase({
    int page = 1,
    int size = 20,
    String? status,
    int? departmentId,
  }) async {
    const query =
        '{id, name, request_status,request_owner_id{id,name},department_id{id,name},don_vi_yeu_cau_id{id,name},don_vi_nhan_id{id,name},receiver_id{id,name}, receiver_phone,date_confirmed, expected_pickup_date,proposal_code, purpose,purpose_note, priority}';
    List<String> filters = [
      '["category_id.approval_type", "=", "equipment"]',
      '["request_status", "not in", ["new"]]',
    ];

    if (status != null && status.isNotEmpty) {
      filters.add('["request_status", "=", "$status"]');
    }

    if (departmentId != null && departmentId != 0) {
      filters.add('["department_id", "=", $departmentId]');
    }

    final filter = filters.toString();
    final response = await ApiService.call().listPurchaseRequest(query, filter, page, size);
    final data = PurchaseRequestListModel.fromJson(response).result;
    return data;
  }

  Future<List<Department>> listDepartment({int page = 1, int size = 20}) async {
    const query = '{id, name}';
    const filter = '[["company_id","=",2]]';
    final response = await ApiService.call().getDepartment(query, filter);
    final data = DepartmentListResponse.fromJson(response).result;
    return data;
  }

  Future<PurchaseRequestDetail> detailPurchase(int id) async {
    const query =
        '{id, name, request_status,category_id{id,name},request_owner_id{id,name},department_id{id,name},don_vi_yeu_cau_id{id,name},don_vi_nhan_id{id,name},receiver_id{id,name}, receiver_phone,date_confirmed, expected_pickup_date,proposal_code, purpose,purpose_note, priority,equipment_proposal_ids{id, equipment_category_id{id,name},equipment_category_code,equipment_type_code,equipment_type_name,equipment_category_name, equipment_qty,equipment_uom{id,name}, description},approver_ids{id,user_id{id,name,external_code},status}}';
    const filter = '[["category_id.approval_type","=","equipment"]]';
    final response = await ApiService.call().detailPurchaseRequest(id, query, filter);
    print(response);
    var data = PurchaseRequestDetail.fromJson(response);
    return data;
  }

  Future<dynamic> cancelRequest(int id, String? reason) async {
    var body = {
      "params": {
        "args": [reason ?? "Lý do hủy"],
        "kwargs": {},
      },
    };
    final response = await ApiService.call().actionCancelPurchase(id, body);
    return response;
  }

  Future<dynamic> rejectRequest(int id, String? reason) async {
    var body = {
      "params": {
        "args": [reason ?? "Lý do hủy"],
        "kwargs": {},
      },
    };
    final response = await ApiService.call().actionRejectPurchase(id, body);
    return response;
  }

  Future<dynamic> acceptRequest(int id) async {
    var body = {
      "params": {
        "args": [],
        "kwargs": {},
      },
    };
    final response = await ApiService.call().actionApprovePurchase(id, body);
    return response;
  }
}
