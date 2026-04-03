class ApproverModel {
  int? id;
  String? name;
  String? state;
  String? reason;
  String? dateFrom;
  String? dateTo;
  String? timeDisplays;
  String? durationDisplay;
  HolidayStatusId? holidayStatusId;
  List<ApproverIds>? approverIds;

  ApproverModel({
    this.id,
    this.name,
    this.state,
    this.reason,
    this.dateFrom,
    this.dateTo,
    this.timeDisplays,
    this.durationDisplay,
    this.holidayStatusId,
    this.approverIds,
  });

  ApproverModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    state = json['state'];
    reason = json['reason'];
    dateFrom = json['date_from'];
    dateTo = json['date_to'];
    timeDisplays = json['time_displays'];
    durationDisplay = json['duration_display'];
    holidayStatusId = json['holiday_status_id'] != null
        ? HolidayStatusId.fromJson(json['holiday_status_id'])
        : null;
    if (json['approver_ids'] != null) {
      approverIds = (json['approver_ids'] as List)
          .map((v) => ApproverIds.fromJson(v))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['state'] = state;
    data['reason'] = reason;
    data['date_from'] = dateFrom;
    data['date_to'] = dateTo;
    data['time_displays'] = timeDisplays;
    data['duration_display'] = durationDisplay;
    if (holidayStatusId != null) {
      data['holiday_status_id'] = holidayStatusId!.toJson();
    }
    if (approverIds != null) {
      data['approver_ids'] = approverIds!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class HolidayStatusId {
  int? id;
  String? name;

  HolidayStatusId({this.id, this.name});

  HolidayStatusId.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}

class ApproverIds {
  int? id;
  HolidayStatusId? userId;
  HolidayStatusId? configId;
  String? state;
  String? reason;
  List<UserId>? userIds;

  ApproverIds({
    this.id,
    this.userId,
    this.configId,
    this.state,
    this.reason,
    this.userIds,
  });

  ApproverIds.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'] != null
        ? HolidayStatusId.fromJson(json['user_id'])
        : null;
    configId = json['config_id'] != null
        ? HolidayStatusId.fromJson(json['config_id'])
        : null;
    state = json['state'];
    reason = json['reason'];
    if (json['user_ids'] != null) {
      userIds =
          (json['user_ids'] as List).map((v) => UserId.fromJson(v)).toList();
    }
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    if (userId != null) {
      data['user_id'] = userId!.toJson();
    }
    if (configId != null) {
      data['config_id'] = configId!.toJson();
    }
    data['state'] = state;
    data['reason'] = reason;
    if (userIds != null) {
      data['user_ids'] = userIds!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UserId {
  int? id;
  String? name;

  UserId({this.id, this.name});

  // Vì dữ liệu JSON user_ids là kiểu: [id, name]
  UserId.fromJson(List<dynamic> json) {
    id = json[0];
    name = json[1];
  }

  List<dynamic> toJson() {
    return [id, name];
  }
}
