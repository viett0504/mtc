import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/work_management/project_filtter_model.dart';
import 'package:base_getx/core/models/work_management/project_model.dart';
import 'package:base_getx/core/models/work_management/project_with_tasks_model.dart';
import 'package:base_getx/core/models/work_management/task_model.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/type_follow_work.dart';
import 'package:base_getx/core/models/work_management/user_task_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class ProjectRepository {
  static ProjectRepository get call => Injection.locator<ProjectRepository>();

  Future<List<ProjectModel>> listProjectWork(
      {int page = 1, int size = 20}) async {
    final response = await ApiService.call().getProject();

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

    //  sắp xếp theo ID giảm dần
    final queryParams = request.toQueryParams()..addAll({'sort': '-id'});

    switch (model?.followWork ?? FollowWork.fromMyWorkflow) {
      case FollowWork.fromMyWorkflow:
        response = await ApiService.call().getMyTask(queryParams);
        break;
      case FollowWork.fromTaskList:
        response = await ApiService.call().getTaskInProject(queryParams);
        break;
      case FollowWork.fromOtherUserWorkflow:
        response = await ApiService.call().getTaskOtherUser(queryParams);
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
}
