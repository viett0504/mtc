import 'package:base_getx/core/models/work_management/status_model.dart';
import 'package:base_getx/core/models/work_management/user_task_model.dart';

class DetailTaskModel {
  final int id;
  final String name;
  final int projectId;
  final int? partnerId;
  final String? partnerName;
  final List<UserTaskModel> userIds;
  final String? plannedDateBegin;
  final String? plannedDateEnd;
  final String? dateDeadline;
  final MucDoModel? mucDo;
  final StatusModel? stageId;
  final bool active;
  final String? description;

  DetailTaskModel({
    this.partnerName,
    required this.id,
    required this.name,
    required this.projectId,
    this.partnerId,
    this.userIds = const [],
    this.plannedDateBegin,
    this.plannedDateEnd,
    this.dateDeadline,
    this.mucDo,
    required this.stageId,
    required this.active,
    this.description,
  });

  factory DetailTaskModel.fromJson(Map<String, dynamic> json) {
    final userIdsRaw = json['user_ids'];
    final userIds = (userIdsRaw is List)
        ? userIdsRaw
            .whereType<Map<String, dynamic>>()
            .map((e) => UserTaskModel.fromJson(e))
            .toList()
        : <UserTaskModel>[];

    final mucDoRaw = json['muc_do'];
    final mucDo = (mucDoRaw is Map<String, dynamic>)
        ? MucDoModel.fromJson(mucDoRaw)
        : null;

    final stageRaw = json['stage_id'];
    final stage = (stageRaw is Map<String, dynamic>)
        ? StatusModel.fromJson(stageRaw)
        : null;

    return DetailTaskModel(
      id: json['id'] is int ? json['id'] : 0,
      name: json['name'] is String ? json['name'] : '',
      projectId: json['project_id'] is int ? json['project_id'] : 0,
      partnerId: json['partner_id'] is int ? json['partner_id'] : null,
      partnerName: json['partner_name'] as String?,
      userIds: userIds,
      plannedDateBegin: json['planned_date_begin'] as String?,
      plannedDateEnd: json['planned_date_end'] as String?,
      dateDeadline: json['date_deadline'] as String?,
      mucDo: mucDo,
      stageId: stage,
      active: json['active'] is bool ? json['active'] : false,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'project_id': projectId,
      'partner_id': partnerId,
      'partner_name': partnerName,
      'user_ids': userIds.map((e) => e.toJson()).toList(),
      'planned_date_begin': plannedDateBegin,
      'planned_date_end': plannedDateEnd,
      'date_deadline': dateDeadline,
      'muc_do': mucDo?.toJson(),
      'stage_id': stageId?.toJson(),
      'active': active,
      'description': description,
    };
  }
}

class MucDoModel {
  final String? keyMucDo;
  final String? valueMucDo;

  MucDoModel({this.keyMucDo, this.valueMucDo});

  factory MucDoModel.fromJson(Map<String, dynamic> json) {
    return MucDoModel(
      keyMucDo: json['key'] as String?,
      valueMucDo: (json['name'] ?? json['value']) as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': keyMucDo,
        'value': valueMucDo,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MucDoModel && keyMucDo == other.keyMucDo;

  @override
  int get hashCode => keyMucDo.hashCode;
}
