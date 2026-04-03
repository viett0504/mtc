import 'package:base_getx/core/models/work_management/detail_task_model.dart';

class ProjectFilterModel {
  final List<MucDoModel> mucDoSelection;

  ProjectFilterModel({
    required this.mucDoSelection,
  });

  factory ProjectFilterModel.fromJson(Map<String, dynamic> json) {
    final mucDoList = json['muc_do_selection'] as List<dynamic>? ?? [];
    return ProjectFilterModel(
      mucDoSelection: mucDoList.map((e) => MucDoModel.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'muc_do_selection': mucDoSelection.map((e) => e.toJson()).toList(),
    };
  }
}
