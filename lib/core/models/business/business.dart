import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:json_annotation/json_annotation.dart';

part 'business.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Business {
  final int id;
  final String title;
  final IdName approvalId;
  final IdName employeeId;
  final String state;
  final String date;
  final String dateStart;
  final String dateEnd;

  Business({
    this.id = -1,
    this.title = '',
    this.approvalId = const IdName(),
    this.employeeId = const IdName(),
    this.state = '',
    this.date = '',
    this.dateStart = '',
    this.dateEnd = '',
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

  factory Business.fromJson(Map<String, dynamic> json) => _$BusinessFromJson(json);

  Map<String, dynamic> toJson() => _$BusinessToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class BusinessCreate {
  final String deadline;
  final String title;
  final String description;
  final int employeeId;
  final int currencyId;
  final List missionPlanIds;

  BusinessCreate({
    this.deadline = '',
    this.title = '',
    this.description = '',
    this.employeeId = 0,
    this.currencyId = 0,
    this.missionPlanIds = const [],
  });

  factory BusinessCreate.fromJson(Map<String, dynamic> json) => _$BusinessCreateFromJson(json);

  Map<String, dynamic> toJson() => _$BusinessCreateToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class MissionPlanIds {
  final dynamic employeeId;
  final String dateStart;
  final String dateEnd;
  final String? state;

  MissionPlanIds({
    this.employeeId = -1,
    this.dateStart = '',
    this.dateEnd = '',
    this.state,
  });

  factory MissionPlanIds.fromJson(Map<String, dynamic> json) => _$MissionPlanIdsFromJson(json);

  Map<String, dynamic> toJson() => _$MissionPlanIdsToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ApprovalRequest {
  final int? id;
  final int? nextApproverId;
  final String? title;
  final dynamic description;
  final IdName? employeeId;
  final DateTime? date;
  final DateTime? deadline;
  final String? state;
  @JsonKey(name: 'type')
  final String? typeOT;
  final List<MissionPlanIds>? missionPlanIds;
  final List<OvertimePlanId>? overtimePlanIds;
  final List<RequestApprovalUser>? requestApprovalUserLineIds;
  final List<MessageId>? messageIds;

  final String reasonCancel;

  ApprovalRequest({
    this.id,
    this.nextApproverId,
    this.title,
    this.description,
    this.employeeId,
    this.date,
    this.deadline,
    this.state,
    this.typeOT,
    this.missionPlanIds,
    this.requestApprovalUserLineIds,
    this.overtimePlanIds,
    this.messageIds,
    this.reasonCancel = '',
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
  BusinessType get typeManager => switch (state) {
        // 'draft' => BusinessType.draft,
        'confirm' => BusinessType.confirm,
        'validate' => BusinessType.validate,
        // 'done' => BusinessType.done,
        'refuse' => BusinessType.refuse,
        'cancel' => BusinessType.cancel,
        _ => BusinessType.all
      };

  factory ApprovalRequest.fromJson(Map<String, dynamic> json) => _$ApprovalRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ApprovalRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class OvertimePlanId {
  final int? id;
  final IdName? employeeId;
  final ReasonId? reasonId;
  final DateTime? date;
  final double? timeStart;
  final double? timeEnd;
  final double? plannedHours;
  final double? actualHours;
  final String? state;
  @JsonKey(name: 'type')
  final String? typeOT;
  final IdName? overtimeTypeId; // ✅ thêm dòng này

  OvertimePlanId({
    this.id,
    this.employeeId,
    this.reasonId,
    this.date,
    this.timeStart,
    this.timeEnd,
    this.plannedHours,
    this.actualHours,
    this.state,
    this.typeOT,
    this.overtimeTypeId,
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

  factory OvertimePlanId.fromJson(Map<String, dynamic> json) => _$OvertimePlanIdFromJson(json);

  Map<String, dynamic> toJson() => _$OvertimePlanIdToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ReasonId {
  final String? name;

  ReasonId({
    this.name,
  });

  factory ReasonId.fromJson(Map<String, dynamic> json) => _$ReasonIdFromJson(json);

  Map<String, dynamic> toJson() => _$ReasonIdToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class RequestApprovalUser {
  final User? userId;
  final String? state;
  final String? reason;

  RequestApprovalUser({this.userId, this.state, this.reason});

  factory RequestApprovalUser.fromJson(Map<String, dynamic> json) => _$RequestApprovalUserFromJson(json);

  Map<String, dynamic> toJson() => _$RequestApprovalUserToJson(this);
}

enum BusinessType {
  all('Tất cả', 'all'),
  // draft('Dự Thảo', 'draft'),
  confirm('Chờ duyệt', 'confirm'),
  validate('Đã phê duyệt', 'validate'),
  // done('Hoàn thành', 'done'),
  refuse('Đã từ chối', 'refuse'),
  cancel('Đã huỷ', 'cancel');

  final String title;
  final String key;

  const BusinessType(this.title, this.key);
}

enum BusinessManagerType {
  all('Tất cả', 'all'),
  // draft('Dự Thảo', 'draft'),
  confirm('Chờ phê duyệt', 'confirm'),
  validate('Đã phê duyệt', 'validate'),
  refuse('Đã từ chối', 'refuse'),
  cancel('Đã Hủy', 'cancel');

  final String title;
  final String key;

  const BusinessManagerType(this.title, this.key);
}
