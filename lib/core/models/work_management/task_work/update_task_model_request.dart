import 'package:base_getx/core/models/work_management/detail_task_model.dart';

class UpdateTaskRequestModel {
  final int? systemRegistryId;
  final int? taskId;
  final String? name;
  final int? projectId;
  final String? projectName;
  final int? partnerId;
  final List<int>? userIds;
  final String? plannedDateBegin;
  final String? plannedDateEnd;
  final MucDoModel? mucDo;
  final String? dateDeadline;
  final bool? active;
  final String? description;
  final String? externalCode;
  final int? stageId;

  UpdateTaskRequestModel({
    this.systemRegistryId,
    this.taskId,
    this.name,
    this.projectName,
    this.projectId,
    this.partnerId,
    this.userIds,
    this.plannedDateBegin,
    this.plannedDateEnd,
    this.mucDo,
    this.dateDeadline,
    this.active,
    this.description,
    this.externalCode,
    this.stageId,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (systemRegistryId != null) {
      data['system_registry_id'] = systemRegistryId.toString();
    }
    if (taskId != null) data['task_id'] = taskId;
    if (name != null) data['name'] = name;
    if (projectName != null) data['project_name'] = projectName;
    if (projectId != null) data['project_id'] = projectId;
    if (partnerId != null) data['partner_id'] = partnerId;
    if (userIds != null && userIds!.isNotEmpty) data['user_ids'] = userIds;

    // Các trường ngày
    if (plannedDateBegin != null && plannedDateBegin!.isNotEmpty) {
      data['planned_date_begin'] = plannedDateBegin;
    }
    if (plannedDateEnd != null && plannedDateEnd!.isNotEmpty) {
      data['planned_date_end'] = plannedDateEnd;
    }
    if (dateDeadline != null && dateDeadline!.isNotEmpty) {
      data['date_deadline'] = dateDeadline;
    }

    if (mucDo != null) data['muc_do'] = mucDo?.keyMucDo ?? '';
    if (active != null) data['active'] = active;
    if (description != null) data['description'] = description;
    if (externalCode != null) data['external_code'] = externalCode;
    if (stageId != null) data['stage_id'] = stageId;

    return data;
  }

  UpdateTaskRequestModel copyWith({
    int? systemRegistryId,
    int? taskId,
    String? name,
    String? projectName,
    int? projectId,
    int? partnerId,
    List<int>? userIds,
    String? plannedDateBegin,
    String? plannedDateEnd,
    MucDoModel? mucDo,
    String? dateDeadline,
    bool? active,
    String? description,
    String? externalCode,
    int? stageId,
  }) {
    return UpdateTaskRequestModel(
      systemRegistryId: systemRegistryId ?? this.systemRegistryId,
      taskId: taskId ?? this.taskId,
      name: name ?? this.name,
      projectName: name ?? this.projectName,
      projectId: projectId ?? this.projectId,
      partnerId: partnerId ?? this.partnerId,
      userIds: userIds ?? this.userIds,
      plannedDateBegin: plannedDateBegin ?? this.plannedDateBegin,
      plannedDateEnd: plannedDateEnd ?? this.plannedDateEnd,
      mucDo: mucDo ?? this.mucDo,
      dateDeadline: dateDeadline ?? this.dateDeadline,
      active: active ?? this.active,
      description: description ?? this.description,
      externalCode: externalCode ?? this.externalCode,
      stageId: stageId ?? this.stageId,
    );
  }
}
