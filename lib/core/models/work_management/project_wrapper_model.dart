import 'package:base_getx/core/models/work_management/project_model.dart';
import 'package:base_getx/core/models/work_management/task_model.dart';

class ProjectWrapperModel {
  final List<ProjectModel> project;
  final List<TaskModel> projectTasks;

  ProjectWrapperModel({
    required this.project,
    required this.projectTasks,
  });

  factory ProjectWrapperModel.fromJson(Map<String, dynamic> json) {
    return ProjectWrapperModel(
      project: (json['project'] as List<dynamic>?)
          ?.map((e) => ProjectModel.fromJson(e))
          .toList() ??
          [],
      projectTasks: (json['project_tasks'] as List<dynamic>?)
          ?.map((e) => TaskModel.fromJson(e))
          .toList() ??
          [],
    );
  }
}
