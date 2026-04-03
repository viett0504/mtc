class ForgotPasswordResponse {
  final String? status;
  final String? message;
  final String? validateCode;

  ForgotPasswordResponse({
    this.status,
    this.message,
    this.validateCode,
  });

  factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) {
    final result = json['result'] ?? {};

    return ForgotPasswordResponse(
      status: result['status'],
      message: result['message'],
      validateCode: result['validate_code'],
    );
  }

  bool get isSuccess => status == 'success';
}
