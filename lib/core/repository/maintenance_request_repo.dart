import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/maintenance_request/maintenance_request_detail_model.dart';
import 'package:base_getx/core/models/maintenance_request/maintenance_request_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MaintenanceRequestRepository {
  static MaintenanceRequestRepository get call =>
      Injection.locator<MaintenanceRequestRepository>();
  ApiService get _apiService => ApiService.call();

  String _fmtYYYYMMDD(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  String _fmtDDMMYYYY(DateTime d) => DateFormat('dd/MM/yyyy').format(d);
  double _durationToHour(TimeOfDay? t) {
    if (t == null) return 0;
    return t.hour + (t.minute / 60.0);
  }
  String _mapMaintenanceType(String uiValue) {
    final x = uiValue.toLowerCase();
    if (x.contains('phòng') || x.contains('prevent')) return 'preventive';
    if (x.contains('khắc') || x.contains('correct')) return 'corrective';
    return 'preventive';
  }

  Future<List<MaintenanceRequestDatum>> getMaintenanceRequestList(
      String state) async {
    final body = <String, dynamic>{};

    if (state.isNotEmpty) {
      body["state"] = state;
    }
    final result = await _apiService.getMaintenanceRequestList(body);

    return result.result?.data ?? <MaintenanceRequestDatum>[];
  }

  Future<MaintenanceRequestDetailData?> getMaintenanceRequestDetail(
      int id) async {
    try {
      print('📋 [Repository] Fetching detail for ID: $id');
      final body = <String, dynamic>{};
      final res = await _apiService.getMaintenanceRequestDetail(id, body);


      return res.result?.data;
    } catch (e, stackTrace) {
      print('📋 [Repository] Error: $e');
      print('📋 [Repository] Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<MaintenanceRequestDetailData?> createMaintenanceRequestRaw(
      Map<String, dynamic> body) async {
    final res = await _apiService.createMaintenanceRequest(body);
    return res.data;
  }

  Future<bool> createMaintenanceWorkRequest({
    required int maintenanceId,
    required String name,
    String state = 'draft',
    String? description,
    int? userId,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'state': state,
      if (description != null && description.isNotEmpty) 'description': description,
      if (userId != null) 'user_id': userId,
    };
    print('📝 [Repository] Creating work request with body: $body');
    final result =
        await _apiService.createMaintenanceWorkRequest(maintenanceId, body);
    final resultData = (result is Map) ? result['result'] : null;
    return resultData?['status'] == 'success';
  }

  Future<List<MaintenanceTeam>> getMaintenanceTeams() async {
    try {
      final result = await _apiService.getMaintenanceTeams();
      final data = (result is Map) ? result['data'] : null;
      
      print('🔧 [Repository] API response: $result');
      
      if (data is List) {
        final teams = data.map((e) {
          try {
            return MaintenanceTeam.fromJson(e as Map<String, dynamic>);
          } catch (err) {
            print('🔧 [Repository] Error parsing team: $err, data: $e');
            rethrow;
          }
        }).toList();
        
        print('🔧 [Repository] Parsed ${teams.length} teams');
        return teams;
      }
      return [];
    } catch (e, stackTrace) {
      print('🔧 [Repository] Error: $e');
      print('🔧 [Repository] Stack trace: $stackTrace');
      return [];
    }
  }
}

class MaintenanceTeam {
  final int id;
  final String name;
  final Leader? leaderId;

  MaintenanceTeam({
    required this.id,
    required this.name,
    this.leaderId,
  });

  factory MaintenanceTeam.fromJson(Map<String, dynamic> json) {
    return MaintenanceTeam(
      id: json['id'] as int,
      name: json['name'] as String,
      leaderId: json['leader_id'] != null && json['leader_id'] is Map
          ? Leader.fromJson(json['leader_id'] as Map<String, dynamic>)
          : null,
    );
  }
}

class Leader {
  final int id;
  final String name;

  Leader({required this.id, required this.name});

  factory Leader.fromJson(Map<String, dynamic> json) {
    return Leader(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}
