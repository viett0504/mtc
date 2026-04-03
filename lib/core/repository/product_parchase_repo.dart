import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/product_purchase_model/product_department_response.dart';
import 'package:base_getx/core/models/product_purchase_model/product_purchase_detail_model.dart';
import 'package:base_getx/core/models/product_purchase_model/product_purchase_request_list_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class ProductPurchaseRepository {
  static ProductPurchaseRepository get call =>
      Injection.locator<ProductPurchaseRepository>();

  // danh sach tri tiet
  Future<List<PurchaseRequestModel>> listMyPurchase(
      {int page = 1, int size = 20, String? status, int? departmentId}) async {
    const query = '{id, name,request_status,request_owner_id{id,name},'
        'department_id{id,name},don_vi_yeu_cau_id{id,name},don_vi_nhan_id{id,name},receiver_id{id,name}, '
        'receiver_phone,date_confirmed, expected_pickup_date,proposal_code, '
        'purpose,purpose_note, priority}';

    List<String> filters = [
      '["category_id.approval_type", "=", "product"]',
      '["request_status", "not in", ["new"]]'
    ];

    if (status != null && status.isNotEmpty) {
      if (status.contains(',')) {
        final statusList = status.split(',');
        final statusFilters =
            statusList.map((s) => '["request_status", "=", "$s"]').join(',');
        filters.add('["OR", $statusFilters]');
      } else {
        filters.add('["request_status", "=", "$status"]');
      }
    }

    if (departmentId != null && departmentId != 0) {
      filters.add('["department_id", "=", $departmentId]');
    }

    final filter = filters.toString();
    final response = await ApiService.call()
        .getMyPurchaseRequests(query, filter, page, size);
    final data = ProductPurchaseRequestListModel.fromJson(response).result;
    return data;
  }

  // danh sach duyệt
  Future<List<PurchaseRequestModel>> listPurchase({
    int page = 1,
    int size = 20,
    String? status,
    int? departmentId,
  }) async {
    const query =
        '{id, name, request_status,request_owner_id{id,name},department_id{id,name},don_vi_yeu_cau_id{id,name},don_vi_nhan_id{id,name},receiver_id{id,name}, receiver_phone,date_confirmed, expected_pickup_date,proposal_code, purpose,purpose_note, priority}';
    List<String> filters = [
      '["category_id.approval_type", "=", "product"]',
      '["request_status", "not in", ["new"]]'
    ];

    if (status != null && status.isNotEmpty) {
      if (status.contains(',')) {
        final statusList = status.split(',');
        final statusFilters =
            statusList.map((s) => '["request_status", "=", "$s"]').join(',');
        filters.add('["OR", $statusFilters]');
      } else {
        filters.add('["request_status", "=", "$status"]');
      }
    }

    if (departmentId != null && departmentId != 0) {
      filters.add('["department_id", "=", $departmentId]');
    }

    final filter = filters.toString();
    final response = await ApiService.call()
        .getPurchaseApprovalList(query, filter, page, size);
    final data = ProductPurchaseRequestListModel.fromJson(response).result;
    return data;
  }

  Future<List<Department>> listDepartment({int page = 1, int size = 20}) async {
    const query = '{id, name}';
    const filter = '[["company_id","=",2]]';
    final response = await ApiService.call().getDepartment(query, filter);
    final data = ProductDepartmentListResponse.fromJson(response).result;
    return data;
  }

  // tri tiết của đề xuất
  Future<ProductPurchaseRequestDetail> detailPurchase(int id) async {
    const query =
        '{id,name,request_status,category_id{id,name},request_owner_id{id,name},department_id{id,name},don_vi_yeu_cau_id{id,name},don_vi_nhan_id{id,name},receiver_id{id,name}, receiver_phone,date_confirmed, expected_pickup_date,proposal_code, purpose,purpose_note, priority, product_line_ids{id,product_id{id,name,default_code},quantity,product_uom_id{id,name}},approver_ids{id,user_id{id,name,external_code},status}}';

    const filter = '[["category_id.approval_type","=","product"]]';
    final response =
        await ApiService.call().getPurchaseRequestDetail(id, query, filter);
    var data = ProductPurchaseRequestDetail.fromJson(response);
    return data;
  }

  Future<dynamic> cancelRequest(int id, String? reason) async {
    var body = {
      "params": {
        "args": [reason ?? "Lý do hủy"],
        "kwargs": {},
      }
    };
    final response = await ApiService.call().cancelPurchaseRequest(id, body);
    return response;
  }

  Future<dynamic> rejectRequest(int id, String? reason) async {
    var body = {
      "params": {
        "args": [reason ?? "Lý do từ chối"],
        "kwargs": {},
      }
    };
    final response = await ApiService.call().rejectPurchaseRequest(id, body);
    return response;
  }

  Future<dynamic> acceptRequest(int id) async {
    var body = {
      "params": {
        "args": [],
        "kwargs": {},
      }
    };
    final response = await ApiService.call().approvePurchaseRequest(id, body);
    return response;
  }

  Future<dynamic> createPurchaseRequest(Map<String, dynamic> body) async {
    final response = await ApiService.call().createPurchaseRequest(body);
    return response;
  }
}
