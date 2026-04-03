import 'dart:convert';

import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/payment_request/payment_request_detail_model.dart';
import 'package:base_getx/core/models/payment_request/payment_request_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class PaymentRequestRepository {
  static PaymentRequestRepository get call => Injection.locator<PaymentRequestRepository>();

  Future<PaymentRequestModel?> listPayment({
    bool? isMyRequest,
    dynamic? searchFilters, // can be String or List<Map<String,String>>
    int page = 1,
    int size = 10,
    String? fromDate,
    String? toDate,
    String? company,
    String? state,
  }) async {
    Map<String, dynamic> data = {
      'page': page,
      'page_size': size,
      if (company != null && company.isNotEmpty) 'company_id': company,
      if (state != null && state.isNotEmpty) 'status': state,
      if ((fromDate ?? '').isNotEmpty) 'from_date': fromDate,
      if ((toDate ?? '').isNotEmpty) 'to_date': toDate,
      'type': (isMyRequest ?? true) ? 'my_payment_requests' : '',
    };

    // Support both String and List<Map> for keyword
    if (searchFilters != null) {
      if (searchFilters is String) {
        final s = searchFilters.trim();
        if (s.isNotEmpty) {
          data['keyword'] = s;
        }
      } else if (searchFilters is List && searchFilters.isNotEmpty) {
        data['keyword'] = jsonEncode(searchFilters);
      }
    }

    final response = await ApiService.call().listPaymentRequest(data); // Map<String, dynamic>

    if (response == null) return null;

    // Parse từ Map sang PaymentRequest
    return PaymentRequestModel.fromJson(response);
  }

  Future<PaymentRequestDetailModel?> fetchDetail({int? approverId, int? id, int? systemRegistryId}) async {
    final query = <String, dynamic>{};
    if(approverId != null) query['approval_request_id'] = approverId;
    if(id != null) query['payment_request_id'] = id;
    if(systemRegistryId != null) query['system_registry_id'] = systemRegistryId;

    final response = await ApiService.call().listPaymentDetailRequest(query);
    if (response == null) return null;
    return PaymentRequestDetailModel.fromJson(response);
  }

  Future<List<Map<String, dynamic>>> fetchStatusRaw({String? status}) async {
    final q = <String, dynamic>{ if (status != null) 'status': status };
    final res = await ApiService.call().listStatus(q);

    final List data = (res is Map) ? (res['status'] as List? ?? const []) : (res as List? ?? const []);
    return data.cast<Map<String, dynamic>>();
  }
  Future<List<Map<String, dynamic>>> fetchCompanyRaw({String? company}) async {
    final q = <String, dynamic>{ if (company != null) 'companies': company };
    final res = await ApiService.call().listCompanies(q);

    final List data = (res is Map) ? (res['data'] as List? ?? const []) : (res as List? ?? const []);
    return data.cast<Map<String, dynamic>>();
  }

  Future<bool> approvePayment({
    required int paymentRequestId,
    required String modelName,
    required String actionName,
    required int systemRegistryId,
    String? reason, required int companyId,
  }) async {
    final Map<String, dynamic> payload = {
      "payment_request_id": paymentRequestId,
      "model_name": modelName,
      "action_name": actionName,
      "system_registry_id": systemRegistryId,
      if ((reason ?? '').isNotEmpty) "reason": reason,
    };

    try {
      final response = await ApiService.call().updatePaymentApproved(payload);
      final success = isApiSuccess(response); // true

      // Kiểm tra response success
      if (success) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> multipleApproved({
    required List<Map<String, dynamic>> paymentRequests,
    String? modelName,
    String? actionName,
  }) async {
    final Map<String, dynamic> payload = {
      "payment_request": paymentRequests,
      "model_name": "approval.request",
      "action_name": "action_approve",
    };

    try {
      final response = await ApiService.call().multipleApproved(payload);
      final success = isApiSuccess(response); // true

      // Kiểm tra response success
      if (success) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }


  Future<dynamic> actionRefusePayment({
    required int paymentRequestId,
    required int systemRegisterId,
    String? reason, required int companyId,
  }) async {
    final Map<String, dynamic> payload = {
      "system_registry_id": systemRegisterId,
      "approval_request_id": paymentRequestId,
      "reason": reason,
    };

    try {
      final response = await ApiService.call().actionPaymentRefuse(payload);
      return response;
    } catch (e) {}
  }

  bool isApiSuccess(Map<String, dynamic> json) {
    return json.containsKey('result') && json['result'] is Map;
  }
}
