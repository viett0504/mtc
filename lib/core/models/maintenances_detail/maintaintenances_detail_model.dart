class AllMaintenancesResponse {
  final List<MaintenanceWrapper>? allMaintenances;

  AllMaintenancesResponse({this.allMaintenances});

  factory AllMaintenancesResponse.fromJson(Map<String, dynamic> json) {
    return AllMaintenancesResponse(
      allMaintenances: (json['all_maintenances'] as List?)
          ?.map((e) => MaintenanceWrapper.fromJson(e))
          .toList(),
    );
  }
}

class MaintenanceWrapper {
  final String? userIs;
  final List<MaintenanceRequest>? maintenanceRequests;
  final List<StatusModel>? status;
  final List<SimpleKeyValue>? childStatus;
  final List<SimpleKeyValue>? listMaintenanceType;
  final int? systemRegistryId;
  final String? host;

  MaintenanceWrapper({
    this.userIs,
    this.maintenanceRequests,
    this.status,
    this.childStatus,
    this.listMaintenanceType,
    this.systemRegistryId,
    this.host,
  });

  factory MaintenanceWrapper.fromJson(Map<String, dynamic> json) {
    return MaintenanceWrapper(
      userIs: json['user_is'] as String?,
      maintenanceRequests: (json['maintenance_request'] as List?)
          ?.map((e) => MaintenanceRequest.fromJson(e))
          .toList(),
      status: (json['status'] as List?)
          ?.map((e) => StatusModel.fromJson(e))
          .toList(),
      childStatus: (json['child_status'] as List?)
          ?.map((e) => SimpleKeyValue.fromJson(e))
          .toList(),
      listMaintenanceType: (json['list_maintenance_type'] as List?)
          ?.map((e) => SimpleKeyValue.fromJson(e))
          .toList(),
      systemRegistryId:
          json['system_registry_id'] is int ? json['system_registry_id'] : null,
      host: json['host'] as String?,
    );
  }
}

class MaintenanceRequest {
  final int? id;
  final String? name;
  final SimpleKeyValue? maintenanceType;
  final SimpleKeyValue? state; // for user_is == user
  final StatusModel? stage; // for user_is == admin
  final Equipment? equipment;
  final Team? maintenanceTeam;
  final String? scheduleDate;
  final String? description;
  final UserModel? userId;
  final List<WorkItem?>? work;

  MaintenanceRequest({
    this.id,
    this.name,
    this.maintenanceType,
    this.state,
    this.stage,
    this.equipment,
    this.maintenanceTeam,
    this.scheduleDate,
    this.description,
    this.userId,
    this.work,
  });

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    return MaintenanceRequest(
      id: json['id'] as int?,
      name: json['name'] as String?,
      maintenanceType: json['maintenance_type'] != null
          ? SimpleKeyValue.fromJson(json['maintenance_type'])
          : null,
      state:
          json['state'] != null ? SimpleKeyValue.fromJson(json['state']) : null,
      stage: json['stage'] != null ? StatusModel.fromJson(json['stage']) : null,
      equipment: json['equipment'] != null
          ? Equipment.fromJson(json['equipment'])
          : null,
      maintenanceTeam: json['maintenance_team'] != null
          ? Team.fromJson(json['maintenance_team'])
          : null,
      scheduleDate: json['schedule_date'] as String?,
      description: json['description'] as String?,
      userId: (json['user_id'] is Map<String, dynamic>)
          ? UserModel.fromJson(json['user_id'])
          : null,
      work: (json['work'] as List?)
          ?.map((e) => e != null ? WorkItem.fromJson(e) : null)
          .toList(),
    );
  }
}

class WorkItem {
  final int? id;
  final String? name;
  final String? description;
  final UserModel? userId;
  final SimpleKeyValue? state;
  final String? scheduleDate;
  final String? problem;
  final String? cause;
  final String? solution;
  final String? conclusion;
  final String? notes;
  final String? imageBefore;
  final String? imageAfter;

  WorkItem({
    this.id,
    this.name,
    this.description,
    this.userId,
    this.state,
    this.scheduleDate,
    this.problem,
    this.cause,
    this.solution,
    this.conclusion,
    this.notes,
    this.imageBefore,
    this.imageAfter,
  });

  factory WorkItem.fromJson(Map<String, dynamic> json) {
    return WorkItem(
      id: json['id'] as int?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      userId: (json['user_id'] is Map<String, dynamic>)
          ? UserModel.fromJson(json['user_id'])
          : null,
      state:
          json['state'] != null ? SimpleKeyValue.fromJson(json['state']) : null,
      scheduleDate: json['schedule_date'] as String?,
      problem: json['problem'] as String?,
      cause: json['cause'] as String?,
      solution: json['solution'] as String?,
      conclusion: json['conclusion'] as String?,
      notes: json['notes'] as String?,
      imageBefore: json['image_before_maintenance'] as String?,
      imageAfter: json['image_after_maintenance'] as String?,
    );
  }
}

class SimpleKeyValue {
  final String? key;
  final String? value;

  SimpleKeyValue({this.key, this.value});

  factory SimpleKeyValue.fromJson(Map<String, dynamic> json) {
    return SimpleKeyValue(
      key: json['key'] as String?,
      value: json['value'] as String?,
    );
  }
}

class StatusModel {
  final int? id;
  final String? name;

  StatusModel({this.id, this.name});

  factory StatusModel.fromJson(Map<String, dynamic> json) {
    return StatusModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }
}

class Equipment {
  final int? id;
  final String? name;
  final String? code;

  Equipment({this.id, this.name, this.code});

  factory Equipment.fromJson(Map<String, dynamic> json) {
    return Equipment(
      id: json['id'] as int?,
      name: json['name'] as String?,
      code: json['code'] as String?,
    );
  }
}

class Team {
  final int? id;
  final String? name;

  Team({this.id, this.name});

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }
}

class UserModel {
  final int? id;
  final String? name;

  UserModel({this.id, this.name});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }
}
