/// Các loại xác thực sinh trắc học theo platform
enum BiometricAuthType {
  // iOS
  faceID, // Face ID (iPhone X trở lên)
  touchID, // Touch ID (iPhone có nút Home)

  // Android
  fingerprint, // Vân tay (Android)

  // Common
  notSupported, // Không hỗ trợ
  notEnrolled, // Chưa đăng ký
}
