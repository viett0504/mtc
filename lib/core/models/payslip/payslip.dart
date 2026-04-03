import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:json_annotation/json_annotation.dart';

part 'payslip.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Payslip {
  final int id;
  final IdName employeeId;
  final String name;
  final String number;
  final String dateFrom;
  final String dateTo;

  Payslip({
    this.id = 0,
    this.employeeId = const IdName(),
    this.name = '',
    this.number = '',
    this.dateFrom = '',
    this.dateTo = '',
  });

  factory Payslip.fromJson(Map<String, dynamic> json) => _$PayslipFromJson(json);
  Map<String, dynamic> toJson() => _$PayslipToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class DailyWage {
  // ====== Thông tin kỳ lương ======
  final String dateFrom; // Ngày bắt đầu kỳ lương
  final String dateTo; // Ngày kết thúc kỳ lương
  final String date; // Ngày hiện tại (tính lương đến thời điểm này)

  // ====== Thông tin lương hợp đồng ======
  final double wage; // Lương tổng (theo hợp đồng)
  final double ytcl; // Khoản bảo hiểm (YTCL - y tế, xã hội, công đoàn...)

  // ====== Lịch làm việc và chấm công ======
  final double calendarWorkingDays; // Số ngày làm việc theo lịch
  final double dutyWorkingDays; // Số ngày phải làm theo quy định
  final double dutyWorkingHours; // Số giờ phải làm theo quy định
  final double workedDays; // Số ngày thực tế đã làm
  final double workedHours; // Số giờ thực tế đã làm

  // ====== Lương thực tế tính đến hiện tại ======
  final double currentWage; // Tổng lương tạm tính đến thời điểm hiện tại
  final double currentBasicWage; // Lương cơ bản tạm tính
  final double currentYtclWage; // Lương YTCL (bảo hiểm) tạm tính
  final double currentAllowance; // Tổng phụ cấp tạm tính
  final double currentOtWage; // Lương tăng ca tạm tính

  // ====== Các khoản thưởng và khấu trừ ======
  final double totalBonus; // Tổng tiền thưởng
  final double totalDeduction; // Tổng tiền phạt / khoản khấu trừ

  // ====== Nghỉ phép, nghỉ bù, tăng ca ======
  final double totalLeaveDays; // Tổng số ngày nghỉ phép
  final double totalCompensatoryDays; // Tổng số ngày nghỉ bù
  final double totalOtDays; // Tổng số ngày tăng ca
  final double totalOtHours; // Tổng số giờ tăng ca

  final double currentNightWage;

  const DailyWage({
    this.dateFrom = '',
    this.dateTo = '',
    this.date = '',
    this.wage = 0,
    this.ytcl = 0,
    this.calendarWorkingDays = 0,
    this.dutyWorkingDays = 0,
    this.dutyWorkingHours = 0,
    this.workedDays = 0,
    this.workedHours = 0,
    this.currentWage = 0,
    this.currentBasicWage = 0,
    this.currentYtclWage = 0,
    this.currentAllowance = 0,
    this.currentOtWage = 0,
    this.totalBonus = 0,
    this.totalDeduction = 0,
    this.totalLeaveDays = 0,
    this.totalCompensatoryDays = 0,
    this.totalOtDays = 0,
    this.totalOtHours = 0,
    this.currentNightWage = 0,
  });

  factory DailyWage.fromJson(Map<String, dynamic> json) {
    return DailyWage(
      dateFrom: json['date_from'] ?? '',
      dateTo: json['date_to'] ?? '',
      date: json['date'] ?? '',
      wage: (json['wage'] ?? 0).toDouble(),
      ytcl: (json['ytcl'] ?? 0).toDouble(),
      calendarWorkingDays: (json['calendar_working_days'] ?? 0).toDouble(),
      dutyWorkingDays: (json['duty_working_days'] ?? 0).toDouble(),
      dutyWorkingHours: (json['duty_working_hours'] ?? 0).toDouble(),
      workedDays: (json['worked_days'] ?? 0).toDouble(),
      workedHours: (json['worked_hours'] ?? 0).toDouble(),
      currentWage: (json['current_wage'] ?? 0).toDouble(),
      currentBasicWage: (json['current_basic_wage'] ?? 0).toDouble(),
      currentYtclWage: (json['current_ytcl_wage'] ?? 0).toDouble(),
      currentAllowance: (json['current_allowance'] ?? 0).toDouble(),
      currentOtWage: (json['current_ot_wage'] ?? 0).toDouble(),
      totalBonus: (json['total_bonus'] ?? 0).toDouble(),
      totalDeduction: (json['total_deduction'] ?? 0).toDouble(),
      totalLeaveDays: (json['total_leave_days'] ?? 0).toDouble(),
      totalCompensatoryDays: (json['total_compensatory_days'] ?? 0).toDouble(),
      totalOtDays: (json['total_ot_days'] ?? 0).toDouble(),
      totalOtHours: (json['total_ot_hours'] ?? 0).toDouble(),
      currentNightWage: (json['current_night_wage'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        "date_from": dateFrom,
        "date_to": dateTo,
        "date": date,
        "wage": wage,
        "ytcl": ytcl,
        "calendar_working_days": calendarWorkingDays,
        "duty_working_days": dutyWorkingDays,
        "duty_working_hours": dutyWorkingHours,
        "worked_days": workedDays,
        "worked_hours": workedHours,
        "current_wage": currentWage,
        "current_basic_wage": currentBasicWage,
        "current_ytcl_wage": currentYtclWage,
        "current_allowance": currentAllowance,
        "current_ot_wage": currentOtWage,
        "total_bonus": totalBonus,
        "total_deduction": totalDeduction,
        "total_leave_days": totalLeaveDays,
        "total_compensatory_days": totalCompensatoryDays,
        "total_ot_days": totalOtDays,
        "total_ot_hours": totalOtHours,
        "current_night_wage": currentNightWage,
      };
}
