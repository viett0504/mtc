class FaceTrackingState {
  final double? headYaw;
  final double? headPitch;
  final double? headRoll;
  final double? leftEyeOpen;
  final double? rightEyeOpen;
  final DateTime timestamp;
  final bool isAndroid;

  FaceTrackingState({
    this.headYaw,
    this.headPitch,
    this.headRoll,
    this.leftEyeOpen,
    this.rightEyeOpen,
    required this.timestamp,
    this.isAndroid = false,
  });

  bool get isFacingForward {
    if (headYaw == null) return false;
    final threshold = isAndroid ? 25.0 : 12.0;
    return headYaw!.abs() < threshold;
  }

  bool get isTurnedLeft {
    if (headYaw == null) return false;
    final threshold = isAndroid ? -10.0 : -15.0;
    return headYaw! < threshold;
  }

  bool get isTurnedRight {
    if (headYaw == null) return false;
    final threshold = isAndroid ? 10.0 : 15.0;
    return headYaw! > threshold;
  }

  bool get hasNaturalMovement {
    if (headYaw == null || headPitch == null || headRoll == null) return false;
    return headYaw!.abs() < 10 && headPitch!.abs() < 10 && headRoll!.abs() < 10;
  }

  // THÊM: Kiểm tra mắt mở
  bool get bothEyesOpen {
    if (leftEyeOpen == null || rightEyeOpen == null) return false;
    return leftEyeOpen! > 0.4 && rightEyeOpen! > 0.4;
  }

  // THÊM: Kiểm tra mắt nhắm
  bool get bothEyesClosed {
    if (leftEyeOpen == null || rightEyeOpen == null) return false;
    return leftEyeOpen! < 0.2 && rightEyeOpen! < 0.2;
  }
}
