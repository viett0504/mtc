class LivenessCheckException implements Exception {
  final String message;
  LivenessCheckException(this.message);
  @override
  String toString() => message;
}
