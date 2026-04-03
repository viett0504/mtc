import 'package:base_getx/core/models/business/business_v2/department_model.dart';
import 'package:base_getx/core/models/business/business_v2/job_model.dart';
import 'package:base_getx/core/models/user/user.dart';

class Approver {
  final int id;
  final User? user;
  final Department? department;
  final Job? job;
  final String? state;
  final String? reason;
  final String? approvedDate;
  Approver({required this.id, this.user, this.department, this.job, this.state, this.reason, this.approvedDate});
  factory Approver.fromJson(Map<String, dynamic> json) => Approver(
    id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '') ?? 0,
    user: json['user_id'] != null ? User.fromJson(json['user_id']) : null,
    department: json['department_id'] != null ? Department.fromJson(json['department_id']) : null,
    job: json['job_id'] != null ? Job.fromJson(json['job_id']) : null,
    state: json['state']?.toString(),
    reason: json['reason']?.toString(),
    approvedDate: json['approved_date']?.toString(),
  );
}