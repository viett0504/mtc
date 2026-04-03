import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:json_annotation/json_annotation.dart';

part 'overtime.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class OTCreate {
  final String deadline;
  final String title;
  final String description;
  final int employeeId;
  final int currencyId;
  final List<List<dynamic>> overtimePlanIds;
  final List<List<dynamic>> requestApprovalUserLineIds;

  OTCreate({
    this.deadline = '',
    this.title = '',
    this.description = '',
    this.employeeId = 0,
    this.currencyId = 0,
    required this.overtimePlanIds,
    required this.requestApprovalUserLineIds,
  });

  factory OTCreate.fromJson(Map<String, dynamic> json) => _$OTCreateFromJson(json);

  Map<String, dynamic> toJson() => _$OTCreateToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class OverTime {
  final int id;
  final String title;
  final String state;
  final String date;
  final int timeStart;
  final int timeEnd;
  final double plannedHours;
  final double actualHours;
  final IdName employeeId;
  final IdName approvalId;
  final List<OvertimePlanId>? overtimePlanIds;

  OverTime({
    this.id = -1,
    this.title = '',
    this.state = '',
    this.date = '',
    this.timeStart = 0,
    this.timeEnd = 0,
    this.plannedHours = 0,
    this.actualHours = 0,
    this.overtimePlanIds,
    this.employeeId = const IdName.none(),
    this.approvalId = const IdName.none(),
  });

  OTStatus get otStatus => switch (state) {
        // 'draft' => OTStatus.draft,
        'confirm' => OTStatus.confirm,
        'validate' => OTStatus.validate,
        'done' => OTStatus.done,
        'refuse' => OTStatus.refuse,
        'cancel' => OTStatus.cancel,
        _ => OTStatus.all
      };

  factory OverTime.fromJson(Map<String, dynamic> json) => _$OverTimeFromJson(json);

  Map<String, dynamic> toJson() => _$OverTimeToJson(this);
}

enum OTStatus {
  all('Tất cả', 'all', ['all']),
  confirm('Chờ duyệt', 'confirm', ['confirm']),
  validate('Được phê duyệt', 'validate', ['validate', 'validated']),
  done('Hoàn thành', 'done', ['done']),
  refuse('Bị từ chối', 'refused', ['refuse', 'refused']),
  cancel('Đã huỷ', 'cancel', ['cancel', 'cancelled']);

  final String title;
  final String key;
  final List<String> aliases;

  const OTStatus(this.title, this.key, this.aliases);

  static OTStatus fromString(String? input) {
    return OTStatus.values.firstWhere(
      (e) => e.aliases.contains(input?.toLowerCase()),
      orElse: () => OTStatus.all,
    );
  }
}

enum OTManagerStatus {
  all('Tất cả', 'all', ['all']),
  approved('Đã phê duyệt', 'approved', ['approved', 'validate']),
  pending('Chờ phê duyệt', 'pending', ['pending']),
  refuse('Đã từ chối', 'refused', ['refuse', 'refused']),
  cancel('Đã hủy', 'cancel', ['cancel', 'cancelled']);

  final String title;
  final String key;
  final List<String> aliases;

  const OTManagerStatus(this.title, this.key, this.aliases);

  static OTManagerStatus fromString(String? input) {
    final normalized = input?.toLowerCase();
    return OTManagerStatus.values.firstWhere(
      (e) => e.aliases.contains(normalized),
      orElse: () => OTManagerStatus.all,
    );
  }
}

class LeaveTypeModel {
  final int id;
  final String name;
  final List<dynamic> approverIds;

  LeaveTypeModel({
    required this.id,
    required this.name,
    required this.approverIds,
  });

  factory LeaveTypeModel.fromJson(Map<String, dynamic> json) {
    return LeaveTypeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      approverIds: List<dynamic>.from(json['approver_ids'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'approver_ids': approverIds,
    };
  }
}
