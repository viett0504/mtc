import 'dart:convert';

class NotificationModel {
  final int? id;
  final String? name;
  final String? message;
  final String? sendDate;
  final NotificationDataModel? data;
  final String? state;

  NotificationModel({
    this.id,
    this.name,
    this.message,
    this.sendDate,
    this.data,
    this.state,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    NotificationDataModel? parsedData;

    try {
      final rawData = json['data'];
      if (rawData is String && rawData.trim().startsWith('{')) {
        final Map<String, dynamic> dataJson = jsonDecode(rawData);
        parsedData = NotificationDataModel.fromJson(dataJson);
      }
    } catch (_) {
      parsedData = null;
    }

    return NotificationModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString(),
      message: json['message']?.toString(),
      sendDate: json['send_date']?.toString(),
      data: parsedData,
      state: json['state']?.toString(),
    );
  }
}

class NotificationDataModel {
  final String? type;
  final int? id;
  final int? leaveId;
  final int? systemRegistryId;
  final int? recordId;
  final int? approvalId;
  final String? state;
  final String? role;

  NotificationDataModel(
      {this.type, this.leaveId, this.state, this.recordId,this.approvalId, this.role,this.id, this.systemRegistryId});

  factory NotificationDataModel.fromJson(Map<String, dynamic> json) {
    return NotificationDataModel(
      id: json['id']??0,
      type: json['type']?.toString(),
      leaveId: json['leave_id'] is int
          ? json['leave_id']
          : int.tryParse(json['leave_id']?.toString() ?? ''),
      recordId: json['record_id'] is int
          ? json['record_id']
          : int.tryParse(json['record_id']?.toString() ?? ''),
      approvalId: json['approval_id'] is int
          ? json['approval_id']
          : int.tryParse(json['approval_id']?.toString() ?? ''),
      systemRegistryId: json['system_registry_id'] is int
          ? json['system_registry_id']
          : int.tryParse(json['system_registry_id']?.toString() ?? ''),

      state: json['state']?.toString(),
      role: json['role']?.toString() ?? '',
    );
  }
}
