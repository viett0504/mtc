class FaceRegistrationResponse {
  final int code;
  final String message;
  final FaceData? data;

  FaceRegistrationResponse({
    required this.code,
    required this.message,
    this.data,
  });

  factory FaceRegistrationResponse.fromJson(Map<String, dynamic> json) {
    return FaceRegistrationResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? FaceData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
      'data': data?.toJson(),
    };
  }

  @override
  String toString() {
    return 'FaceRegistrationResponse(code: $code, message: $message, data: $data)';
  }
}

class FaceData {
  final String imageUrl;
  final bool faceIdRegistered;

  FaceData({
    required this.imageUrl,
    required this.faceIdRegistered,
  });

  factory FaceData.fromJson(Map<String, dynamic> json) {
    return FaceData(
      imageUrl: json['imageUrl'] ?? '',
      faceIdRegistered: json['faceIdRegistered'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imageUrl': imageUrl,
      'faceIdRegistered': faceIdRegistered,
    };
  }

  @override
  String toString() {
    return 'FaceData(imageUrl: $imageUrl, faceIdRegistered: $faceIdRegistered)';
  }
}
