class FaceDetectionException implements Exception {
  final String message;
  FaceDetectionException(this.message);
  @override
  String toString() => message;
}
