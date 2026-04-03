import 'package:json_annotation/json_annotation.dart';

part 'leave_balance_model.g.dart';

@JsonSerializable(createToJson: false)
class LeaveBalanceModel {
  LeaveBalanceModel({
    required this.jsonrpc,
    required this.id,
    required this.result,
  });

  final String? jsonrpc;
  final dynamic id;
  final Result? result;

  factory LeaveBalanceModel.fromJson(Map<String, dynamic> json) => _$LeaveBalanceModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class Result {
  Result({
    required this.status,
    required this.employeeId,
    required this.leaveBalance,
  });

  final String? status;

  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'leave_balance')
  final LeaveBalance? leaveBalance;

  factory Result.fromJson(Map<String, dynamic> json) => _$ResultFromJson(json);
}

@JsonSerializable(createToJson: false)
class LeaveBalance {
  LeaveBalance({
    required this.sumAllocationLastYear,
    required this.sumAllocation,
    required this.sumLeave,
    required this.currentExist,
    required this.sumPriorCompensationLastYear,
    required this.totalCompensationDays,
    required this.usedCompensationDays,
    required this.remainingCompensationDays,
  });

  @JsonKey(name: 'sum_allocation_last_year')
  final double? sumAllocationLastYear;

  @JsonKey(name: 'sum_allocation')
  final double? sumAllocation;

  @JsonKey(name: 'sum_leave')
  final double? sumLeave;

  @JsonKey(name: 'current_exist')
  final double? currentExist;

  @JsonKey(name: 'sum_prior_compensation_last_year')
  final double? sumPriorCompensationLastYear;

  @JsonKey(name: 'total_compensation_days')
  final double? totalCompensationDays;

  @JsonKey(name: 'used_compensation_days')
  final double? usedCompensationDays;

  @JsonKey(name: 'remaining_compensation_days')
  final double? remainingCompensationDays;

  factory LeaveBalance.fromJson(Map<String, dynamic> json) => _$LeaveBalanceFromJson(json);
}
