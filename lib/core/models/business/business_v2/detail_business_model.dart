import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/business/business_v2/attachment_model.dart';
import 'package:base_getx/core/models/business/business_v2/employee_model.dart';

class LeaveDetailResponse {
  final int? count;
  final LeaveDetailData? data;

  LeaveDetailResponse({
    this.count,
    this.data,
  });

  factory LeaveDetailResponse.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LeaveDetailResponse();
    return LeaveDetailResponse(
      count: json['count'],
      data: LeaveDetailData.fromJson(json['data']),
    );
  }
}

class LeaveDetailData {
  final int? id;
  final String? name;
  final String? state;
  final String? reason;
  final String? dateFrom;
  final String? dateTo;
  final double? time;
  final String? timeDisplays;
  final double? numberOfDays;
  final IdNameModel? holidayStatus;
  final IdNameModel? businessTripType;
  final IdNameModel? location;
  final String? transport;
  final String? transportOther;
  final String? description;
  final String? locationPoint;
  final Employee? employee;
  final IdNameModel? department;
  final IdNameModel? company;
  final List<Approver>? approvers;
  final List<Attachment>? attachments;
  final List<Message>? messages;

  LeaveDetailData({
    this.id,
    this.name,
    this.state,
    this.reason,
    this.dateFrom,
    this.dateTo,
    this.time,
    this.timeDisplays,
    this.numberOfDays,
    this.holidayStatus,
    this.businessTripType,
    this.location,
    this.transport,
    this.transportOther,
    this.description,
    this.locationPoint,
    this.employee,
    this.department,
    this.company,
    this.approvers,
    this.attachments,
    this.messages,
  });
  BusinessType get type => switch (state) {
  // 'draft' => BusinessType.draft,
    'confirm' => BusinessType.confirm,
    'validate' => BusinessType.validate,
  // 'done' => BusinessType.done,
    'refuse' => BusinessType.refuse,
    'cancel' => BusinessType.cancel,
    _ => BusinessType.all
  };
  factory LeaveDetailData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LeaveDetailData();
    return LeaveDetailData(
      id: json['id'],
      name: json['name'],
      state: json['state'],
      reason: json['reason'],
      dateFrom: json['date_from'],
      dateTo: json['date_to'],
      time: (json['time'] as num?)?.toDouble(),
      timeDisplays: json['time_displays'],
      numberOfDays: (json['number_of_days'] as num?)?.toDouble(),
      holidayStatus: IdNameModel.fromJson(json['holiday_status_id']),
      businessTripType: IdNameModel.fromJson(json['business_trip_type_id']),
      location: IdNameModel.fromJson(json['location']),
      transport: json['transport'],
      transportOther: json['transport_other'],
      description: json['description'],
      locationPoint: json['location_point'],
      employee: Employee.fromJson(json['employee_id']),
      department: IdNameModel.fromJson(json['department_id']),
      company: IdNameModel.fromJson(json['company_id']),
      approvers: (json['approver_ids'] as List<dynamic>?)
          ?.map((e) => Approver.fromJson(e))
          .toList(),
      attachments: (json['attachment_ids'] as List?)
          ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
          .toList(),
      messages: (json['message_ids'] as List<dynamic>?)
          ?.map((e) => Message.fromJson(e))
          .toList(),
    );
  }
}

class IdNameModel {
  final dynamic id;
  final String? name;
  final String? loaiTinhCong;

  IdNameModel({
    this.id,
    this.name,
    this.loaiTinhCong,
  });

  factory IdNameModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return IdNameModel();
    return IdNameModel(
      id: json['id'],
      name: json['name'],
      loaiTinhCong: json['loai_tinh_cong'],
    );
  }
}

class Approver {
  final int? id;
  final IdNameModel? user;
  final IdNameModel? department;
  final IdNameModel? job;
  final String? state;
  final String? reason;
  final String? approvedDate;

  Approver({
    this.id,
    this.user,
    this.department,
    this.job,
    this.state,
    this.reason,
    this.approvedDate,
  });

  factory Approver.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Approver();
    return Approver(
      id: json['id'],
      user: IdNameModel.fromJson(json['user_id']),
      department: IdNameModel.fromJson(json['department_id']),
      job: IdNameModel.fromJson(json['job_id']),
      state: json['state'],
      reason: json['reason'],
      approvedDate: json['approved_date'],
    );
  }
}

class Message {
  final int? id;
  final String? avatar;
  final dynamic subject;
  final IdNameModel? author;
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
      id: json['id'],
      avatar: json['avatar'],
      subject: json['subject'],
      author: IdNameModel.fromJson(json['author_id']),
      date: json['date'],
      body: json['body'],
    );
  }
}
