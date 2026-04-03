import 'package:base_getx/core/models/employee_profile/assessment_model.dart';
import 'package:base_getx/core/models/employee_profile/discipline_model.dart';
import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/extract_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/reward_model.dart';
import 'package:base_getx/core/models/employee_profile/work_history_model.dart';
import 'package:base_getx/core/models/payslip/payslip.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';

class FieldMocks {
  late final EmployeeProfileController controller;
  static final _moneyFmt = NumberFormat('#,##0', 'vi_VN');

  static String money(dynamic v) {
    if (v == null || v == false) return '--';
    final num? n = v is num ? v : num.tryParse(v.toString());
    if (n == null) return '--';
    return "${_moneyFmt.format(n)} đ";
  }

  static String number(dynamic input, {String fallback = '--'}) {
    if (input == null) return fallback;

    if (input is String) {
      final s = input.trim();
      return s.isEmpty ? fallback : s;
    }

    if (input is num) {
      if (input.isNaN || input.isInfinite) return fallback;

      final s = input.toStringAsFixed(1);
      return s.replaceAll('.', ',');
    }

    return input.toString();
  }

  static String fmtDate(String? s) {
    if (s == null || s.trim().isEmpty) return "--";

    final raw = s.trim();

    if (RegExp(r'^\d{8}$').hasMatch(raw)) {
      final y = raw.substring(0, 4);
      final m = raw.substring(4, 6);
      final d = raw.substring(6, 8);
      return '$d/$m/$y';
    }

    final part = raw.split('T').first;
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(part);
    if (m != null) {
      final y = m.group(1)!;
      final mm = m.group(2)!;
      final d = m.group(3)!;
      return '$d-$mm-$y';
    }

    return raw;
  }


  static String rewardMethod(String? code) {
    switch ((code ?? '').toLowerCase().trim()) {
      case 'honor':
        return 'Vinh danh';
      case 'cash':
        return 'Thưởng tiền';
      case 'bank_transfer':
        return 'Chuyển khoản';
      case 'certificate':
        return 'Giấy khen';
      default:
        return code?.isNotEmpty == true ? code! : '--'; // fallback
    }
  }
  static String gender(String? gender) {
    switch ((gender ?? '').toLowerCase().trim()) {
      case 'male':
        return 'Nam';
      case 'female':
        return 'Nữ';
      case 'other':
        return 'Khác';
      default:
        return gender?.isNotEmpty == true ? gender! : '--'; // fallback
    }
  }
  static String marital(String? marry) {
    switch ((marry ?? '').toLowerCase().trim()) {
      case 'single':
        return 'Độc thân';
      case 'married':
        return 'Đã kết hôn';
      case 'cohabitant':
        return 'Sống chung có hợp pháp';
      case 'widower':
        return 'Góa phụ';
      case 'divorced':
        return 'Ly hôn';
      default:
        return marry?.isNotEmpty == true ? marry! : '--'; // fallback
    }
  }

  static String state(String? state) {
    switch ((state ?? '').toLowerCase().trim()) {
      case 'preparing_resignation':
        return 'Chuẩn bị nghỉ việc';
      case 'retired':
        return 'Đã nghỉ việc';
      case 'maternity_leave':
        return 'Nghỉ thai sản';
      case 'convalescence_leave':
        return 'Nghỉ dưỡng sức';
      case 'unpaid_leave':
        return 'Nghỉ không lương';
      default:
        return state?.isNotEmpty == true ? state! : '--'; // fallback
    }
  }

  static final _dateFormat = DateFormat('dd/MM/yyyy');
  static String date(DateTime? d) => d == null ? '--' : _dateFormat.format(d);

  static List<Map<String, String>> work(ReportData? r) => [
    {"key": "Tên công ty", "value":r?.companyName ?? "--"},
    {"key": "Ban/Chuỗi/Khối", "value":r?.khoiName ?? "--"},
    {"key": "Phòng/Vùng/Miền", "value":r?.phongName ?? "--"},
    {"key": "Trình độ học vấn", "value":r?.degree ?? "--"},
    {"key": "Quản lý trực tiếp", "value":r?.parentPublicName ?? "--"},
    {"key": "Ngày bắt đầu làm việc tại công ty", "value":r?.corpJoiningDate ?? "--"},
    {"key": "Loại hợp đồng hiện tại", "value":r?.contractType ?? "--"},
    {"key": "Thời hạn hợp đồng hiện tại", "value":"${r?.contractDateStart} / ${r?.contractDateEnd}"},
    {"key": "Tổng thời gian nghỉ phép trong năm hiện tại", "value": r?.totalLeaveUsed == null ? "--" : "${r!.totalLeaveUsed}",}
  ];
  static List<Map<String, String>> salary(ReportData? r) =>
      [
          {"key": "Lương cơ bản", "value": money(r?.wage)},
          {"key": "Lương thưởng YTCLCV", "value": money(r?.ytclWage)},
          {"key": "Phụ cấp", "value": money(r?.totalAllowances)},
          {"key": "Tổng thu nhập trung bình tháng", "value": money(r?.officialGrossSalary)},
          {"key": "Tổng thu nhập từ đầu năm đến hiện tại", "value": money(r?.totalNetSalary)},
      ];

  static List<Map<String, String>> conclusion(ReportData? r) => [
    {"key": "", "value":r?.overallResult ?? "--"},
  ];
  static final List<Map<String, String>> report = [
    {"key": "Người lập báo cáo", "value": "--"},
  ];

  static List<Map<String, String>> workEfficiencyDetail(AssessmentDetailData? r) {
    debugPrint('[FieldMocks.workEfficiencyDetail] rNull=${r == null} '
        'period=${r?.periodName} eval=${r?.evaluationDate} '
        'evaluator=${r?.evaluatorName} total=${r?.totalScore} rating=${r?.finalRating}');

    final data = [
      {"key": "Kỳ đánh giá", "value": r?.periodName ?? "--"},
      {"key": "Thời gian đánh giá", "value": r?.evaluationDate ?? "--"},
      {"key": "Người đánh giá", "value": r?.evaluatorName ?? "--"},
      {"key": "Tổng điểm đánh giá", "value": r?.totalScore == null ? "--" : "${r?.totalScore}"},
      {"key": "Xếp loại", "value": r?.finalRating ?? "--"},
      {"key": "Kết quả đánh giá chung", "value": r?.overallComment ?? "--"},
      {"key": "Người duyệt", "value": r?.approverName ?? "--"},
      {"key": "Ghi chú", "value": r?.notes ?? "--"},
    ];

    debugPrint('[FieldMocks.workEfficiencyDetail] rows=${data.length} '
        'first=${data.first['key']}:${data.first['value']}');

    return data;
  }

  static List<Map<String, String>> reward(RewardDetailData? r) => [
    {"key": "Nhóm Thưởng", "value":r?.rewardGroup ?? "--"},
    {"key": "Nội dung khen thưởng", "value":r?.rewardDescription ?? "--"},
    {"key": "Hình thức khen thưởng", "value": rewardMethod(r?.rewardMethod)},
    {"key": "Giá trị thưởng", "value":money(r?.rewardAmount)},
    {"key": "Ngày quyết định", "value":r?.rewardDate ?? "--"},
    {"key": "Ban xử lý", "value": r?.disciplinaryCommittee ?? "--"},
    {"key": "Người duyệt", "value":r?.approver ?? "--"},
    {"key": "Ghi chú", "value":r?.notes ?? "--"},
  ];
  static  List<Map<String, String>> discipline(DisciplineDetailData? r) => [
    {"key": "Nhóm lỗi", "value":r?.violationGroup ?? "--"},
    {"key": "Nội dung vi phạm", "value":r?.violationContent ?? "--"},
    {"key": "Hình thức xử lý", "value":r?.actionOptionId ?? "--"},
    {"key": "Số tiền trừ kỉ luật", "value":money(r?.penaltyAmount)},
    {"key": "% trừ thưởng tháng", "value":number(r?.rewardDeductionPercent)},
    {"key": "Số tháng trừ thưởng", "value":r?.rewardDeductionMonths.toString() ?? "--"},
    {"key": "Ngày quyết định", "value":r?.decisionDate ?? "--"},
    {"key": "Ban xử lý", "value":r?.disciplinaryCommittee ?? "--"},
    {"key": "Người duyệt", "value":r?.approver ?? "--"},
    {"key": "Ghi chú", "value":r?.notes ?? "--"},
  ];

  static List<Map<String, String>> workHistory(WorkHistoryDatum? w) =>
      [
        {"key": "Ban/Chuỗi/Khối", "value": w?.khoiName ?? "--"},
        {"key": "Phòng/Vùng/Miền", "value": w?.phongName ?? "--"},
        {"key": "Vị trí làm việc", "value": w?.jobName ?? "--"},
        {"key": "Ngày bắt đầu làm việc", "value": w?.startDate ?? "--"},
        {"key": "Ngày kết thúc làm việc", "value": w?.transferDate ?? "--"},
        {"key": "Mức lương", "value": money(w?.officialGrossSalary)},
        {"key": "Phụ cấp", "value": money(w?.totalAllowances)},
        {"key": "Tình trạng Nhân viên", "value": state(w?.state)},
      ];

  static List<Map<String, String>> extract(ExtractProfileDatum? e) => [
    {"key": "Tên công ty", "value":e?.companyName ?? "--"},
    {"key": "Ban/Chuỗi/Khối", "value":e?.khoiName ?? "--"},
    {"key": "Phòng/Vùng/Miền", "value":e?.phongName ?? "--"},
    {"key": "Quản lý trực tiếp", "value":e?.parentPublicName ?? "--"},
    {"key": "Tình trạng nhân viên", "value":e?.stateName ?? "--"},
    {"key": "Giới tính", "value":gender(e?.genderName) ?? "--"},
    {"key": "Ngày sinh", "value":e?.birthday ?? "--"},
    {"key": "Tình trạng hôn nhân", "value":marital(e?.maritalName) ?? "--"},
    {"key": "Địa chỉ thường trú", "value":e?.regularAddress ?? "--"},
    {"key": "Địa chỉ hiện tại", "value":e?.currentAddress ?? "--"},
    {"key": "Số CCCD/CMND", "value":e?.identificationId ?? "--"},
    {"key": "Nơi cấp", "value":e?.placeIdentification ?? "--"},
    {"key": "Trình độ học vấn", "value":e?.degree ?? "--"},
    {"key": "Trường", "value":e?.studySchool ?? "--"},
    {"key": "Chuyên ngành", "value":e?.studyField ?? "--"},
    {"key": "Thời gian hợp đồng", "value":"${e?.contractDateStart} / ${e?.contractDateEnd}"},
    {"key": "Tổng thời gian làm việc", "value":e?.seniorityChar ?? "--"},
    {"key": "QT trước khi vào công ty", "value":e?.historyBefore ?? "--"},
  ];

  static  List<Map<String, String>> dailySalaryCycle(DailyWage? d) => [
    {"key": "Từ ngày", "value":fmtDate(d?.dateFrom)},
    {"key": "Đến ngày", "value":fmtDate(d?.dateTo)},
  ];

  static List<Map<String, String>> dailySalaryIncome(DailyWage? d) => [
    {"key": "Lương cơ bản", "value": money(d?.wage)},
    {"key": "Thưởng YTCLCV", "value": money(d?.ytcl)},
    {"key": "Công chuẩn", "value":number(d?.dutyWorkingDays) },
    {"key": "Chi tiết ngày công tính đến ngày", "value":fmtDate(d?.date)},
    {"key": "Tổng tiền công tạm tính", "value": money(d?.currentWage)},
    {"key": "Lương cơ bản tạm tính", "value": money(d?.currentBasicWage)},
    {"key": "Thưởng YTCLCV tạm tính", "value": money(d?.currentYtclWage)},
    {"key": "Lương ca đêm tạm tính", "value": money(d?.currentNightWage)},
    {"key": "Tăng ca tạm tính", "value": money(d?.currentOtWage)},
    {"key": "Tổng phụ cấp tạm tính", "value": money(d?.currentAllowance)},
    {"key": "Khoản thưởng tạm tính", "value": money(d?.totalBonus)},
    {"key": "Khoản phạt tạm tính", "value": money(d?.totalDeduction)},
  ];

  static  List<Map<String, String>> dailySalaryWorkDays(DailyWage? d) => [
    {"key": "Số ngày đã làm việc", "value": "${number(d?.workedDays)}/${number(d?.dutyWorkingDays)}"},
    {"key": "Số giờ đã làm việc", "value": number(d?.workedHours)},
    {"key": "Ngày phép", "value": number(d?.totalLeaveDays)},
    {"key": "Ngày bù", "value": number(d?.totalCompensatoryDays)},
    {"key": "Tăng ca", "value": number(d?.totalOtDays)},
  ];

}
