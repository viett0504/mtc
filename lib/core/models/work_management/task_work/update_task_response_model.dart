class UpdateTaskResultModel {
  final String status;
  final String message;

  UpdateTaskResultModel({
    required this.status,
    required this.message,
  });

  factory UpdateTaskResultModel.fromJson(Map<String, dynamic> json) {
    return UpdateTaskResultModel(
      status: json['status'] ?? '',
      message: json['message'] ?? '',
    );
  }
}
