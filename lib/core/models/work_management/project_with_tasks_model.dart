import 'package:base_getx/core/models/work_management/project_filtter_model.dart';
import 'package:base_getx/core/models/work_management/task_model.dart';

class ProjectWithTasksModel {
  final List<TaskModel> tasks;
  final ProjectFilterModel? project;

  ProjectWithTasksModel({
    required this.tasks,
    required this.project,
  });
}
