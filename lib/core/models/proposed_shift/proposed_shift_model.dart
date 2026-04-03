class ProposedShift {
  final int id;
  final String? name;
  final UserRequest? userRequest;
  final String? dateRequest;
  final ShiftTemplate? template;
  final ShiftTemplate? templateChange;
  final ShiftState? state;
  // final List<ShiftOptionModel>? shiftOptionModel;
  final dynamic reason;

  ProposedShift({
    required this.id,
    this.name,
    this.userRequest,
    this.dateRequest,
    this.template,
    this.templateChange,
    this.state,
    // this.shiftOptionModel,
    this.reason,
  });

  factory ProposedShift.fromJson(Map<String, dynamic> json) {
    return ProposedShift(
      id: json['id'] ?? 0,
      name: json['name'],
      userRequest: json['user_request'] != null
          ? UserRequest.fromJson(json['user_request'])
          : null,
      dateRequest: json['date_request'],
      template: json['template'] != null
          ? ShiftTemplate.fromJson(json['template'])
          : null,
      templateChange: json['template_change'] != null
          ? ShiftTemplate.fromJson(json['template_change'])
          : null,
      // shiftOptionModel: json['slot_change_id_result']
      //     .where((e) => e != null && e is Map<String, dynamic>)
      //     .map((e) => ShiftOptionModel.fromJson(e))
      //     .toList(),
      state: json['state'] != null ? ShiftState.fromJson(json['state']) : null,
      reason: json['reason'],
    );
  }
}

class ShiftOptionModel {
  final String key;
  final String value;

  ShiftOptionModel({required this.key, required this.value});

  factory ShiftOptionModel.fromJson(Map<String, dynamic> json) {
    return ShiftOptionModel(
      key: json['key'] as String,
      value: json['value'] as String,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'value': value,
    };
  }

  @override
  String toString() => 'ShiftOptionModel(key: $key, value: $value)';
}

class UserRequest {
  final int id;
  final String name;

  UserRequest({required this.id, required this.name});

  factory UserRequest.fromJson(Map<String, dynamic> json) {
    return UserRequest(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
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
      name: json['name'] ?? '',
    );
  }
}

class ShiftState {
  final String key;
  final String value;

  ShiftState({required this.key, required this.value});

  factory ShiftState.fromJson(Map<String, dynamic> json) {
    return ShiftState(
      key: json['key'] ?? '',
      value: json['value'] ?? '',
    );
  }
}
