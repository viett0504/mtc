class PurchaseRequestDetail {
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
  final SimpleUser? categoryId;
  final String? purposeNote;
  final String? priority;
  final List<EquipmentProposal>? equipmentProposals;
  final List<Approver>? approvers;
  final List<Message>? messages;

  PurchaseRequestDetail({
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
    this.equipmentProposals,
    this.approvers,
    this.messages,
    this.categoryId,
  });

  factory PurchaseRequestDetail.fromJson(Map<String, dynamic>? json) {
    if (json == null) return PurchaseRequestDetail();

    return PurchaseRequestDetail(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      name: json['name']?.toString(),
      requestStatus: json['request_status']?.toString(),
      requestOwner: json['request_owner_id'] is Map ? SimpleUser.fromJson(json['request_owner_id']) : null,
      department: json['department_id'] is Map ? SimpleUser.fromJson(json['department_id']) : null,
      donViYeuCau: json['don_vi_yeu_cau_id'] is Map ? SimpleUser.fromJson(json['don_vi_yeu_cau_id']) : null,
      donViNhan: json['don_vi_nhan_id'] is Map ? SimpleUser.fromJson(json['don_vi_nhan_id']) : null,
      receiver: json['receiver_id'] is Map ? SimpleUser.fromJson(json['receiver_id']) : null,
      categoryId:  json['category_id'] is Map ? SimpleUser.fromJson(json['category_id']) : null,
      receiverPhone: json['receiver_phone']?.toString(),
      dateConfirmed: json['date_confirmed']?.toString(),
      expectedPickupDate: json['expected_pickup_date'] is String ? json['expected_pickup_date'] : null,
      proposalCode: json['proposal_code']?.toString(),
      purpose: json['purpose']?.toString(),
      purposeNote: json['purpose_note'] is String ? json['purpose_note'] : null,
      priority: json['priority'] is String ? json['priority'] : null,
      equipmentProposals: (json['equipment_proposal_ids'] is List)
          ? (json['equipment_proposal_ids'] as List).map((e) => EquipmentProposal.fromJson(e)).toList()
          : [],
      approvers: (json['approver_ids'] is List)
          ? (json['approver_ids'] as List).map((e) => Approver.fromJson(e)).toList()
          : [],
      messages: (json['message_ids'] is List)
          ? (json['message_ids'] as List).map((e) => Message.fromJson(e)).toList()
          : [],
    );
  }
}

class SimpleUser {
  final int? id;
  final String? name;
  final String? externalCode;
  SimpleUser({this.id, this.name, this.externalCode});

  factory SimpleUser.fromJson(Map<String, dynamic>? json) {
    if (json == null) return SimpleUser();

    int? parsedId;
    if (json['id'] is int) {
      parsedId = json['id'];
    } else if (json['id'] is String) {
      parsedId = int.tryParse(json['id']);
    } else if (json['id'] is bool && json['id'] == false) {
      parsedId = null;
    }

    String? parsedName;
    if (json['name'] is String) {
      parsedName = json['name'];
    } else if (json['name'] is bool && json['name'] == false) {
      parsedName = null;
    } else {
      parsedName = json['name']?.toString();
    }

    String? parsedExternalCode;
    if (json['external_code'] is String) {
      parsedExternalCode = json['external_code'];
    } else if (json['external_code'] is bool && json['external_code'] == false) {
      parsedExternalCode = null;
    } else {
      parsedExternalCode = json['external_code']?.toString();
    }

    return SimpleUser(
      id: parsedId,
      name: parsedName,
      externalCode: parsedExternalCode,
    );
  }
}

class EquipmentProposal {
  final int? id;
  final SimpleUser? equipmentCategory;
  final String? equipmentCategoryCode;
  final String? equipmentTypeCode;
  final String? equipmentTypeName;
  final String? equipmentCategoryName;
  final double? equipmentQty;
  final SimpleUser? equipmentUom;
  final String? description;

  EquipmentProposal({
    this.id,
    this.equipmentCategory,
    this.equipmentCategoryCode,
    this.equipmentTypeCode,
    this.equipmentTypeName,
    this.equipmentCategoryName,
    this.equipmentQty,
    this.equipmentUom,
    this.description,
  });

  factory EquipmentProposal.fromJson(Map<String, dynamic>? json) {
    if (json == null) return EquipmentProposal();
    return EquipmentProposal(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      equipmentCategory: json['equipment_category_id'] is Map
          ? SimpleUser.fromJson(json['equipment_category_id'])
          : null,
      equipmentCategoryCode: json['equipment_category_code']?.toString(),
      equipmentTypeCode: json['equipment_type_code']?.toString(),
      equipmentTypeName: json['equipment_type_name']?.toString(),
      equipmentCategoryName: json['equipment_category_name']?.toString(),
      equipmentQty: (json['equipment_qty'] is num)
          ? (json['equipment_qty'] as num).toDouble()
          : double.tryParse('${json['equipment_qty']}'),
      equipmentUom: json['equipment_uom'] is Map
          ? SimpleUser.fromJson(json['equipment_uom'])
          : null,
      description: json['description'] is String ? json['description'] : null,
    );
  }
}

class Approver {
  final int? id;
  final SimpleUser? user;
  final String? status;

  Approver({this.id, this.user, this.status});

  factory Approver.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Approver();
    return Approver(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      user: json['user_id'] is Map ? SimpleUser.fromJson(json['user_id']) : null,
      status: json['status']?.toString(),
    );
  }
}

class Message {
  final int? id;
  final String? avatar;
  final String? subject;
  final SimpleUser? author;
  final String? date;
  final String? body;

  Message({
    this.id,
    this.avatar,
    this.subject,
    this.author,
    this.date,
    this.body,
  });

  factory Message.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Message();
    return Message(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      avatar: json['avatar']?.toString(),
      subject: json['subject']?.toString(),
      author: json['author_id'] is Map ? SimpleUser.fromJson(json['author_id']) : null,
      date: json['date']?.toString(),
      body: json['body']?.toString(),
    );
  }
}
