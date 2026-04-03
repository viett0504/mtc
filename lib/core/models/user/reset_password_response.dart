class ResetPasswordResponse {
  final String? status;
  final String? message;

  ResetPasswordResponse({this.status, this.message});

  factory ResetPasswordResponse.fromJson(Map<String, dynamic> json) {
    final result = json['result'] as Map<String, dynamic>? ?? {};

    return ResetPasswordResponse(
      status: result['status'],
      message: result['message'],
    );
  }

  bool get isSuccess => status == 'success';
}
