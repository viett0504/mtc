import 'dart:io';

class FaceCheckinConstants {
  // ----------------- Platform-specific -----------------
  static bool get isAndroid => Platform.isAndroid;
  static bool get isIOS => Platform.isIOS;

  // ----------------- Face Detection Options -----------------
  static const double minFaceSizeAndroid = 0.05;
  static const double minFaceSizeIOS = 0.15;

  // ----------------- Face Quality Thresholds (live preview) -----------------
  static const double minFacePixelSizeAndroid = 45.0;
  static const double minFacePixelSizeIOS = 100.0;

  static const double maxYawAndroid = 80.0;
  static const double maxYawIOS = 50.0;

  static const double maxRollAndroid = 70.0;
  static const double maxRollIOS = 40.0;

  static const double maxPitchAndroid = 70.0;
  static const double maxPitchIOS = 40.0;

  static const double facingForwardThresholdAndroid = 35.0;
  static const double facingForwardThresholdIOS = 12.0;

  static const double turnLeftThresholdAndroid = -18.0;
  static const double turnLeftThresholdIOS = -15.0;

  static const double turnRightThresholdAndroid = 18.0;
  static const double turnRightThresholdIOS = 15.0;

  static const double warningYawThresholdAndroid = 35.0;
  static const double warningYawThresholdIOS = 25.0;

  // ----------------- Liveness & Anti-spoofing -----------------
  static const int faceHistorySize = 10;
  static const int headMovementHistorySize = 15;
  static const int minHistoryForVariance = 10;

  static const double minHeadMovementStdDev = 0.5;
  static const int frozenFrameThreshold = 12;

  static const double suspiciousUniformChangeMin = 3.0;
  static const double suspiciousUniformChangeMax = 12.0;
  static const double uniformChangeTolerance = 2.0;

  static const double tooFastMovementThreshold = 40.0;

  // Blink detection
  static const int eyeHistorySize = 30;
  static const int minFramesForBlinkPattern = 4;
  static const int minFramesForExtendedCheck = 6;

  // ----------------- Timing & Duration -----------------
  static const Duration validationInterval = Duration(milliseconds: 300);
  static const Duration noFaceTimeoutCheck = Duration(seconds: 2);
  static const Duration challengeTimeout = Duration(seconds: 10);
  static const Duration locationCacheValidDuration = Duration(seconds: 30);
  static const int autoCaptureCountdownSeconds = 3;

  // ----------------- Image Processing -----------------
  static const int maxImageWidthDownsample = 1600;
  static const int finalImageSize = 1080; // square
  static const int jpegQualityDownsampled = 85;
  static const int jpegQualityFinal = 92;

  // Crop margin ratio
  static const double faceCropExpandRatio = 0.3;

  // ----------------- Face Quality Check (Captured Photo) -----------------
  static const double capturedMinFaceSizeAndroid = 60.0;
  static const double capturedMinFaceSizeIOS = 100.0;

  static const double capturedMaxYawAndroid = 60.0;
  static const double capturedMaxYawIOS = 45.0;

  static const double capturedMaxRollAndroid = 45.0;
  static const double capturedMaxRollIOS = 35.0;

  static const double capturedMaxPitchAndroid = 45.0;
  static const double capturedMaxPitchIOS = 35.0;
}
