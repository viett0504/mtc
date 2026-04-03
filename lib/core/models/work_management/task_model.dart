import 'package:base_getx/core/models/work_management/project_model.dart';

class TaskModel {
  final int id;
  final String name;
  final String? dateDeadline;
  final StageModel? stage;
  final int systemRegistryId;
  final String host;
  final ProjectModel? projectModel;

  TaskModel({
    required this.id,
    required this.name,
    this.dateDeadline,
    this.stage,
    required this.systemRegistryId,
    required this.host,
    this.projectModel
  });
  TaskModel copyWith({
    int? id,
    String? name,
    String? dateDeadline,
    StageModel? stage,
    int? systemRegistryId,
    String? host,
    ProjectModel? projectModel,
  }) {
    return TaskModel(
      id: id ?? this.id,
      name: name ?? this.name,
      dateDeadline: dateDeadline ?? this.dateDeadline,
      stage: stage ?? this.stage,
      systemRegistryId: systemRegistryId ?? this.systemRegistryId,
      host: host ?? this.host,
      projectModel: projectModel ?? this.projectModel,
    );
  }
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final project = (json['project'] is Map<String, dynamic>)
        ? ProjectModel.fromJson(json['project'])
        : null;

    final rawSystemId = json['system_registry_id'];
    final parsedSystemId = rawSystemId is int
        ? rawSystemId
        : int.tryParse(rawSystemId?.toString() ?? '');

    return TaskModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      dateDeadline: json['date_deadline']?.toString(),
      stage: (json['stage'] is Map<String, dynamic>)
          ? StageModel.fromJson(json['stage'])
          : null,
      projectModel: project,
      systemRegistryId: parsedSystemId ?? project?.systemRegistryId ?? -1,
      host: json['host']?.toString() ?? '',
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'date_deadline': dateDeadline,
      'stage': stage?.toJson(),
      'system_registry_id': systemRegistryId,
      'host': host,
    };
  }
}

class StageModel {
  final int id;
  final String name;

  StageModel({
    required this.id,
    required this.name,
  });

  factory StageModel.fromJson(Map<String, dynamic> json) {
    return StageModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
