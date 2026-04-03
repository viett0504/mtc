import 'package:base_getx/core/models/work_management/status_model.dart';
import 'package:base_getx/core/models/work_management/task_work/type_follow_work.dart';

class ProjectTaskRequestModel {
  final String? projectName;
  final int projectId;
  final int systemRegistryId;
  final String? dateFrom;
  final String? dateTo;
  final String? mucDo;
  final int? taskId;
  final List<StatusModel>? status;
  final String? userId;
  final String? namePersonal;
  final int? employeeId;
  final int page;
  final int pageSize;
  final bool? isMytask;
  final FollowWork? followWork; // luồng đi từ các màn hình

  ProjectTaskRequestModel({
    this.projectName,
    this.projectId =0,
    this.taskId,
    this.status,
    this.dateFrom,
    this.dateTo,
    this.mucDo,
    this.userId,
    this.namePersonal,
    this.employeeId,
    this.followWork,
    this.systemRegistryId = 0,
    this.isMytask,
    this.page = 1,
    this.pageSize = 10,
  });

  Map<String, dynamic> toQueryParams() {
    final Map<String, dynamic> params = {};

    if (projectId != 0) params['project_id'] = projectId;
    if (page != 0) params['page'] = page;
    if (pageSize != 0) params['pageSize'] = pageSize;
    if (systemRegistryId != 0) params['system_registry_id'] = systemRegistryId;
    if (dateFrom?.isNotEmpty == true) params['date_from'] = dateFrom;
    if (dateTo?.isNotEmpty == true) params['date_to'] = dateTo;
    if (mucDo?.isNotEmpty == true) params['muc_do'] = mucDo;
    if (userId != null && userId != 0) params['user_id'] = userId;
    if (employeeId != null && employeeId != 0) params['employee_id'] = employeeId;
    if (status != null && status!.isNotEmpty) params['status'] = '';
    return params;
  }


  ProjectTaskRequestModel copyWith({
    String? projectName,
    int? projectId,
    int? systemRegistryId,
    List<StatusModel>? status,
    String? dateFrom,
    String? dateTo,
    String? mucDo,
    String? namePersonal,
    int? taskId,
    int? page,
    int? pageSize,
  }) {
    return ProjectTaskRequestModel(
      projectName: projectName ?? this.projectName,
      projectId: projectId ?? this.projectId,
      systemRegistryId: systemRegistryId ?? this.systemRegistryId,
      taskId: taskId ?? this.taskId,
      status: status ?? this.status,
      isMytask: isMytask ?? this.isMytask,
      mucDo: mucDo ?? this.mucDo,
      namePersonal: mucDo ?? this.namePersonal,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
    );
  }

  /// ✅ Đây là phần bạn cần THÊM để fix lỗi
  Map<String, dynamic> toJson() {
    return {
      'project_name': projectName,
      'project_id': projectId,
      'system_registry_id': systemRegistryId,
      'task_id': taskId,
      'is_my_task': isMytask,
      'page': page,
      'page_size': pageSize,
    };
  }
}
