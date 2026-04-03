class ProductPurchaseRequestListModel {
  final int? count;
  final int? current;
  final int? totalPages;
  final List<PurchaseRequestModel> result;

  ProductPurchaseRequestListModel({
    this.count,
    this.current,
    this.totalPages,
    required this.result,
  });

  factory ProductPurchaseRequestListModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ProductPurchaseRequestListModel(result: []);
    return ProductPurchaseRequestListModel(
      count: json['count'] is int ? json['count'] : int.tryParse('${json['count']}'),
      current: json['current'] is int ? json['current'] : int.tryParse('${json['current']}'),
      totalPages: json['total_pages'] is int ? json['total_pages'] : int.tryParse('${json['total_pages']}'),
      result: (json['result'] is List)
          ? (json['result'] as List)
          .map((e) => PurchaseRequestModel.fromJson(e))
          .toList()
          : [],
    );
  }
}

class PurchaseRequestModel {
  final int? id;
  final String? name;
  final String? requestStatus;
  final SimpleUser? requestOwner;
  final SimpleUser? department;
  final SimpleUser? donViYeuCau;
  final SimpleUser? donViNhan;
  final SimpleUser? receiver;
  final String? receiverPhone;
  final String? dateConfirmed;
  final String? expectedPickupDate;
  final String? proposalCode;
  final String? purpose;
  final String? purposeNote;
  final String? priority;

  PurchaseRequestModel({
    this.id,
    this.name,
    this.requestStatus,
    this.requestOwner,
    this.department,
    this.donViYeuCau,
    this.donViNhan,
    this.receiver,
    this.receiverPhone,
    this.dateConfirmed,
    this.expectedPickupDate,
    this.proposalCode,
    this.purpose,
    this.purposeNote,
    this.priority,
  });

  factory PurchaseRequestModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return PurchaseRequestModel();
    return PurchaseRequestModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      name: json['name']?.toString(),
      requestStatus: json['request_status']?.toString(),
      requestOwner: json['request_owner_id'] is Map
          ? SimpleUser.fromJson(json['request_owner_id'])
          : null,
      department: json['department_id'] is Map
          ? SimpleUser.fromJson(json['department_id'])
          : null,
      donViYeuCau: json['don_vi_yeu_cau_id'] is Map
          ? SimpleUser.fromJson(json['don_vi_yeu_cau_id'])
          : null,
      donViNhan: json['don_vi_nhan_id'] is Map
          ? SimpleUser.fromJson(json['don_vi_nhan_id'])
          : null,
      receiver: json['receiver_id'] is Map
          ? SimpleUser.fromJson(json['receiver_id'])
          : null,
      receiverPhone: json['receiver_phone']?.toString(),
      dateConfirmed: json['date_confirmed']?.toString(),
      expectedPickupDate: json['expected_pickup_date']?.toString(),
      proposalCode: json['proposal_code']?.toString(),
      purpose: json['purpose']?.toString(),
      purposeNote: json['purpose_note']?.toString(),
      priority: json['priority']?.toString(),
    );
  }
}

class SimpleUser {
  final int? id;
  final String? name;

  SimpleUser({this.id, this.name});

  factory SimpleUser.fromJson(Map<String, dynamic>? json) {
    if (json == null) return SimpleUser();
    return SimpleUser(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      name: json['name']?.toString(),
    );
  }
}
