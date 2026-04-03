import 'package:base_getx/core/models/payslip/payslip_detail/payslip_line.dart';

class PayslipDetail {
  final int id;
  final String name;
  final String dateFrom;
  final String dateTo;
  final double workedDays;
  final double workedHours;
  final double dutyWorkingDays;
  final double dutyWorkingHours;
  final List<PayslipLine> lineIds;

  PayslipDetail( {
    required this.id,
    required this.name,
    required this.dateFrom,
    required this.dateTo,
    required this.workedDays,
    required this.workedHours,
    required this.lineIds,
    required this.dutyWorkingDays, required this.dutyWorkingHours,
  });

  factory PayslipDetail.fromJson(Map<String, dynamic> json) {
    return PayslipDetail(
      id: json['id'],
      name: json['name'],
      dateFrom: json['date_from'],
      dateTo: json['date_to'],
      workedDays: json['worked_days'],
      workedHours: json['worked_hours'],
      dutyWorkingDays: json['duty_working_days'],
      dutyWorkingHours: json['duty_working_hours'],

      lineIds: (json['line_ids'] as List<dynamic>)
          .map((e) => PayslipLine.fromJson(e))
          .toList(),
    );
  }
}
