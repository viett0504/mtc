import 'package:base_getx/config/injection/injection.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferenceSource {
  static PreferenceSource get call => Injection.locator();
  final SharedPreferences _sharedPreferences;

  PreferenceSource(this._sharedPreferences);

  // ================== Daily Wage Cache Keys ==================
  static const String _prefDailyWageCache = 'pref_daily_wage_cache';
  static const String _prefDailyWageCacheTime = 'pref_daily_wage_cache_time';

  // ================== User Base Keys ==================
  static const String _prefLoginState = 'pref_login_state';
  static const String _prefUserId = 'pref_user_id';
  static const String _prefSessionId = 'pref_session_id';
  static const String _prefAccessToken = 'pref_access_token';
//   static const String _prefUsername = 'pref_username';
  static const String _prefRegisterFace = 'pref_register_face';
//   static const String _prefPassword = 'pref_password';
  static const String _prefFcmToken = 'pref_fcm_token';
  static const String _prefUserImage = 'pref_user_image';
  static const String _prefFirstUseAI = 'pref_first_use_AI';
  static const String _prefPartnerId = 'pref_partner_id';
  static const String _prefUserLogin = 'pref_user_login';
  static const String _prefCompany = 'pref_company';

  // ================== User Role Keys ==================
  static const String _prefRoleAdminTS = 'pref_role_admin_ts';
  static const String _prefRoleAdminDXVT = 'pref_role_admin_dxvt';
  static const String _prefRoleAdminKT = 'pref_role_admin_kt';
  static const String _prefRoleAdminTD = 'pref_role_admin_td';
  static const String _prefRoleGroupViewPayroll = 'pref_role_group_view_payroll';
  static const String _prefRoleViewExtractProfile = 'pref_role_view_extract_profile';

  // ================== PUT Methods ==================
  Future<bool> putLoginState(bool isLogin) => _sharedPreferences.setBool(_prefLoginState, isLogin);

  Future<bool> putUserId(int uid) => _sharedPreferences.setInt(_prefUserId, uid);

  Future<bool> putSessionId(String sessionId) => _sharedPreferences.setString(_prefSessionId, sessionId);

  Future<bool> putAccessToken(String token) => _sharedPreferences.setString(_prefAccessToken, token);

//   Future<bool> putUsername(String username) => _sharedPreferences.setString(_prefUsername, username);

  Future<bool> putRegisterFace(bool registerFace) => _sharedPreferences.setBool(_prefRegisterFace, registerFace);

//   Future<bool> putPassword(String password) => _sharedPreferences.setString(_prefPassword, password);

  Future<bool> putFcmToken(String token) => _sharedPreferences.setString(_prefFcmToken, token);

  Future<bool> putUserImage(String base64) => _sharedPreferences.setString(_prefUserImage, base64);

  Future<bool> putFirstUseAI(bool firstUse) => _sharedPreferences.setBool(_prefFirstUseAI, firstUse);

  Future<bool> putPartnerId(int id) => _sharedPreferences.setInt(_prefPartnerId, id);

  Future<bool> putUserLogin(String user) => _sharedPreferences.setString(_prefUserLogin, user);

  Future<bool> putLocationCompany(String listCompany) => _sharedPreferences.setString(_prefCompany, listCompany);

  // ================== Role PUT Methods ==================
  Future<bool> putRoleAdminTS(bool value) => _sharedPreferences.setBool(_prefRoleAdminTS, value);

  Future<bool> putRoleAdminDXVT(bool value) => _sharedPreferences.setBool(_prefRoleAdminDXVT, value);

  Future<bool> putRoleAdminKT(bool value) => _sharedPreferences.setBool(_prefRoleAdminKT, value);

  Future<bool> putRoleAdminTD(bool value) => _sharedPreferences.setBool(_prefRoleAdminTD, value);

  Future<bool> putRoleGroupViewPayroll(bool value) => _sharedPreferences.setBool(_prefRoleGroupViewPayroll, value);

  Future<bool> putRoleViewExtractProfile(bool value) => _sharedPreferences.setBool(_prefRoleViewExtractProfile, value);

  // ================== GET Methods ==================
  bool get isLogin => _sharedPreferences.getBool(_prefLoginState) ?? false;

  int get userId => _sharedPreferences.getInt(_prefUserId) ?? -1;

  String get sessionId => _sharedPreferences.getString(_prefSessionId) ?? '';

  String get accessToken => _sharedPreferences.getString(_prefAccessToken) ?? '';

//   String get username => _sharedPreferences.getString(_prefUsername) ?? '';

  bool get registerFace => _sharedPreferences.getBool(_prefRegisterFace) ?? false;

//   String get password => _sharedPreferences.getString(_prefPassword) ?? '';

  String get fcmToken => _sharedPreferences.getString(_prefFcmToken) ?? '';

  String get userImage => _sharedPreferences.getString(_prefUserImage) ?? '';

  bool get firstUseAI => _sharedPreferences.getBool(_prefFirstUseAI) ?? true;

  int get partnerId => _sharedPreferences.getInt(_prefPartnerId) ?? 0;

  String get userLogin => _sharedPreferences.getString(_prefUserLogin) ?? '';

  String get listCompany => _sharedPreferences.getString(_prefCompany) ?? '';

  // ================== Role GET Methods ==================
  bool get roleAdminTS => _sharedPreferences.getBool(_prefRoleAdminTS) ?? false;

  bool get roleAdminDXVT => _sharedPreferences.getBool(_prefRoleAdminDXVT) ?? false;

  bool get roleAdminKT => _sharedPreferences.getBool(_prefRoleAdminKT) ?? false;

  bool get roleAdminTD => _sharedPreferences.getBool(_prefRoleAdminTD) ?? false;

  bool get roleGroupViewPayroll => _sharedPreferences.getBool(_prefRoleGroupViewPayroll) ?? false;

  bool get roleViewExtractProfile => _sharedPreferences.getBool(_prefRoleViewExtractProfile) ?? false;

  // ================== REMOVE Methods ==================
  Future<void> removeLoginState() async => await _sharedPreferences.remove(_prefLoginState);

  Future<void> removeAccessToken() async => await _sharedPreferences.remove(_prefAccessToken);

  Future<void> removeUserLogin() async => await _sharedPreferences.remove(_prefUserLogin);

  Future<void> removeUserId() async => await _sharedPreferences.remove(_prefUserId);

//   Future<void> removeUsername() async => await _sharedPreferences.remove(_prefUsername);

  Future<void> removeSession() async => await _sharedPreferences.remove(_prefSessionId);

  Future<void> removeFcmToken() async => await _sharedPreferences.remove(_prefFcmToken);

  Future<void> removeRegisterFace() async => await _sharedPreferences.remove(_prefRegisterFace);

//   Future<void> removePassword() async => await _sharedPreferences.remove(_prefPassword);

  Future<void> removeUserImage() async => await _sharedPreferences.remove(_prefUserImage);

  Future<void> removeFirstUseAI() async => await _sharedPreferences.remove(_prefFirstUseAI);

  Future<void> removePartnerId() async => await _sharedPreferences.remove(_prefPartnerId);

  Future<void> removeCompany() async => await _sharedPreferences.remove(_prefCompany);

  // ================== CLEAR ROLES ==================
  Future<void> clearAllRoles() async {
    await Future.wait([
      _sharedPreferences.remove(_prefRoleAdminTS),
      _sharedPreferences.remove(_prefRoleAdminDXVT),
      _sharedPreferences.remove(_prefRoleAdminKT),
      _sharedPreferences.remove(_prefRoleAdminTD),
      _sharedPreferences.remove(_prefRoleGroupViewPayroll),
      _sharedPreferences.remove(_prefRoleViewExtractProfile),
    ]);
  }

  // ================== Daily Wage Cache PUT ==================
  Future<bool> putDailyWageCache(String jsonData) => _sharedPreferences.setString(_prefDailyWageCache, jsonData);

  Future<bool> putDailyWageCacheTime(String time) => _sharedPreferences.setString(_prefDailyWageCacheTime, time);

  // ================== Daily Wage Cache GET ==================
  String get dailyWageCache => _sharedPreferences.getString(_prefDailyWageCache) ?? '';

  String get dailyWageCacheTime => _sharedPreferences.getString(_prefDailyWageCacheTime) ?? '';

  // ================== Daily Wage Cache REMOVE ==================
  Future<void> removeDailyWageCache() async => await _sharedPreferences.remove(_prefDailyWageCache);

  Future<void> removeDailyWageCacheTime() async => await _sharedPreferences.remove(_prefDailyWageCacheTime);

  // ================== CLEAR ALL - Full Logout ==================
  /// Xóa toàn bộ dữ liệu user khi logout (bao gồm cả password và cache)
  Future<void> clearOnLogout() async {
    await Future.wait([
      removeLoginState(),
      removeAccessToken(),
      removeUserLogin(),
      removeUserId(),
      removeSession(),
      removeFcmToken(),
      removeRegisterFace(),
      removeUserImage(),
      removePartnerId(),
      removeCompany(),
      removeDailyWageCache(),
      removeDailyWageCacheTime(),
      clearAllRoles(),
    ]);
  }

  // ================== CLEAR CACHE ONLY ==================
  /// Chỉ xóa cache mà không xóa dữ liệu user
  Future<void> clearCacheOnly() async {
    await Future.wait([
      removeDailyWageCache(),
      removeDailyWageCacheTime(),
    ]);
  }

  // ================== UTILITY METHODS ==================
  /// Kiểm tra xem có dữ liệu user đã lưu hay không
  bool get hasUserData => userId != -1 && accessToken.isNotEmpty;

  /// Kiểm tra xem có cache daily wage hay không
  bool get hasDailyWageCache => dailyWageCache.isNotEmpty;

  /// Reset về trạng thái mặc định (giữ lại một số settings nếu cần)
  Future<void> resetToDefault() async {
    final shouldKeepFirstUseAI = !firstUseAI; // Nếu đã dùng AI rồi thì giữ lại

    await clearOnLogout();

    // Khôi phục lại trạng thái first use AI nếu cần
    if (shouldKeepFirstUseAI) {
      await putFirstUseAI(false);
    }
  }
}
