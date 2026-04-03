import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/business/business_v2/attachment_model.dart';
import 'package:base_getx/core/models/business/business_v2/business_trip_type.dart';
import 'package:base_getx/core/models/business/business_v2/company_model.dart';
import 'package:base_getx/core/models/business/business_v2/department_model.dart';
import 'package:base_getx/core/models/business/business_v2/detail_business_model.dart';
import 'package:base_getx/core/models/business/business_v2/employee_model.dart';
import 'package:base_getx/core/models/business/business_v2/holiday_status_model.dart';
import 'package:base_getx/core/models/business/business_v2/location_model.dart';
class BusinessModel {
  final int id;
  final String? name;
  final String state;
  final String? reason;
  final String? dateFrom;
  final String? dateTo;
  final double? time;
  final String? timeDisplays;
  final double? numberOfDays;
  final HolidayStatus? holidayStatus;
  final BusinessTripType? businessTripType;
  final LocationModel? location;
  final String? locationPoint;
  final String? transport;
  final String? transportOther;
  final String? description;
  final Employee? employee;
  final Department? department;
  final Company? company;
  final List<Approver>? approvers;
  final List<Attachment>? attachmentIds; // Nếu có model riêng thì custom lại

  BusinessModel({
    required this.id,
    this.name,
    required this.state,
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
    this.employee,
    this.department,
    this.company,
    this.approvers,
    this.attachmentIds,
    this.locationPoint
  });

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString(),
      state: json['state']?.toString() ?? '',
      reason: json['reason']?.toString(),
      dateFrom: json['date_from']?.toString(),
      dateTo: json['date_to']?.toString(),
      time: (json['time'] is num)
          ? (json['time'] as num).toDouble()
          : double.tryParse(json['time']?.toString() ?? ''),
      timeDisplays: json['time_displays']?.toString(),
      numberOfDays: (json['number_of_days'] is num)
          ? (json['number_of_days'] as num).toDouble()
          : double.tryParse(json['number_of_days']?.toString() ?? ''),
      holidayStatus: json['holiday_status_id'] != null
          ? HolidayStatus.fromJson(json['holiday_status_id'])
          : null,
      businessTripType: json['business_trip_type_id'] != null
          ? BusinessTripType.fromJson(json['business_trip_type_id'])
          : null,
      location: json['location'] != null
          ? LocationModel.fromJson(json['location'])
          : null,
      locationPoint: json['location_point']?.toString(),
      transport: json['transport']?.toString(),
      transportOther: json['transport_other']?.toString(),
      description: json['description']?.toString(),
      employee: json['employee_id'] != null
          ? Employee.fromJson(json['employee_id'])
          : null,
      department: json['department_id'] != null
          ? Department.fromJson(json['department_id'])
          : null,
      company: json['company_id'] != null
          ? Company.fromJson(json['company_id'])
          : null,
      approvers: (json['approver_ids'] as List?)
          ?.map((e) => Approver.fromJson(e as Map<String, dynamic>))
          .toList(),
      attachmentIds: (json['attachment_ids'] as List?)
          ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
          .toList(),

    );
  }

  BusinessType get type => switch (state) {
    // 'draft' => BusinessType.draft,
    'confirm' => BusinessType.confirm,
    'validate' => BusinessType.validate,
    // 'done' => BusinessType.done,
    'refuse' => BusinessType.refuse,
    'cancel' => BusinessType.cancel,
    _ => BusinessType.all
  };

// ...toJson tương tự nếu cần
}



// enum BusinessType {
//   all('Tất cả', 'all'),
//   draft('Dự Thảo', 'draft'),
//   confirm('Chờ duyệt', 'confirm'),
//   validate('Được phê duyệt', 'validate'),
//   done('Hoàn thành', 'done'),
//   refuse('Bị từ chối', 'refuse'),
//   cancel('Đã huỷ', 'cancel');
//
//   final String title;
//   final String key;
//   const BusinessType(this.title, this.key);
// }
//
// enum BusinessManagerType {
//   all('Tất cả', 'all'),
//   draft('Dự Thảo', 'draft'),
//   pending('Chờ duyệt', 'pending'),
//   approved('Được phê duyệt', 'approved'),
//   refused('Bị từ chối', 'refused');
//
//   final String title;
//   final String key;
//   const BusinessManagerType(this.title, this.key);
// }