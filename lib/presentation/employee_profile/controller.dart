import 'package:base_getx/core/models/employee_profile/assessment_model.dart';
import 'package:base_getx/core/models/employee_profile/discipline_model.dart';
import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/extract_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/reward_model.dart';
import 'package:base_getx/core/models/employee_profile/work_history_model.dart';
import 'package:base_getx/core/models/payslip/payslip.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmployeeProfileController extends GetxController {
  UserRepository get _userRepository => UserRepository.call;
  UserRepository get userRepository => _userRepository;

  final Rx<EmployeeInfor?> user = Rx<EmployeeInfor?>(null);
  final RxList<AssessmentDatum> assessments = <AssessmentDatum>[].obs;
  final RxList<DisciplineDatum> discipline = <DisciplineDatum>[].obs;
  final RxList<RewardDatum> reward = <RewardDatum>[].obs;
  final RxList<WorkHistoryDatum> history = <WorkHistoryDatum>[].obs;
  final RxString jobDescription = ''.obs;

  final dailyWage = Rx<DailyWage?>(null);
  final extractProfile = Rx<ExtractProfileDatum?>(null);
  final report = Rx<ReportData?>(null);
  final assessmentDetail = Rx<AssessmentDetailData?>(null);
  final disciplineDetail = Rx<DisciplineDetailData?>(null);
  final rewardDetail = Rx<RewardDetailData?>(null);

  final isLoading = false.obs;
  final error = RxnString();
//   final int _currentEmployeeId = 0;
//   final bool _loaded = false;

//   Future<T?> _safe<T>(Future<T> future, String key) async {
//     try {
//       return await future;
//     } catch (e) {
//       debugPrint('[EmployeeProfile] $key FAIL: $e');
//       return null;
//     }
//   }

  // Future<void> loadAll(int employeeId, {bool force = false}) async {
  //   if (employeeId <= 0) return;
  //   if (!force && _loaded && _currentEmployeeId == employeeId) return;
  //
  //   _currentEmployeeId = employeeId;
  //   _loaded = true;
  //
  //   try {
  //     isLoading.value = true;
  //     error.value = null;
  //
  //     final results = await Future.wait([
  //       _safe(_userRepository.getEmployeeInfo(employeeId), 'getEmployeeInfo'),
  //       _safe(_userRepository.getEmployeeReport(employeeId), 'getEmployeeReport'),
  //       _safe(_userRepository.getAssessments(employeeId), 'getAssessments'),
  //       _safe(_userRepository.getDiscipline(employeeId), 'getDiscipline'),
  //       _safe(_userRepository.getRewards(employeeId), 'getRewards'),
  //       _safe(_userRepository.getWorkHistoryList(employeeId), 'getWorkHistoryList'),
  //       _safe(_userRepository.getExtractProfile(employeeId), 'getExtractProfile'),
  //       _safe(_userRepository.getJobDescriptionEmployee(employeeId), 'getJobDescriptionEmployee'),
  //       _safe(_userRepository.getPayslipEmployee(employeeId), 'getPayslipEmployee'),
  //     ]);
  //
  //     // assign cái nào có thì assign, null thì giữ nguyên/clear tuỳ bạn
  //     user.value = results[0] as EmployeeInfor?;
  //     report.value = results[1] as ReportData?;
  //
  //     assessments.assignAll((results[2] as List<AssessmentDatum>?) ?? []);
  //     discipline.assignAll((results[3] as List<DisciplineDatum>?) ?? []);
  //     reward.assignAll((results[4] as List<RewardDatum>?) ?? []);
  //     history.assignAll((results[5] as List<WorkHistoryDatum>?) ?? []);
  //
  //     extractProfile.value = results[6] as ExtractProfileDatum?;
  //     jobDescription.value = (results[7] as String?) ?? '';
  //     dailyWage.value = results[8] as DailyWage?;
  //
  //   } catch (e) {
  //     // đoạn này chỉ còn xảy ra nếu code trong loadAll 자체 crash (hiếm)
  //     error.value = e.toString();
  //     debugPrint('[EmployeeProfile] loadAll HARD FAIL id=$employeeId e=$e');
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  Future<void> getUserInfo(int employeeId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getEmployeeInfo(employeeId);
      user.value = data;
    } catch (e) {
      error.value = e.toString();
      debugPrint('[getUserInfo] FAIL id=$employeeId e=$e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getUserReport(int employeeId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getEmployeeReport(employeeId);
      report.value = data;
    } catch (e) {
      error.value = e.toString();
      debugPrint('[getUserInfo] FAIL id=$employeeId e=$e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getAssessments(int employeeId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getAssessments(employeeId);
      assessments.assignAll(data ?? []);
    } catch (e) {
      error.value = e.toString();
      debugPrint('[getUserInfo] FAIL id=$employeeId e=$e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getAssessmentDetail(int assessmentId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getAssessmentDetail(assessmentId);
      assessmentDetail.value = data;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getDiscipline(int employeeId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getDiscipline(employeeId);
      discipline.assignAll(data ?? []);
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getDisciplineDetail(String recordId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getDisciplineDetail(recordId);
      disciplineDetail.value = data;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getRewards(int employeeId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getRewards(employeeId);
      reward.assignAll(data ?? []);
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getRewardDetail(String recordId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getRewardDetail(recordId);
      rewardDetail.value = data;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getWorkHistoryList(int employeeId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getWorkHistoryList(employeeId);
      history.assignAll(data ?? []);
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getJobDescription(int employeeId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getJobDescriptionEmployee(employeeId);
      jobDescription.value = data!;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getExtractProfile(int employeeId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getExtractProfile(employeeId);
      extractProfile.value = data;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getPayslipToday(int employeeId) async {
    try {
      isLoading.value = true;
      error.value = null;

      final data = await _userRepository.getPayslipEmployee(employeeId);
      dailyWage.value = data;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
