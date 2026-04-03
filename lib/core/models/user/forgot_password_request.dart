// forgot_password_request.dart

class ForgotPasswordRequest {
  final String login;
  final String identificationId;
  final String deviceInfo;
  final String os;
  final String osVersion;
  final String deviceName;
  final String model;

  ForgotPasswordRequest({
    required this.login,
    required this.identificationId,
    required this.deviceInfo,
    required this.os,
    required this.osVersion,
    required this.deviceName,
    required this.model,
  });

  /// Chuyển đối tượng này thành Map để gửi qua API (JSON Body)
  Map<String, dynamic> toJson() {
    return {
      'login': login,
      'identification_id': identificationId,
      'device_info': deviceInfo,
      'os': os,
      'os_version': osVersion,
      'device_name': deviceName,
      'model': model,
    };
  }
}
