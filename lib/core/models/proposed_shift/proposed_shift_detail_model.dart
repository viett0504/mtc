class ProposedShiftDetail {
  final UserRequest? userRequest;
  final SlotChangeId? slotChangeId;
  final ShiftState? state;
  final String date;
  final String dateRequest;
  final String dateChange;
  final ShiftTemplate? template;
  final ShiftTemplate? templateChange;
  final String reason;
  final List<Approver> approver;
  final UserRequest? userChange;

  ProposedShiftDetail({
    this.userRequest,
    this.slotChangeId,
    this.state,
    required this.date,
    required this.dateRequest,
    required this.dateChange,
    this.template,
    this.templateChange,
    required this.reason,
    required this.approver,
    this.userChange,
  });

  factory ProposedShiftDetail.fromJson(Map<String, dynamic> json) {
    return ProposedShiftDetail(
      userRequest: json['user_request'] != null
          ? UserRequest.fromJson(json['user_request'])
          : null,
      slotChangeId: json['slot_change_id'] != null
          ? SlotChangeId.fromJson(json['slot_change_id'])
          : null,
      state: json['state'] != null ? ShiftState.fromJson(json['state']) : null,
      date: json['date']?.toString() ?? '',
      dateRequest: json['date_request']?.toString() ?? '',
      dateChange: json['date_change']?.toString() ?? '',
      template: json['template'] != null
          ? ShiftTemplate.fromJson(json['template'])
          : null,
      templateChange: json['template_change'] != null
          ? ShiftTemplate.fromJson(json['template_change'])
          : null,
      reason: json['reason']?.toString() ?? '',
      approver: (json['approver'] as List<dynamic>?)
              ?.map((e) => Approver.fromJson(e))
              .toList() ??
          [],
      userChange: json['user_change'] != null
          ? UserRequest.fromJson(json['user_change'])
          : null,
    );
  }
}

class UserRequest {
  final int id;
  final String name;

  UserRequest({required this.id, required this.name});

  factory UserRequest.fromJson(Map<String, dynamic> json) {
    return UserRequest(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}

class SlotChangeId {
  final String key;
  final String value;

  SlotChangeId({required this.key, required this.value});

  factory SlotChangeId.fromJson(Map<String, dynamic> json) {
    return SlotChangeId(
      key: json['key']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }
}

class ShiftState {
  final String key;
  final String value;

  ShiftState({required this.key, required this.value});

  factory ShiftState.fromJson(Map<String, dynamic> json) {
    return ShiftState(
      key: json['key']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }
}

class ShiftTemplate {
  final int id;
  final String name;

  ShiftTemplate({required this.id, required this.name});

  factory ShiftTemplate.fromJson(Map<String, dynamic> json) {
    return ShiftTemplate(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}

class Approver {
  final int id;
  final String name;

  Approver({required this.id, required this.name});

  factory Approver.fromJson(Map<String, dynamic> json) {
    return Approver(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}
