import 'dart:convert';
import 'dart:io';

import 'package:json_annotation/json_annotation.dart';
import 'package:path_provider/path_provider.dart';

part 'payment_request_detail_model.g.dart';

@JsonSerializable(createToJson: false)
class PaymentRequestDetailModel {
  PaymentRequestDetailModel({
    required this.paymentRequestsDetails,
  });

  @JsonKey(name: 'payment_requests_details')
  final List<PaymentRequestsDetail>? paymentRequestsDetails;

  factory PaymentRequestDetailModel.fromJson(Map<String, dynamic> json) => _$PaymentRequestDetailModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class PaymentRequestsDetail {
  PaymentRequestsDetail({
    required this.uid,
    required this.id,
    required this.name,
    required this.totalPaymentProposed,
    required this.partnerId,
    required this.currencyId,
    required this.requestDate,
    required this.paymentDate,
    required this.state,
    required this.paymentType,
    required this.paymentMethod,
    required this.accountMoves,
    required this.total,
    required this.file,
    required this.paymentApproved,
    required this.messageIds,
    required this.systemRegistryId,
    required this.host,
    required this.modelName,
    required this.externalCode,
    required this.employeeId,
    required this.action,
    required this.note,
    required this.userRequest,
    required this.department,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'total_payment_proposed')
  final int? totalPaymentProposed;

  @JsonKey(name: 'partner_id')
  final Id? partnerId;

  @JsonKey(name: 'currency_id')
  final Id? currencyId;

  @JsonKey(name: 'request_date')
  final DateTime? requestDate;

  @JsonKey(name: 'payment_date')
  final DateTime? paymentDate;

  final PaymentMethod? state;

  @JsonKey(name: 'payment_type')
  final PaymentMethod? paymentType;

  @JsonKey(name: 'payment_method')
  final PaymentMethod? paymentMethod;

  @JsonKey(name: 'account_moves')
  final List<AccountMove>? accountMoves;

  final Total? total;

  @JsonKey(name: 'attachments')
  final List<Attachment>? file;

  @JsonKey(name: 'payment_approved')
  final List<PaymentApproved>? paymentApproved;

  @JsonKey(name: 'message_ids')
  final List<MessageId>? messageIds;

  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;

  @JsonKey(name: 'model_name')
  final String? modelName;

  final String? host;

  @JsonKey(name: 'note')
  final String? note;

  @JsonKey(name: 'user_request')
  final Department? userRequest;

  @JsonKey(name: 'department_id')
  final Department? department;

  @JsonKey(name: 'external_code')
  final List<String>? externalCode;

  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'uid')
  final List<int>? uid;

  final List<ActionItem>? action;

  factory PaymentRequestsDetail.fromJson(Map<String, dynamic> json) {
    final rawUid = json['uid'];
    final rawExcode = json['external_code'];

    List<int>? parsedUid;
    if (rawUid is int) {
      parsedUid = [rawUid];
    } else if (rawUid is List) {
      parsedUid = rawUid.map((e) => e is int ? e : int.tryParse(e.toString()) ?? 0).toList();
    }

    List<String>? parsedExcode;
    if (rawExcode is String) {
      parsedExcode = [rawExcode];
    } else if (rawExcode is List) {
      parsedExcode = rawExcode.map((e) => e.toString()).toList();
    }

    return PaymentRequestsDetail(
      uid: parsedUid,
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      totalPaymentProposed: (json['total_payment_proposed'] as num?)?.toInt(),
      partnerId: json['partner_id'] == null ? null : Id.fromJson(json['partner_id'] as Map<String, dynamic>),
      currencyId: json['currency_id'] == null ? null : Id.fromJson(json['currency_id'] as Map<String, dynamic>),
      requestDate: json['request_date'] == null ? null : DateTime.tryParse(json['request_date']),
      paymentDate: json['payment_date'] == null ? null : DateTime.tryParse(json['payment_date']),
      state: json['state'] == null ? null : PaymentMethod.fromJson(json['state']),
      paymentType: json['payment_type'] == null ? null : PaymentMethod.fromJson(json['payment_type']),
      paymentMethod: json['payment_method'] == null ? null : PaymentMethod.fromJson(json['payment_method']),
      accountMoves: (json['account_moves'] as List?)?.map((e) => AccountMove.fromJson(e)).toList(),
      total: json['total'] == null ? null : Total.fromJson(json['total']),
      file: (json['attachments'] as List?)?.map((e) => Attachment.fromJson(e)).toList(),
      paymentApproved: (json['payment_approved'] as List?)?.map((e) => PaymentApproved.fromJson(e)).toList(),
      messageIds: (json['message_ids'] as List?)?.map((e) => MessageId.fromJson(e)).toList(),
      systemRegistryId: (json['system_registry_id'] as num?)?.toInt(),
      host: json['host'] as String?,
      modelName: json['model_name'] as String?,
      externalCode: parsedExcode,
      employeeId: (json['employee_id'] as num?)?.toInt(),
      action: (json['action'] as List?)?.map((e) => ActionItem.fromJson(e)).toList(),
      note: json['note'] as String?,
      userRequest: json['user_request'] == null ? null : Department.fromJson(json['user_request']),
      department: json['department_id'] == null ? null : Department.fromJson(json['department_id']),
    );
  }
}

@JsonSerializable(createToJson: false)
class Id {
  Id({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory Id.fromJson(Map<String, dynamic> json) => _$IdFromJson(json);
}

class Department {
  final int? id;
  final String? name;

  Department({this.id, this.name});

  factory Department.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Department();
    return Department(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      name: json['name']?.toString(),
    );
  }
}

@JsonSerializable(createToJson: false)
class PaymentMethod {
  PaymentMethod({
    required this.key,
    required this.value,
  });

  final String? key;
  final String? value;

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => _$PaymentMethodFromJson(json);
}

@JsonSerializable(createToJson: false)
class PaymentApproved {
  PaymentApproved({
    required this.id,
    required this.name,
    required this.state,
  });

  final int? id;
  final String? name;
  final PaymentMethod? state;

  factory PaymentApproved.fromJson(Map<String, dynamic> json) => _$PaymentApprovedFromJson(json);
}

@JsonSerializable(createToJson: false)
class AccountMove {
  AccountMove({
    required this.id,
    required this.name,
    required this.invoiceDate,
    required this.requestAmount,
    required this.paidAmount,
    required this.totalAmount,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'invoice_date')
  final DateTime? invoiceDate;

  @JsonKey(name: 'request_amount')
  final int? requestAmount;

  @JsonKey(name: 'paid_amount')
  final int? paidAmount;

  @JsonKey(name: 'total_amount')
  final int? totalAmount;

  factory AccountMove.fromJson(Map<String, dynamic> json) => _$AccountMoveFromJson(json);
}

@JsonSerializable(createToJson: false)
class Total {
  Total({
    required this.totalAmount,
    required this.totalPaid,
    required this.totalPaymentProposed,
  });

  @JsonKey(name: 'total_amount')
  final int? totalAmount;

  @JsonKey(name: 'total_paid')
  final int? totalPaid;

  @JsonKey(name: 'total_payment_proposed')
  final int? totalPaymentProposed;

  factory Total.fromJson(Map<String, dynamic> json) => _$TotalFromJson(json);
}

@JsonSerializable(createToJson: false)
class MessageId {
  MessageId({
    required this.id,
    required this.avatar,
    required this.subject,
    required this.authorId,
    required this.date,
    required this.body,
  });

  final int? id;
  final String? avatar;
  final String? subject;

  @JsonKey(name: 'author_id')
  final Id? authorId;

  final DateTime? date;
  final String? body;

  factory MessageId.fromJson(Map<String, dynamic> json) => _$MessageIdFromJson(json);
}

@JsonSerializable(createToJson: false)
class ActionItem {
  ActionItem({
    required this.key,
    required this.value,
  });

  final String? key;
  final String? value;

  factory ActionItem.fromJson(Map<String, dynamic> json) => _$ActionItemFromJson(json);
}

@JsonSerializable(createToJson: false)
class Attachment {
  final int? id;
  final String? name;
  final String? mimetype;
  final String? datas;
  final String? url;

  Attachment({
    this.id,
    this.name,
    this.mimetype,
    this.datas,
    this.url,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] as int?,
      name: json['name'] as String?,
      mimetype: json['mimetype'] as String?,
      datas: json['datas'] as String?,
      url: json['url'] as String?,
    );
  }

  /// ✅ Tính kích thước base64 (đơn vị byte)
  int get fileSizeInBytes {
    try {
      final decodedBytes = base64Decode(datas ?? '');
      return decodedBytes.length;
    } catch (_) {
      return 0;
    }
  }

  /// ✅ Tạo file tạm từ base64 → trả về đường dẫn
  Future<String?> getTempFilePath() async {
    try {
      if (datas == null || name == null) return null;

      final decodedBytes = base64Decode(datas!);
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/$name';
      final file = File(filePath);
      await file.writeAsBytes(decodedBytes);
      return file.path;
    } catch (e) {
      print('Lỗi tạo file từ base64: $e');
      return null;
    }
  }

  String? get fileExtension {
    if (name == null) return null;
    final parts = name!.split('.');
    return parts.length > 1 ? '.${parts.last}' : null;
  }
}
