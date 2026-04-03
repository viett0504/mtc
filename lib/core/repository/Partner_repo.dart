import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/work_management/partner_task_model.dart';
import 'package:base_getx/core/models/work_management/project_filtter_model.dart';
import 'package:base_getx/core/models/work_management/project_model.dart';
import 'package:base_getx/core/models/work_management/project_with_tasks_model.dart';
import 'package:base_getx/core/models/work_management/task_model.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/type_follow_work.dart';
import 'package:base_getx/core/models/work_management/user_task_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class PartnerRepository {
  static PartnerRepository get call => Injection.locator<PartnerRepository>();

  Future<List<ProjectModel>> listProjectWork(
      {int page = 1, int size = 20}) async {
    final response =
        await ApiService.call().getProject(); // Trả về Map<String, dynamic>

    // ✅ Truy cập trực tiếp 'projects' từ root
    final List<dynamic> jsonProjects = response['projects'] ?? [];

    return jsonProjects.map((e) => ProjectModel.fromJson(e)).toList();
  }

  Future<ProjectWithTasksModel?> listTaskInProject({
    ProjectTaskRequestModel? model,
    int page = 1,
    int size = 20,
  }) async {
    final request = model;

    Map<String, dynamic>? response;
    if (request == null) return null;
    switch (model?.followWork ?? FollowWork.fromMyWorkflow) {
      case FollowWork.fromMyWorkflow:
        response = await ApiService.call().getMyTask(request.toQueryParams());
        break;
      case FollowWork.fromTaskList:
        response =
            await ApiService.call().getTaskInProject(request.toQueryParams());
        break;
      case FollowWork.fromOtherUserWorkflow:
        response =
            await ApiService.call().getTaskOtherUser(request.toQueryParams());
    }

    final jsonTasks = response?['project_tasks'] as List<dynamic>? ?? [];
    final jsonProject = response?['project'] as Map<String, dynamic>?;

    return ProjectWithTasksModel(
      tasks: jsonTasks.map((e) => TaskModel.fromJson(e)).toList(),
      project:
          jsonProject != null ? ProjectFilterModel.fromJson(jsonProject) : null,
    );
  }

  Future<List<UserTaskModel>> getUser({
    String? keyword,
    int? systemRegistryId,
  }) async {
    final response =
        await ApiService.call().getUser(keyword ?? '', systemRegistryId ?? 0);

    final List<dynamic> jsonList = response['user_ids'] ?? [];

    return jsonList.map((e) => UserTaskModel.fromJson(e)).toList();
  }

  Future<List<PartnerModel>> getPartner({
    String? keyword,
    int? systemRegistryId,
  }) async {
    final response = await ApiService.call()
        .getPartner(keyword ?? '', systemRegistryId ?? 0);

    final List<dynamic> jsonList = response['partner_ids'] ?? [];

    return jsonList.map((e) => PartnerModel.fromJson(e)).toList();
  }
}
