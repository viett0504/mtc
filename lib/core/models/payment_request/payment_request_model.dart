import 'package:json_annotation/json_annotation.dart';

part 'payment_request_model.g.dart';

@JsonSerializable(createToJson: false)
class PaymentRequestModel {
  PaymentRequestModel({
    required this.total,
    required this.page,
    required this.pagesize,
    required this.paymentRequests,
    required this.fromDate,
    required this.toDate,
  });

  final int? total;
  final int? page;
  final int? pagesize;

  @JsonKey(name: 'payment_requests')
  final List<PaymentRequestElement>? paymentRequests;

  @JsonKey(name: 'from_date')
  final DateTime? fromDate;

  @JsonKey(name: 'to_date')
  final DateTime? toDate;

  factory PaymentRequestModel.fromJson(Map<String, dynamic> json) => _$PaymentRequestModelFromJson(json);

}

@JsonSerializable(createToJson: false)
class PaymentRequestElement {
  PaymentRequestElement({
    required this.id,
    required this.name,
    required this.paymentRequest,
    required this.totalPaymentProposed,
    required this.requestDate,
    required this.paymentDate,
    required this.messageApprovalActivity,
    required this.partner,
    required this.note,
    required this.state,
    required this.company,
    required this.systemRegistryId,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'payment_request')
  final PaymentRequest? paymentRequest;

  @JsonKey(name: 'total_payment_proposed')
  final int? totalPaymentProposed;

  @JsonKey(name: 'request_date')
  final DateTime? requestDate;
  @JsonKey(name: 'payment_date')
  final DateTime? paymentDate;
  @JsonKey(name: 'partner')
  final Partner? partner;
  final String? note;
  @JsonKey(name: 'state')
  final PaymentState? state;
  @JsonKey(name: 'message_approval_activity')
  final String? messageApprovalActivity;
  @JsonKey(name: 'company')
  final Company? company;
  @JsonKey(name: 'system_registry_id')
  final int? systemRegistryId;

  factory PaymentRequestElement.fromJson(Map<String, dynamic> json) => _$PaymentRequestElementFromJson(json);

}

@JsonSerializable(createToJson: false)
class Partner {
  Partner({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory Partner.fromJson(Map<String, dynamic> json) => _$PartnerFromJson(json);

}

@JsonSerializable(createToJson: false)
class Company {
  Company({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory Company.fromJson(Map<String, dynamic> json) => _$CompanyFromJson(json);

}

@JsonSerializable(createToJson: false)
class PaymentState {
  PaymentState({
    required this.key,
    required this.value,
  });

  final String? key;
  final String? value;

  factory PaymentState.fromJson(Map<String, dynamic> json) => _$PaymentStateFromJson(json);

}

class PaymentRequest {
  final int? id;
  final String? name;

  PaymentRequest({this.id, this.name});

  factory PaymentRequest.fromJson(Map<String, dynamic>? json) {
    if (json == null) return PaymentRequest();

    return PaymentRequest(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      name: json['name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
