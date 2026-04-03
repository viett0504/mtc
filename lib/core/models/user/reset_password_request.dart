// reset_password_request.dart

class ResetPasswordRequest {
  final String validateCode;
  final String newPassword;

  ResetPasswordRequest({
    required this.validateCode,
    required this.newPassword,
  });

  /// Chuyển đối tượng này thành Map để gửi qua API (JSON Body)
  Map<String, dynamic> toJson() {
    return {
      'validate_code': validateCode,
      'new_password': newPassword,
    };
  }
}
