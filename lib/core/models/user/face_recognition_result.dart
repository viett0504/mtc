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
  final String? flag;

  FaceRecognitionResult({this.flag});

  factory FaceRecognitionResult.fromJson(Map<String, dynamic> json) {
    return FaceRecognitionResult(flag: json['flag'] as String?);
  }

  Map<String, dynamic> toJson() => {'flag': flag};

  StatusFace? get status =>
      flag == null ? null : StatusFace.fromKey(flag!); // ✅ check null
}

