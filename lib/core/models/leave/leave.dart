import 'dart:ffi';

import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:json_annotation/json_annotation.dart';

part 'leave.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Leave {
  final int id;
  final HolidayStatusId holidayStatusId;
  final String name;
  final String dateFrom;
  final String dateTo;
  final String state;
  final String stateManagerLeave;
  final IdName employeeId;
  @JsonKey(name: "number_of_days")
  final double numberOfDays;

  Leave({
    this.id = -1,
    this.holidayStatusId = const HolidayStatusId(),
    this.name = '',
    this.dateFrom = '',
    this.dateTo = '',
    this.state = '',
    this.stateManagerLeave = '',
    this.employeeId = const IdName(),
    this.numberOfDays = 0.0,
  });

  LeaveState get stateList {
    if (state == LeaveState.confirm.state) {
      return LeaveState.confirm;
    } else if (state == LeaveState.draft.state) {
      return LeaveState.draft;
    } else if (state == LeaveState.refuse.state) {
      return LeaveState.refuse;
    } else if (state == LeaveState.validate.state) {
      return LeaveState.validate;
    } else if (state == LeaveState.cancel.state) {
      return LeaveState.cancel;
    } else {
      return LeaveState.confirm;
    }
  }

  ManagerLeaveState get stateListManager {
    if (state == ManagerLeaveState.wait.state) {
      return ManagerLeaveState.wait;
    } else if (state == ManagerLeaveState.pending.state) {
      return ManagerLeaveState.pending;
    } else if (state == ManagerLeaveState.approved.state) {
      return ManagerLeaveState.approved;
    } else if (state == ManagerLeaveState.reject.state) {
      return ManagerLeaveState.reject;
    } else {
      return ManagerLeaveState.approved;
    }
  }

  factory Leave.fromJson(Map<String, dynamic> json) => _$LeaveFromJson(json);

  Map<String, dynamic> toJson() => _$LeaveToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class HolidayStatusId {
  final int id;
  final String name;

  const HolidayStatusId({
    this.id = -1,
    this.name = '',
  });

  factory HolidayStatusId.fromJson(Map<String, dynamic> json) => _$HolidayStatusIdFromJson(json);

  Map<String, dynamic> toJson() => _$HolidayStatusIdToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class LeaveRequestCreate {
  final int holidayStatusId;
  final String holidayType;
  @JsonKey(includeIfNull: false)
  final String? requestDateFrom;
  @JsonKey(includeIfNull: false)
  final String? requestDateTo;
  final String name;
  final int employeeId;
  @JsonKey(includeIfNull: false)
  final bool? requestUnitHours;
  @JsonKey(includeIfNull: false)
  final String? dateFrom;
  @JsonKey(includeIfNull: false)
  final String? dateTo;
  @JsonKey(includeIfNull: false)
  final List<List<dynamic>>? approverIds;

  LeaveRequestCreate({
    this.holidayStatusId = -1,
    this.holidayType = '',
    this.requestDateFrom,
    this.requestDateTo,
    this.name = '',
    this.employeeId = 0,
    this.requestUnitHours,
    this.dateFrom,
    this.dateTo,
    this.approverIds,
  });

  factory LeaveRequestCreate.fromJson(Map<String, dynamic> json) => _$LeaveRequestCreateFromJson(json);

  Map<String, dynamic> toJson() => _$LeaveRequestCreateToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class LeaveDetail {
  final int? id;
  final HolidayStatusId? holidayStatusId;
  final String? name;
  final DateTime? requestDateFrom;
  final DateTime? requestDateTo;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String? state;
  final List<MessageId>? messageIds;
  final List<ApproverId>? approverIds;
  final String? reason;
  final String? durationDisplay;

  LeaveDetail({
    this.id,
    this.holidayStatusId,
    this.name,
    this.requestDateFrom,
    this.requestDateTo,
    this.dateFrom,
    this.dateTo,
    this.state,
    this.messageIds,
    this.approverIds,
    this.reason,
    this.durationDisplay,
  });

  LeaveState get stateList {
    if (state == LeaveState.confirm.state) {
      return LeaveState.confirm;
    } else if (state == LeaveState.draft.state) {
      return LeaveState.draft;
    } else if (state == LeaveState.refuse.state) {
      return LeaveState.refuse;
    } else if (state == LeaveState.validate.state) {
      return LeaveState.validate;
    } else if (state == LeaveState.cancel.state) {
      return LeaveState.cancel;
    } else {
      return LeaveState.confirm;
    }
  }

  factory LeaveDetail.fromJson(Map<String, dynamic> json) => _$LeaveDetailFromJson(json);

  Map<String, dynamic> toJson() => _$LeaveDetailToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ApproverId {
  final IdName? userId;
  final String? state;
  final String? reason;

  ApproverId({
    this.userId,
    this.state,
    this.reason,
  });

  factory ApproverId.fromJson(Map<String, dynamic> json) => _$ApproverIdFromJson(json);

  Map<String, dynamic> toJson() => _$ApproverIdToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class MessageId {
  final int? id;
  final dynamic subject;
  final DateTime? date;
  final String? body;
  final dynamic mailActivityTypeId;
  final int? subtypeId;
  final IdName? authorId;
  final String? avatar;

  MessageId({
    this.id,
    this.subject,
    this.date,
    this.body,
    this.mailActivityTypeId,
    this.subtypeId,
    this.authorId,
    this.avatar,
  });

  factory MessageId.fromJson(Map<String, dynamic> json) => _$MessageIdFromJson(json);

  Map<String, dynamic> toJson() => _$MessageIdToJson(this);
}

enum LeaveState {
  total('Tất cả', 'total'),
  draft('Cần duyệt', 'draft'),
  confirm('Chờ duyệt', 'confirm'),
  // pending('Đang xử lý', 'pending'),
  refuse('Từ chối', 'refuse'),
//   validate1('Chấp thuận lần 2', 'validate1'),
  validate('Đã phê duyệt', 'validate'),
//   pendingValidation('Chờ thẩm định', 'pending_validation'),
  cancel('Đã huỷ', 'cancel');

  final String title;
  final String state;

  const LeaveState(this.title, this.state);
}

enum ManagerLeaveState {
  total('Tất cả', 'total'),
  draft('Cần duyệt', 'draft'),
  wait('Chờ duyệt', 'wait'),
  pending('Đang xử lý', 'pending'),
  approved('Đã phê duyệt', 'approved'),
  reject('Từ chối', 'reject');

  final String title;
  final String state;

  const ManagerLeaveState(this.title, this.state);
}
