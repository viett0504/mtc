class FaceMessages {
  // Common / Initial state
  static const String bringFaceIntoFrame = 'Đưa khuôn mặt vào khung hình';
  static const String noFaceDetected = 'Không phát hiện khuôn mặt';
  static const String keepFaceInFrame = 'Giữ khuôn mặt trong khung';
  static const String onlyOneFaceAllowed = 'Chỉ được có 1 khuôn mặt';
  static const String lookStraightAtCamera = 'Nhìn thẳng vào camera';
  static const String faceTooSmall = 'Đưa mặt gần camera hơn';
  static const String faceTurnedAway = 'Quay mặt về phía camera';
  static const String faceTooTilted = 'Giữ đầu thẳng';
  static const String lookAtCamera = 'Nhìn về phía camera';
  static const String eyesNotDetected = 'Không phát hiện được mắt - Đưa mặt gần hơn';
  static const String pleaseOpenEyes = 'Vui lòng mở to mắt';

  // Liveness challenge
  static const String blinkOnce = 'Chớp mắt 1 lần';
  static const String greatNowDoAction = 'Tuyệt! Bây giờ';
  static const String holdStillCapturingIn = 'Quay mặt về phía camera và giữ yên! Chụp sau';
  static const String capturingPhoto = 'Đang chụp...';
  static const String detectingFace = 'Đang phát hiện khuôn mặt...';
  static const String finalizingImage = 'Đang hoàn thiện...';

  // Error & Warning
  static const String faceLost = 'Mất khuôn mặt - Vui lòng thử lại';
  static const String cheatDetected = 'Phát hiện gian lận - Vui lòng thử lại';
  static const String challengeTimeout = 'Hết thời gian - Vui lòng thử lại';
  static const String pleaseTryAgain = 'Vui lòng thử lại';

  // Blink guidance
  static const String blinkInstructionCloseEyes = 'Chớp mắt 1 lần (nhắm mắt ✓, giờ mở mắt ra)';
  static const String blinkInstructionOpenEyes = 'Chớp mắt 1 lần (đang mở mắt, giờ nhắm lại)';

  // Initialization error
  static const String initFailed = 'Không thể khởi tạo. Vui lòng kiểm tra GPS và thử lại';

  // Captured photo validation errors (for snackbar/guide)
  static const String capturedFaceTooSmallTitle = 'Khuôn mặt quá nhỏ';
  static const String capturedFaceTooSmallGuide =
      '• Đưa mặt gần camera hơn\n• Khuôn mặt cần chiếm ít nhất 1/3 khung hình';

  static const String capturedBadAngleTitle = 'Góc chụp không phù hợp';
  static const String capturedBadAngleGuide =
      '• Quay mặt về phía camera\n• Được phép hơi nghiêng, không cần thẳng hoàn toàn';

  static const String capturedNoFaceTitle = 'Không phát hiện khuôn mặt';
  static const String capturedNoFaceGuide = '• Đưa mặt vào giữa khung tròn\n• Đảm bảo đủ ánh sáng';

  // Security snackbar
  static const String securityAlertTitle = 'Cảnh báo bảo mật';
  static const String securityAlertMessage = 'Hệ thống phát hiện hành vi bất thường. Vui lòng sử dụng khuôn mặt thật.';
}
