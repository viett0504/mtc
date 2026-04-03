abstract class AppConstants {
  static const String appTitle = 'My Thịnh Cường';

  // Networking and APIs
  static const String subDomain = String.fromEnvironment('SUB_DOMAIN', defaultValue: 'hrm');
  static const String db = String.fromEnvironment('DB_NAME', defaultValue: 'hrm');

//   static const String subDomain = String.fromEnvironment('SUB_DOMAIN', defaultValue: 'hrmtest');
//   static const String db = String.fromEnvironment('DB_NAME', defaultValue: 'hrm_uat_v5_09_02_2026');

//   static const String subDomain = String.fromEnvironment('SUB_DOMAIN', defaultValue: '192.168.4.110');
//   static const String db = String.fromEnvironment('DB_NAME', defaultValue: 'staging_hrm_uat_v5_16_12_v4');
//   static const String baseUrl = 'http://$subDomain:8088/';

  static const String baseUrl = 'https://$subDomain.thinhcuong.vn/';
  // static const String baseUrl = 'http://192.168.4.62:8000';

  //
  static const String baseImageUrl = 'https://$subDomain.thinhcuong.vn';
  static const String cmsBaseUrl = 'https://cms.thinhcuong.vn';

  static const String defaultApiKey = 'YOUR_API_KEY';
  static const String authenApi = '/api/jwt/oauth/token';

  // Storage and Databases
  static const String appTableName = 'app_table';
  static const String databaseName = 'app_database.db';
}
