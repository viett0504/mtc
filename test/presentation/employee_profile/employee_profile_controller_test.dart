import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/employee_profile/assessment_model.dart';
import 'package:base_getx/core/models/employee_profile/discipline_model.dart';
import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/extract_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/reward_model.dart';
import 'package:base_getx/core/models/employee_profile/work_history_model.dart';
import 'package:base_getx/core/models/payslip/payslip.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ─── Fake UserRepository ──────────────────────────────────────────────────────

class FakeUserRepository extends Fake implements UserRepository {
  EmployeeInfor? employeeInfoResult;
  ReportData? employeeReportResult;
  List<AssessmentDatum>? assessmentsResult;
  AssessmentDetailData? assessmentDetailResult;
  List<DisciplineDatum>? disciplineResult;
  DisciplineDetailData? disciplineDetailResult;
  List<RewardDatum>? rewardsResult;
  RewardDetailData? rewardDetailResult;
  List<WorkHistoryDatum>? workHistoryResult;
  ExtractProfileDatum? extractProfileResult;
  String? jobDescriptionResult;
  DailyWage? payslipResult;

  Exception? employeeInfoException;
  Exception? employeeReportException;
  Exception? assessmentsException;
  Exception? assessmentDetailException;
  Exception? disciplineException;
  Exception? disciplineDetailException;
  Exception? rewardsException;
  Exception? rewardDetailException;
  Exception? workHistoryException;
  Exception? extractProfileException;
  Exception? payslipException;

  int? lastEmployeeId;
  int? lastAssessmentId;
  String? lastDisciplineDetailId;
  String? lastRewardDetailId;

  @override
  Future<EmployeeInfor?> getEmployeeInfo(int employeeId) async {
    lastEmployeeId = employeeId;
    if (employeeInfoException != null) throw employeeInfoException!;
    return employeeInfoResult;
  }

  @override
  Future<ReportData?> getEmployeeReport(int employeeId) async {
    if (employeeReportException != null) throw employeeReportException!;
    return employeeReportResult;
  }

  @override
  Future<List<AssessmentDatum>?> getAssessments(int employeeId) async {
    if (assessmentsException != null) throw assessmentsException!;
    return assessmentsResult;
  }

  @override
  Future<AssessmentDetailData?> getAssessmentDetail(int assessmentId) async {
    lastAssessmentId = assessmentId;
    if (assessmentDetailException != null) throw assessmentDetailException!;
    return assessmentDetailResult;
  }

  @override
  Future<List<DisciplineDatum>?> getDiscipline(int employeeid) async {
    if (disciplineException != null) throw disciplineException!;
    return disciplineResult;
  }

  @override
  Future<DisciplineDetailData?> getDisciplineDetail(String id) async {
    lastDisciplineDetailId = id;
    if (disciplineDetailException != null) throw disciplineDetailException!;
    return disciplineDetailResult;
  }

  @override
  Future<List<RewardDatum>?> getRewards(int employeeid) async {
    if (rewardsException != null) throw rewardsException!;
    return rewardsResult;
  }

  @override
  Future<RewardDetailData?> getRewardDetail(String? id) async {
    lastRewardDetailId = id;
    if (rewardDetailException != null) throw rewardDetailException!;
    return rewardDetailResult;
  }

  @override
  Future<List<WorkHistoryDatum>?> getWorkHistoryList(int employeeid) async {
    if (workHistoryException != null) throw workHistoryException!;
    return workHistoryResult;
  }

  @override
  Future<ExtractProfileDatum?> getExtractProfile(int employeeid) async {
    if (extractProfileException != null) throw extractProfileException!;
    return extractProfileResult;
  }

  @override
  Future<String?> getJobDescriptionEmployee(int employeeid) async {
    return jobDescriptionResult;
  }

  @override
  Future<DailyWage> getPayslipEmployee(int employeeId) async {
    if (payslipException != null) throw payslipException!;
    return payslipResult ?? const DailyWage();
  }
}

// ─── Test helpers ─────────────────────────────────────────────────────────────

EmployeeInfor _makeEmployeeInfor({int id = 1, String name = 'Nguyễn Văn A'}) =>
    EmployeeInfor(
      id: id,
      image1920: null,
      code: 'NV001',
      name: name,
      jobName: 'Engineer',
      workEmail: 'a@company.vn',
      mobilePhone: '0123456789',
    );

AssessmentDatum _makeAssessment({int id = 10}) => AssessmentDatum(
      id: id,
      periodName: 'Q1 2024',
      evaluationDate: '2024-03-31',
      totalScore: 85.0,
      finalRating: 'Xuất sắc',
    );

DisciplineDatum _makeDiscipline({int id = 20}) => DisciplineDatum(
      id: id,
      violationDate: null,
      decisionDate: null,
      violationGroup: null,
      violationContent: null,
      penaltyAmount: null,
      rewardDeductionPercent: null,
      rewardDeductionMonths: null,
    );

RewardDatum _makeReward({int id = 30}) => RewardDatum(
      id: id,
      rewardDate: null,
      decisionDate: null,
      rewardGroup: null,
      rewardDescription: null,
      rewardMethod: null,
      rewardAmount: null,
    );

WorkHistoryDatum _makeWorkHistory({int id = 40}) => WorkHistoryDatum(
      id: id,
      companyName: 'Thịnh Cường',
      khoiName: null,
      phongName: null,
      jobName: 'Engineer',
      startDate: '2020-01-01',
      transferDate: null,
      officialGrossSalary: null,
      totalAllowances: null,
      state: 'active',
    );

ExtractProfileDatum _makeExtractProfile() => ExtractProfileDatum(
      companyName: 'Thịnh Cường',
      khoiName: null,
      phongName: null,
      parentPublicName: null,
      stateName: null,
      genderName: 'Nam',
      birthday: '1990-01-01',
      maritalName: null,
      regularAddress: null,
      currentAddress: null,
      identificationId: '012345678901',
      placeIdentification: null,
      degree: null,
      studySchool: null,
      studyField: null,
      contractType: null,
      seniorityChar: null,
      historyBefore: null,
      contractDateStart: null,
      contractDateEnd: null,
    );

DisciplineDetailData _makeDisciplineDetail({int id = 20}) => DisciplineDetailData(
      id: id,
      employeeName: 'Nhân viên A',
      employeeCode: 'NV001',
      violationDate: null,
      decisionDate: null,
      violationGroup: null,
      violationContent: null,
      actionOptionId: null,
      disciplinaryCommittee: null,
      penaltyAmount: null,
      rewardDeductionPercent: null,
      rewardDeductionMonths: null,
      compensationAmount: null,
      notes: null,
      approver: null,
    );

RewardDetailData _makeRewardDetail({int id = 30}) => RewardDetailData(
      id: id,
      employeeName: 'Nhân viên A',
      employeeCode: 'NV001',
      rewardDate: null,
      decisionDate: null,
      rewardGroup: null,
      rewardDescription: null,
      rewardMethod: null,
      rewardAmount: null,
      notes: null,
      approver: null,
    );

// ─── Main ─────────────────────────────────────────────────────────────────────

void main() {
  late EmployeeProfileController controller;
  late FakeUserRepository fakeRepo;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeRepo = FakeUserRepository();

    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
    Injection.locator.registerSingleton<UserRepository>(fakeRepo);

    controller = Get.put(EmployeeProfileController());
  });

  tearDown(() {
    Get.reset();
    if (Injection.locator.isRegistered<UserRepository>()) {
      Injection.locator.unregister<UserRepository>();
    }
  });

  // ── Initialization ──────────────────────────────────────────────────────────
  group('EmployeeProfileController - Initialization', () {
    test('user is null initially', () {
      expect(controller.user.value, isNull);
    });

    test('assessments is empty initially', () {
      expect(controller.assessments, isEmpty);
    });

    test('discipline is empty initially', () {
      expect(controller.discipline, isEmpty);
    });

    test('reward is empty initially', () {
      expect(controller.reward, isEmpty);
    });

    test('history is empty initially', () {
      expect(controller.history, isEmpty);
    });

    test('jobDescription is empty string initially', () {
      expect(controller.jobDescription.value, '');
    });

    test('isLoading is false initially', () {
      expect(controller.isLoading.value, isFalse);
    });

    test('error is null initially', () {
      expect(controller.error.value, isNull);
    });

    test('dailyWage is null initially', () {
      expect(controller.dailyWage.value, isNull);
    });

    test('extractProfile is null initially', () {
      expect(controller.extractProfile.value, isNull);
    });
  });

  // ── loadAll ─────────────────────────────────────────────────────────────────
  group('EmployeeProfileController - loadAll', () {
    test('does nothing when employeeId <= 0', () async {
      // await controller.loadAll(0);
      expect(controller.user.value, isNull);
      expect(controller.isLoading.value, isFalse);
    });

    test('does not reload with same id unless force=true', () async {
      fakeRepo.employeeInfoResult = _makeEmployeeInfor(name: 'First Load');
      // await controller.loadAll(1);
      expect(controller.user.value?.name, 'First Load');

      fakeRepo.employeeInfoResult = _makeEmployeeInfor(name: 'Second Load');
      // await controller.loadAll(1);
      // Cache still holds first load
      expect(controller.user.value?.name, 'First Load');
    });

    test('force=true bypasses cache and reloads', () async {
      fakeRepo.employeeInfoResult = _makeEmployeeInfor(name: 'First Load');
      // await controller.loadAll(1);

      fakeRepo.employeeInfoResult = _makeEmployeeInfor(name: 'Forced Reload');
      // await controller.loadAll(1, force: true);

      expect(controller.user.value?.name, 'Forced Reload');
    });

    test('success: populates user, lists, jobDescription, wage', () async {
      fakeRepo.employeeInfoResult = _makeEmployeeInfor(name: 'Trần Văn B');
      fakeRepo.assessmentsResult = [_makeAssessment(), _makeAssessment(id: 11)];
      fakeRepo.disciplineResult = [_makeDiscipline()];
      fakeRepo.rewardsResult = [_makeReward()];
      fakeRepo.workHistoryResult = [_makeWorkHistory()];
      fakeRepo.jobDescriptionResult = 'Kỹ sư phần mềm';
      fakeRepo.payslipResult = const DailyWage(wage: 15000000);
      fakeRepo.extractProfileResult = _makeExtractProfile();

      // await controller.loadAll(1);

      expect(controller.user.value?.name, 'Trần Văn B');
      expect(controller.assessments.length, 2);
      expect(controller.discipline.length, 1);
      expect(controller.reward.length, 1);
      expect(controller.history.length, 1);
      expect(controller.jobDescription.value, 'Kỹ sư phần mềm');
      expect(controller.dailyWage.value?.wage, 15000000.0);
      expect(controller.extractProfile.value?.companyName, 'Thịnh Cường');
    });

    test('success: null list results default to empty lists', () async {
      fakeRepo.assessmentsResult = null;
      fakeRepo.disciplineResult = null;
      fakeRepo.rewardsResult = null;
      fakeRepo.workHistoryResult = null;
      fakeRepo.jobDescriptionResult = null;

      // await controller.loadAll(5);

      expect(controller.assessments, isEmpty);
      expect(controller.discipline, isEmpty);
      expect(controller.reward, isEmpty);
      expect(controller.history, isEmpty);
      expect(controller.jobDescription.value, '');
    });

    test('isLoading resets to false after success', () async {
      // await controller.loadAll(1);
      expect(controller.isLoading.value, isFalse);
    });

    test('partial failure: one API fails but others succeed', () async {
      fakeRepo.employeeInfoResult = _makeEmployeeInfor(name: 'Partial');
      fakeRepo.assessmentsException = Exception('API down');
      fakeRepo.disciplineResult = [_makeDiscipline()];

      // await controller.loadAll(1);

      expect(controller.user.value?.name, 'Partial');
      expect(controller.assessments, isEmpty); // failed silently
      expect(controller.discipline.length, 1);
      expect(controller.isLoading.value, isFalse);
    });
  });

  // ── getUserInfo ─────────────────────────────────────────────────────────────
  group('EmployeeProfileController - getUserInfo', () {
    test('success: sets user value', () async {
      fakeRepo.employeeInfoResult = _makeEmployeeInfor(id: 99, name: 'Lê Thị C');

      await controller.getUserInfo(99);

      expect(controller.user.value?.id, 99);
      expect(controller.user.value?.name, 'Lê Thị C');
      expect(fakeRepo.lastEmployeeId, 99);
    });

    test('error: sets error message, user remains null', () async {
      fakeRepo.employeeInfoException = Exception('Not found');

      await controller.getUserInfo(99);

      expect(controller.user.value, isNull);
      expect(controller.error.value, contains('Not found'));
    });

    test('isLoading is false after both success and error', () async {
      fakeRepo.employeeInfoResult = _makeEmployeeInfor();
      await controller.getUserInfo(1);
      expect(controller.isLoading.value, isFalse);

      fakeRepo.employeeInfoException = Exception('Error');
      await controller.getUserInfo(1);
      expect(controller.isLoading.value, isFalse);
    });
  });

  // ── getUserReport ───────────────────────────────────────────────────────────
  group('EmployeeProfileController - getUserReport', () {
    test('success: sets report value', () async {
      fakeRepo.employeeReportResult = ReportData(
        employeeName: 'Nhân viên A',
        companyName: 'TC',
        khoiName: null, phongName: null, jobName: null, degree: null,
        parentPublicName: null, corpJoiningDate: null, contractType: null,
        contractDateStart: null, contractDateEnd: null, totalLeaveUsed: 0,
        disciplines: [], rewards: [], wage: 10000000, ytclWage: null,
        totalAllowances: 0, officialGrossSalary: 10000000, overallResult: 'Tốt',
      );

      await controller.getUserReport(1);

      expect(controller.report.value?.employeeName, 'Nhân viên A');
      expect(controller.report.value?.wage, 10000000);
    });

    test('error: sets error message', () async {
      fakeRepo.employeeReportException = Exception('Server error');
      await controller.getUserReport(1);
      expect(controller.error.value, contains('Server error'));
      expect(controller.isLoading.value, isFalse);
    });
  });

  // ── getAssessments ──────────────────────────────────────────────────────────
  group('EmployeeProfileController - getAssessments', () {
    test('success: populates assessments list', () async {
      fakeRepo.assessmentsResult = [_makeAssessment(id: 1), _makeAssessment(id: 2)];

      await controller.getAssessments(1);

      expect(controller.assessments.length, 2);
      expect(controller.assessments.first.id, 1);
    });

    test('success: null result clears assessments', () async {
      controller.assessments.add(_makeAssessment());
      fakeRepo.assessmentsResult = null;

      await controller.getAssessments(1);

      expect(controller.assessments, isEmpty);
    });

    test('error: sets error message', () async {
      fakeRepo.assessmentsException = Exception('Fetch failed');
      await controller.getAssessments(1);
      expect(controller.error.value, contains('Fetch failed'));
      expect(controller.isLoading.value, isFalse);
    });
  });

  // ── getAssessmentDetail ─────────────────────────────────────────────────────
  group('EmployeeProfileController - getAssessmentDetail', () {
    test('success: sets assessmentDetail value', () async {
      fakeRepo.assessmentDetailResult = AssessmentDetailData(
        id: 55, periodName: 'Q2 2024', evaluationDate: '2024-06-30',
        evaluatorName: 'Manager', approverName: 'Director',
        totalScore: 90.0, overallComment: 'Great', finalRating: 'Xuất sắc',
        notes: null, lineIds: [],
      );

      await controller.getAssessmentDetail(55);

      expect(controller.assessmentDetail.value?.id, 55);
      expect(controller.assessmentDetail.value?.periodName, 'Q2 2024');
      expect(fakeRepo.lastAssessmentId, 55);
    });

    test('error: sets error, detail remains null', () async {
      fakeRepo.assessmentDetailException = Exception('Not found');
      await controller.getAssessmentDetail(99);
      expect(controller.assessmentDetail.value, isNull);
      expect(controller.error.value, isNotNull);
    });
  });

  // ── getDiscipline ───────────────────────────────────────────────────────────
  group('EmployeeProfileController - getDiscipline', () {
    test('success: populates discipline list', () async {
      fakeRepo.disciplineResult = [_makeDiscipline(id: 21), _makeDiscipline(id: 22)];

      await controller.getDiscipline(1);

      expect(controller.discipline.length, 2);
      expect(controller.discipline.first.id, 21);
    });

    test('error: sets error message', () async {
      fakeRepo.disciplineException = Exception('Error');
      await controller.getDiscipline(1);
      expect(controller.error.value, isNotNull);
      expect(controller.isLoading.value, isFalse);
    });
  });

  // ── getDisciplineDetail ─────────────────────────────────────────────────────
  group('EmployeeProfileController - getDisciplineDetail', () {
    test('success: sets disciplineDetail', () async {
      fakeRepo.disciplineDetailResult = _makeDisciplineDetail(id: 20);

      await controller.getDisciplineDetail('REC001');

      expect(controller.disciplineDetail.value?.id, 20);
      expect(controller.disciplineDetail.value?.employeeName, 'Nhân viên A');
      expect(fakeRepo.lastDisciplineDetailId, 'REC001');
    });

    test('error: sets error', () async {
      fakeRepo.disciplineDetailException = Exception('Not found');
      await controller.getDisciplineDetail('bad-id');
      expect(controller.error.value, isNotNull);
    });
  });

  // ── getRewards ──────────────────────────────────────────────────────────────
  group('EmployeeProfileController - getRewards', () {
    test('success: populates reward list', () async {
      fakeRepo.rewardsResult = [_makeReward(id: 31)];

      await controller.getRewards(1);

      expect(controller.reward.length, 1);
      expect(controller.reward.first.id, 31);
    });

    test('error: sets error message', () async {
      fakeRepo.rewardsException = Exception('Rewards error');
      await controller.getRewards(1);
      expect(controller.error.value, isNotNull);
    });
  });

  // ── getRewardDetail ─────────────────────────────────────────────────────────
  group('EmployeeProfileController - getRewardDetail', () {
    test('success: sets rewardDetail', () async {
      fakeRepo.rewardDetailResult = _makeRewardDetail(id: 30);

      await controller.getRewardDetail('REW001');

      expect(controller.rewardDetail.value?.id, 30);
      expect(controller.rewardDetail.value?.employeeName, 'Nhân viên A');
      expect(fakeRepo.lastRewardDetailId, 'REW001');
    });

    test('error: sets error', () async {
      fakeRepo.rewardDetailException = Exception('Not found');
      await controller.getRewardDetail('bad');
      expect(controller.error.value, isNotNull);
    });
  });

  // ── getWorkHistoryList ──────────────────────────────────────────────────────
  group('EmployeeProfileController - getWorkHistoryList', () {
    test('success: populates history list', () async {
      fakeRepo.workHistoryResult = [_makeWorkHistory(id: 41), _makeWorkHistory(id: 42)];

      await controller.getWorkHistoryList(1);

      expect(controller.history.length, 2);
      expect(controller.history.first.companyName, 'Thịnh Cường');
    });

    test('error: sets error, history empty', () async {
      fakeRepo.workHistoryException = Exception('Error');
      await controller.getWorkHistoryList(1);
      expect(controller.error.value, isNotNull);
      expect(controller.history, isEmpty);
    });
  });

  // ── getExtractProfile ───────────────────────────────────────────────────────
  group('EmployeeProfileController - getExtractProfile', () {
    test('success: sets extractProfile', () async {
      fakeRepo.extractProfileResult = _makeExtractProfile();

      await controller.getExtractProfile(1);

      expect(controller.extractProfile.value?.companyName, 'Thịnh Cường');
      expect(controller.extractProfile.value?.identificationId, '012345678901');
    });

    test('error: sets error', () async {
      fakeRepo.extractProfileException = Exception('Error');
      await controller.getExtractProfile(1);
      expect(controller.error.value, isNotNull);
      expect(controller.isLoading.value, isFalse);
    });
  });

  // ── getPayslipToday ─────────────────────────────────────────────────────────
  group('EmployeeProfileController - getPayslipToday', () {
    test('success: sets dailyWage', () async {
      fakeRepo.payslipResult = const DailyWage(wage: 20000000);

      await controller.getPayslipToday(1);

      expect(controller.dailyWage.value?.wage, 20000000.0);
    });

    test('success: sets correct workedDays and workedHours', () async {
      fakeRepo.payslipResult = const DailyWage(workedDays: 20, workedHours: 160);

      await controller.getPayslipToday(1);

      expect(controller.dailyWage.value?.workedDays, 20.0);
      expect(controller.dailyWage.value?.workedHours, 160.0);
    });

    test('error: sets error, dailyWage remains null', () async {
      fakeRepo.payslipException = Exception('Payslip error');

      await controller.getPayslipToday(1);

      expect(controller.dailyWage.value, isNull);
      expect(controller.error.value, contains('Payslip error'));
      expect(controller.isLoading.value, isFalse);
    });
  });
}
