enum StatusFace {
  notRegister('not_register', 'Nhân viên chưa đăng ký'),
  notRecognize('not_recognize', 'Không nhận ra khuôn mặt'),
  success('success', 'Nhận diện thành công'),
  notAllow('not_allow', 'Bạn đang không đứng trong phạm vi chấm công');

  final String key;
  final String title;

  const StatusFace(this.key, this.title);

  static StatusFace? fromKey(String key) {
    return StatusFace.values.firstWhere(
      (e) => e.key == key,
      orElse: () => StatusFace.notRecognize, // fallback nếu không khớp
    );
  }
}

class FaceRecognitionResult {
  final String flag;

  FaceRecognitionResult({required this.flag});

  factory FaceRecognitionResult.fromJson(Map<String, dynamic> json) {
    return FaceRecognitionResult(flag: json['flag'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'flag': flag};
  }

  StatusFace? get status => StatusFace.fromKey(flag);
}
