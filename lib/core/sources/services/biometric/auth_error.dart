/// Các loại lỗi sinh trắc học
enum BiometricErrorType {
  hardwareNotAvailable, // Không có phần cứng
  notEnrolledInSettings, // Chưa bật trong Cài đặt
  lockedOut, // Bị khóa tạm thời
  permanentlyLockedOut, // Bị khóa vĩnh viễn
  userCanceled, // Người dùng hủy
  passcodeNotSet, // Chưa thiết lập mật khẩu thiết bị
  biometricNotRecognized, // Không nhận diện được
  unknown, // Lỗi không xác định
}
