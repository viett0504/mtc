class ProductPurchaseRequestDetail {
  final int? id;
  final String? name;
  final String? requestStatus;
  final SimpleUser? requestOwner;
  final SimpleUser? department;
  final SimpleUser? donViYeuCau;
  final SimpleUser? donViNhan;
  final SimpleUser? receiver;
  final SimpleUser? categoryId;
  final String? receiverPhone; // Changed to String?
  final String? dateConfirmed;
  final String? expectedPickupDate; // Changed to String?
  final String? proposalCode;
  final String? purpose; // Changed to String?
  final String? purposeNote; // Changed to String?
  final String? priority; // Changed to String?
  final List<ProductLine>? productLines;
  final List<Approver>? approvers;
  final List<Message>? messages;

  ProductPurchaseRequestDetail({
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
    this.productLines,
    this.approvers,
    this.messages,
    this.categoryId,
  });

  factory ProductPurchaseRequestDetail.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ProductPurchaseRequestDetail();

    return ProductPurchaseRequestDetail(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      name: json['name']?.toString(),
      requestStatus: json['request_status']?.toString(),
      requestOwner: json['request_owner_id'] is Map ? SimpleUser.fromJson(json['request_owner_id']) : null,
      department: json['department_id'] is Map ? SimpleUser.fromJson(json['department_id']) : null,
      donViYeuCau: json['don_vi_yeu_cau_id'] is Map ? SimpleUser.fromJson(json['don_vi_yeu_cau_id']) : null,
      donViNhan: json['don_vi_nhan_id'] is Map ? SimpleUser.fromJson(json['don_vi_nhan_id']) : null,
      receiver: json['receiver_id'] is Map ? SimpleUser.fromJson(json['receiver_id']) : null,
      categoryId: json['category_id'] is Map ? SimpleUser.fromJson(json['category_id']) : null ,
      // Handle boolean false for receiverPhone
      receiverPhone: json['receiver_phone'] is bool && json['receiver_phone'] == false
          ? null // Or an empty string '' if you prefer
          : json['receiver_phone']?.toString(),
      dateConfirmed: json['date_confirmed']?.toString(),
      // Handle boolean false for expectedPickupDate
      expectedPickupDate: json['expected_pickup_date'] is bool && json['expected_pickup_date'] == false
          ? null // Or an empty string '' if you prefer
          : json['expected_pickup_date']?.toString(),
      proposalCode: json['proposal_code']?.toString(),
      // Handle boolean false for purpose
      purpose: json['purpose'] is bool && json['purpose'] == false
          ? null // Or an empty string '' if you prefer
          : json['purpose']?.toString(),
      // Handle boolean false for purposeNote
      purposeNote: json['purpose_note'] is bool && json['purpose_note'] == false
          ? null // Or an empty string '' if you prefer
          : json['purpose_note']?.toString(),
      // Handle boolean false for priority
      priority: json['priority'] is bool && json['priority'] == false
          ? null // Or an empty string '' if you prefer
          : json['priority']?.toString(),
      productLines: (json['product_line_ids'] is List)
          ? (json['product_line_ids'] as List).map((e) => ProductLine.fromJson(e)).toList()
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

class ProductLine {
  final int? id;
  final Product? product;
  final double? quantity;
  final SimpleUser? productUom;

  ProductLine({
    this.id,
    this.product,
    this.quantity,
    this.productUom,
  });

  factory ProductLine.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ProductLine();
    return ProductLine(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      product: json['product_id'] is Map
          ? Product.fromJson(json['product_id'])
          : null,
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toDouble()
          : double.tryParse('${json['quantity']}'),
      productUom: json['product_uom_id'] is Map
          ? SimpleUser.fromJson(json['product_uom_id'])
          : null,
    );
  }
}

class Product {
  final int? id;
  final String? name;
  final String? defaultCode;

  Product({this.id, this.name, this.defaultCode});

  factory Product.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Product();
    return Product(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      name: json['name']?.toString(),
      defaultCode: json['default_code']?.toString(),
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
  final String? subject; // Changed to String?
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
      // Handle boolean false for subject
      subject: json['subject'] is bool && json['subject'] == false
          ? null // Or an empty string '' if you prefer
          : json['subject']?.toString(),
      author: json['author_id'] is Map ? SimpleUser.fromJson(json['author_id']) : null,
      date: json['date']?.toString(),
      body: json['body']?.toString(),
    );
  }
}