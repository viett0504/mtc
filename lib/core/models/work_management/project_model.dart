import 'package:base_getx/core/models/work_management/status_model.dart';

class ProjectModel {
  final int id;
  final String title;
  final int systemRegistryId;
  final String host;
  final int taskCount;
  final List<StatusModel> status;

  ProjectModel({
    required this.id,
    required this.title,
    required this.systemRegistryId,
    required this.host,
    this.taskCount = 0,
    this.status = const [],
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      title: json['name']?.toString() ?? '',
      systemRegistryId: json['system_registry_id'] is int
          ? json['system_registry_id']
          : int.tryParse(json['system_registry_id'].toString()) ?? 0,
      host: json['host']?.toString() ?? '',
      taskCount: json['task_count'] is int
          ? json['task_count']
          : int.tryParse(json['task_count']?.toString() ?? '') ?? 0,
      status: (json['status'] is List)
          ? (json['status'] as List)
              .map((e) => StatusModel.fromJson(e))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': title,
      'system_registry_id': systemRegistryId,
      'host': host,
      'task_count': taskCount,
      'status': status.map((e) => e.toJson()).toList(),
    };
  }
}
