import 'package:json_annotation/json_annotation.dart';
part 'employee_profile_model.g.dart';


String? stringOrBoolFalseToNullableString(dynamic v) {
  if (v == null) return null;
  if (v is bool) return v == false ? null : v.toString(); // thường chỉ gặp false
  if (v is String) {
    final s = v.trim();
    if (s.isEmpty) return "--";
    if (s.toLowerCase() == 'false') return null;
    return s;
  }
  return v.toString();
}

dynamic nullableStringToJson(String? v) => v;

// EmployeeInfor
@JsonSerializable(createToJson: false)
class EmployeeInforResponse {
  EmployeeInforResponse({
    this.jsonrpc,
    this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final EmployeeInforResult result;

  factory EmployeeInforResponse.fromJson(Map<String, dynamic> json)
  => _$EmployeeInforResponseFromJson(json);
}

@JsonSerializable(createToJson: false)
class EmployeeInforResult {
  EmployeeInforResult({
    required this.success,
    required this.data,
  });

  final bool success;
  final EmployeeInfor data;

  factory EmployeeInforResult.fromJson(Map<String, dynamic> json)
  => _$EmployeeInforResultFromJson(json);
}

String? _image1920FromJson(dynamic v) {
  if (v == null) return null;
  if (v is bool) return null;
  if (v is String && v.isNotEmpty) return v;
  return null;
}

@JsonSerializable(createToJson: false)
class EmployeeInfor {
  EmployeeInfor({
    required this.id,
    required this.image1920,
    required this.code,
    required this.name,
    required this.jobName,
    required this.workEmail,
    required this.mobilePhone,
  });

  final int? id;

  @JsonKey(name: 'image_1920', fromJson: _image1920FromJson)  final String? image1920;
  final String? code;
  final String? name;

  @JsonKey(name: 'job_name')
  final String? jobName;

  @JsonKey(name: 'work_email')
  final String? workEmail;

  @JsonKey(name: 'mobile_phone')
  final String? mobilePhone;

  factory EmployeeInfor.fromJson(Map<String, dynamic> json) => _$EmployeeInforFromJson(json);

}

//EmployeeReport

@JsonSerializable(createToJson: false)
class EmployeeReport {
  EmployeeReport({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final ReportResult? result;

  factory EmployeeReport.fromJson(Map<String, dynamic> json) => _$EmployeeReportFromJson(json);

}

@JsonSerializable(createToJson: false)
class ReportResult {
  ReportResult({
    required this.success,
    required this.data,
  });

  final bool? success;
  final ReportData? data;

  factory ReportResult.fromJson(Map<String, dynamic> json) => _$ReportResultFromJson(json);

}

@JsonSerializable(createToJson: false)
class ReportData {
  ReportData({
    required this.employeeName,
    required this.companyName,
    required this.khoiName,
    required this.phongName,
    required this.jobName,
    required this.degree,
    required this.parentPublicName,
    required this.corpJoiningDate,
    required this.contractType,
    required this.contractDateStart,
    required this.contractDateEnd,
    required this.totalLeaveUsed,
    required this.disciplines,
    required this.rewards,
    required this.wage,
    required this.ytclWage,
    required this.totalAllowances,
    required this.officialGrossSalary,
    required this.overallResult, this.totalNetSalary,
  });

  @JsonKey(name: 'employee_name')
  final String? employeeName;

  @JsonKey(name: 'company_name')
  final String? companyName;

  @JsonKey(name: 'khoi_name')
  final String? khoiName;

  @JsonKey(name: 'phong_name')
  final String? phongName;

  @JsonKey(name: 'job_name')
  final String? jobName;
  final String? degree;

  @JsonKey(name: 'parent_public_name')
  final String? parentPublicName;

  @JsonKey(name: 'total_net_salary')
  final double? totalNetSalary;

  @JsonKey(name: 'corp_joining_date')
  final String? corpJoiningDate;

  @JsonKey(name: 'contract_type')
  final String? contractType;

  @JsonKey(name: 'contract_date_start',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? contractDateStart;

  @JsonKey(
    name: 'contract_date_end',
    fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,
  )
  final String? contractDateEnd;

  @JsonKey(name: 'total_leave_used')
  final int? totalLeaveUsed;
  final List<Discipline>? disciplines;
  final List<Reward>? rewards;
  final int? wage;
  @JsonKey(name: 'ytcl_wage')
  final int? ytclWage;

  @JsonKey(name: 'total_allowances')
  final int? totalAllowances;

  @JsonKey(name: 'official_gross_salary')
  final int? officialGrossSalary;

  @JsonKey(name: 'overall_result')
  final String? overallResult;

  factory ReportData.fromJson(Map<String, dynamic> json) => _$ReportDataFromJson(json);

}

@JsonSerializable(createToJson: false)
class Discipline {
  Discipline({
    required this.id,
    required this.violationDate,
    required this.decisionDate,
    required this.group,
    required this.line,
    required this.method,
    required this.penaltyAmount,
    required this.rewardDeductionPercent,
    required this.rewardDeductionMonths,
    required this.compensationAmount,
    required this.notes,
  });

  final int? id;

  @JsonKey(name: 'violation_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? violationDate;

  @JsonKey(name: 'decision_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? decisionDate;
  final Group? group;
  final Group? line;

  final String? method;

  @JsonKey(name: 'penalty_amount')
  final int? penaltyAmount;

  @JsonKey(name: 'reward_deduction_percent')
  final int? rewardDeductionPercent;

  @JsonKey(name: 'reward_deduction_months')
  final int? rewardDeductionMonths;

  @JsonKey(name: 'compensation_amount')
  final int? compensationAmount;
  final String? notes;

  factory Discipline.fromJson(Map<String, dynamic> json) => _$DisciplineFromJson(json);

}

@JsonSerializable(createToJson: false)
class Group {
  Group({
    required this.id,
    required this.name,
  });

  final int? id;
  final String? name;

  factory Group.fromJson(Map<String, dynamic> json) => _$GroupFromJson(json);

}

@JsonSerializable(createToJson: false)
class Reward {
  Reward({
    required this.id,
    required this.rewardDate,
    required this.decisionDate,
    required this.group,
    required this.description,
    required this.method,
    required this.amount,
    required this.notes,
  });

  final int? id;

  @JsonKey(name: 'reward_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? rewardDate;

  @JsonKey(name: 'decision_date',fromJson: stringOrBoolFalseToNullableString,
    toJson: nullableStringToJson,)
  final String? decisionDate;
  final Group? group;
  final String? description;
  final String? method;
  final int? amount;
  final String? notes;

  factory Reward.fromJson(Map<String, dynamic> json) => _$RewardFromJson(json);
}



