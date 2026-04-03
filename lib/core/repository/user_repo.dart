import 'dart:io';

import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/config/network/dio_manager.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/employee_profile/assessment_model.dart';
import 'package:base_getx/core/models/employee_profile/discipline_model.dart';
import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/extract_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/job_description_model.dart';
import 'package:base_getx/core/models/employee_profile/reward_model.dart';
import 'package:base_getx/core/models/employee_profile/work_history_model.dart';
import 'package:base_getx/core/models/payslip/payslip.dart';
import 'package:base_getx/core/models/user/device_info_data.dart';
import 'package:base_getx/core/models/user/forgot_password_request.dart';
import 'package:base_getx/core/models/user/forgot_password_response.dart';
import 'package:base_getx/core/models/user/reset_password_request.dart';
import 'package:base_getx/core/models/user/reset_password_response.dart';
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/core/sources/local/preference_source.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/core/sources/services/biometric/flutter_secure_storage.dart';
import 'package:base_getx/utils/extensions/device_os_info.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';

class UserRepository {
  // --- HẰNG SỐ (CONSTANTS) ---
  static const _queryUserInfo =
      '{name,code,work_email,insurance_id,ethnicity,religion,date_identification,place_identification,corp_joining_date,regular_address,passport_id,mobile_phone,work_phone, address_home_id{id, street},place_of_origin, address_id{id, name}, work_location_id{id, name, location_number}, first_contract_date, resource_calendar_id{name, hours_per_day}, vat, private_email, bank_account_id, marital, country_id{id, name}, identification_id, passport_id, gender, birthday, place_of_birth, children, other_dependant, certificate, study_field, study_school, relative_ids{contact_id{id, name}, type, relative_mobile}, employee_type, contract_id{id, name}, job_id{id, name}, grade_id, rank_id{id, name}, next_rank_id{id, name}, role_id{id, name}, image_1920}';
  static const _queryUserCheckChangePass =
      '{name,user_id{id, change_password_time, must_change_password, lock_change_password_time}}';
  static const _defaultGraphLimit = 30000;
  static const _endpointEmployee = '/api/hr.employee/';
  static const _defaultChangePassDb = 'hrm';

  // --- KHAI BÁO DEPENDENCY (IOC) ---
  UserRepository();
  static UserRepository get call => Injection.locator<UserRepository>();
  PreferenceSource get _preferenceSource => Injection.locator<PreferenceSource>();
  ApiService get _apiService => ApiService.call();

  // --- GETTERS ĐƠN GIẢN ---
  bool get isLogin => _preferenceSource.isLogin && accessToken.isNotEmpty;
  String get accessToken => _preferenceSource.accessToken;
//   String get userName => _preferenceSource.username;
//   String get password => _preferenceSource.password;
  int get partnerId => _preferenceSource.partnerId;
  String get userLogin => _preferenceSource.userLogin;
  int get userId => _preferenceSource.userId;
  String get userImg => _preferenceSource.userImage;
  bool get roleKeyAdminDxvt => _preferenceSource.roleAdminDXVT;
  bool get roleKeyAdminKt => _preferenceSource.roleAdminKT;
  bool get roleKeyAdminTd => _preferenceSource.roleAdminTD;
  bool get roleKeyAdminTs => _preferenceSource.roleAdminTS;
  bool get roleGroupViewPayroll => _preferenceSource.roleGroupViewPayroll;
  bool get roleViewExtractProfile => _preferenceSource.roleViewExtractProfile;

  // --- SETTERS GỌN GÀNG ---
  Future<bool> setLoginState(bool isLogin) => _preferenceSource.putLoginState(isLogin);
  Future<bool> setAccessToken(String token) => _preferenceSource.putAccessToken(token);
  Future<bool> setUserId(int id) => _preferenceSource.putUserId(id);
  Future<bool> setUserImage(String img) => _preferenceSource.putUserImage(img);
  Future<bool> setRoleKeyAdminDxvt(bool role) => _preferenceSource.putRoleAdminDXVT(role);
  Future<bool> setRoleKeyAdminKt(bool role) => _preferenceSource.putRoleAdminKT(role);
  Future<bool> setRoleKeyAdminTd(bool role) => _preferenceSource.putRoleAdminTD(role);
  Future<bool> setRoleKeyAdminTs(bool role) => _preferenceSource.putRoleAdminTS(role);
  Future<bool> setRoleGroupViewPayroll(bool role) => _preferenceSource.putRoleGroupViewPayroll(role);
  Future<bool> setRoleViewExtractProfile(bool role) => _preferenceSource.putRoleViewExtractProfile(role);

  // --- HELPER CHO DIO ---

  /// Cấu hình Dio client cơ bản với Authorization header.
  Dio get _authorizedDioClient {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    dio.interceptors.addAll([
      LoggingInterceptor(),
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = accessToken;
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    ]);
    return dio;
  }

  // --- LOGIC CHÍNH: LOGIN, GET DEVICE INFO, GET USER INFO, CHANGE PASS ---

  Future<void> login(
    String username,
    String password, {
    String db = AppConstants.db,
  }) async {
    try {
      // 1. Lấy FCM token
      String? fcmToken = _preferenceSource.fcmToken;
      if (fcmToken.isEmpty) {
        debugPrint("[LOGIN] Getting new FCM token...");
        try {
          fcmToken = await FirebaseMessaging.instance.getToken();
          if (fcmToken != null && fcmToken.isNotEmpty) {
            await _preferenceSource.putFcmToken(fcmToken);
            debugPrint("[FCM] Token stored: ${fcmToken.substring(0, 20)}...");
          }
        } catch (e) {
          debugPrint("[FCM] Error: $e");
          // Không throw - FCM không quan trọng lắm
        }
      }

      // 2. Lấy device info
      final info = await DeviceInfoService().getDeviceOSInfo();
      debugPrint(
        "[DEVICE] Info: ${info.deviceId}, OS: ${info.osName}  osVersion:${info.osVersion} deviceName:${info.deviceName} model:${info.model}",
      );

      // 3. Gọi API login
      final userLogin = await _apiService.login(
        username,
        password,
        db,
        deviceToken: fcmToken,
        deviceInfo: info.deviceId,
        os: info.osName,
        osVersion: info.osVersion,
        deviceName: info.deviceName,
        model: info.model,
      );

      // 4. Lưu thông tin (KHÔNG lưu password)
      await Future.wait([
        setLoginState(true),
        setAccessToken(userLogin.accessToken),
        setUserId(userLogin.employeeId),
        _preferenceSource.putPartnerId(userLogin.partnerId),
        _preferenceSource.putRegisterFace(userLogin.registerFace ?? false),
        _preferenceSource.putUserLogin(UserLogin.userLoginToJson(userLogin)),
        // Roles
        setRoleKeyAdminDxvt(userLogin.roleKeyAdminDxvt ?? false),
        setRoleKeyAdminKt(userLogin.roleKeyAdminKt ?? false),
        setRoleKeyAdminTd(userLogin.roleKeyAdminTd ?? false),
        setRoleKeyAdminTs(userLogin.roleKeyAdminTs ?? false),
        setRoleGroupViewPayroll(userLogin.roleGroupViewPayroll ?? false),
        setRoleViewExtractProfile(userLogin.roleViewExtractProfile ?? false),

        //Lưu lại thông tin đăng nhập, cải thiện sẽ sử dụng Secure Storage 256
        SecureStorageService.instance.saveCredentials(
          username: username,
          password: password,
        ),
      ]);

      try {
        final user = await getUserInfo();
        if (user.image1920 != null) {
          await setUserImage(user.image1920!);
        }
      } catch (e) {
        debugPrint("[USER] Failed to load user info: $e");
        // Không throw - cho phép login thành công
      }
    } catch (e) {
      // Clear dữ liệu nếu login fail
      await _preferenceSource.clearOnLogout();
      rethrow;
    }
  }

  Future<User> getUserInfo() async {
    final res = await _authorizedDioClient.get(
      '$_endpointEmployee$userId',
      queryParameters: {'query': _queryUserInfo},
    );
    return User.fromJson(res.data);
  }

  Future<UserCheckChangePassword> getUserInfoCheckChangePassword() async {
    final res = await _authorizedDioClient.get(
      '$_endpointEmployee$userId',
      queryParameters: {'query': _queryUserCheckChangePass},
    );
    return UserCheckChangePassword.fromJson(res.data);
  }

  Future<dynamic> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
    String? db,
  }) async {
    return _apiService.changePassword(
      currentPassword,
      newPassword,
      confirmPassword,
      db ?? _defaultChangePassDb,
    );
  }

  Future<GraphResponse?> getGraphDataCustom(page, offset, employeeId) async {
    try {
      final result = await _apiService.getGraphDataCustom(
        page: page,
        limit: _defaultGraphLimit,
        offset: offset,
        employeeId: employeeId,
      );
      return result.data == null ? null : result;
    } catch (e) {
      debugPrint("[GRAPH] Lỗi Parse getGraphData: $e");
      return null;
    }
  }

  Future<GraphResponse?> getGraphDataCustomParent(page, offset) async {
    try {
      final result = await _apiService.getGraphDataCustomParent(
        page: page,
        limit: _defaultGraphLimit,
        offset: offset,
      );
      return result.data == null ? null : result;
    } catch (e) {
      debugPrint("[GRAPH] Lỗi Parse getGraphDataCustomParent: $e");
      return null;
    }
  }

  Future<String?> getJobDescription(int? userId) async {
    try {
      final result = await _apiService.getJobDescription(userId);

      if (result is Map<String, dynamic> && result.containsKey('job_description')) {
        return result['job_description'] as String?;
      }

      return 'Khong co du lieu';
    } catch (e, stack) {
      debugPrint("[JOB] Lỗi getJobDescription: $e\n$stack");
      return 'Khong co du lieu';
    }
  }

  Future<ForgotPasswordResponse> requestForgotPassword({
    required String login,
    required String identificationId,
  }) async {
    final info = await DeviceInfoService().getDeviceOSInfo();

    final bodyForgotPassword = ForgotPasswordRequest(
      login: login,
      identificationId: identificationId,
      deviceInfo: info.deviceId,
      os: info.osName,
      osVersion: info.osVersion,
      deviceName: info.deviceName,
      model: info.model,
    );

    final json = await _apiService.requestForgotPassword(
      bodyForgotPassword.toJson(),
    );

    return ForgotPasswordResponse.fromJson(json);
  }

  /// 2. Đặt lại mật khẩu
  Future<ResetPasswordResponse> resetPassword({
    required String validateCode,
    required String newPassword,
  }) async {
    final bodyResetPasswordRequest = ResetPasswordRequest(
      validateCode: validateCode,
      newPassword: newPassword,
    );

    final json = await _apiService.resetPassword(
      bodyResetPasswordRequest.toJson(),
    );

    return ResetPasswordResponse.fromJson(json);
  }

  Future<EmployeeInfor?> getEmployeeInfo(int employeeId) async {
    try {
      final body = {
        'employee_id': employeeId
      };
      final result = await _apiService.getEmployeeInfo(body);

      return result.result.data;
    } catch (e) {
      return null;
    }
  }
  Future<ReportData?> getEmployeeReport(int employeeId) async {
    try {
      final body = {
        'employee_id': employeeId
      };
      final result = await _apiService.getEmployeeReport(body);

      return result.result?.data;
    } catch (e) {
      return null;
    }
  }
  Future<List<AssessmentDatum>?> getAssessments(int employeeId) async {
    final body = {
      'employee_id': employeeId
    };
    final result = await _apiService.getAssessments(body);

    return result.result?.data ?? <AssessmentDatum>[];
  }

  Future<AssessmentDetailData?> getAssessmentDetail(int assessmentId) async {
    final body = {
      'assessment_id': assessmentId
    };
    final result = await _apiService.getAssessmentDetail(body);
    return result.result?.data;
  }
  Future<List<DisciplineDatum>?> getDiscipline(int employeeid) async {
    final body = {
      'employee_id': employeeid
    };
    final result = await _apiService.getDiscipline(body);
    return result.result?.data ?? <DisciplineDatum>[];
  }
  Future<DisciplineDetailData?> getDisciplineDetail(String id) async {
    final body = {
      'id': id
    };
    final result = await _apiService.getDisciplineDetail(body);
    return result.result?.data;
  }


  Future<List<RewardDatum>?> getRewards(int employeeid) async {
    final body = {
      'employee_id': employeeid
    };
    final result = await _apiService.getRewards(body);
    return result.result?.data ?? <RewardDatum>[];
  }

  Future<RewardDetailData?> getRewardDetail(String? id) async {
    final body = {
      'id': id
    };
    final result = await _apiService.getRewardDetail(body);
    return result.result?.data;
  }
  Future<List<WorkHistoryDatum>?> getWorkHistoryList(int employeeid) async {
    final body = {
      'employee_id': employeeid
    };
    final result = await _apiService.getWorkHistoryList(body);
    return result.result?.data ?? <WorkHistoryDatum>[];
  }
  Future<ExtractProfileDatum?> getExtractProfile(int employeeid) async {
    final body = {
      'employee_id': employeeid
    };
    final result = await _apiService.getExtractProfile(body);
    return result.result?.data;
  }
  Future<String?> getJobDescriptionEmployee(int employeeid) async {
    final body = {
      'employee_id': employeeid
    };
    final result = await _apiService.getJobDescriptionEmployee(body);
    return result.result?.data;
  }

  Future<DailyWage> getPayslipEmployee(int employeeId) async {
    final result = await ApiService.call().getPayslipToDay(employeeId);
    if (result is Map<String, dynamic>) {
      try {
        final dailyWage = DailyWage.fromJson(result);
        return dailyWage;
      } catch (e) {
        debugPrint('Lỗi parse DailyWage: $e');
      }
    }
    return const DailyWage();
  }

}
