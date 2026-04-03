import AVFoundation
import Flutter
import Foundation

class MicrophonePermissionHandler {

    // MARK: - Check quyền microphone
    static func checkMicrophonePermission(result: @escaping FlutterResult) {
        // ✅ Luôn dùng AVAudioSession cho tất cả iOS versions
        let status = AVAudioSession.sharedInstance().recordPermission
        
        switch status {
        case .granted:
            result("authorized - Microphone permission granted")
        case .denied:
            result("denied - Microphone permission denied")
        case .undetermined:
            result("notDetermined - Microphone permission not requested yet")
        @unknown default:
            result("unknown - Unknown microphone permission status")
        }
    }

    // MARK: - Xin quyền microphone
    static func requestMicrophonePermission(result: @escaping FlutterResult) {
        let currentStatus = AVAudioSession.sharedInstance().recordPermission

        if currentStatus == .undetermined {
            // 🔥 Request permission
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                DispatchQueue.main.async {
                    // 🔥 Delay 500ms để iOS cập nhật permission state
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        if granted {
                            result("authorized - Microphone permission granted")
                        } else {
                            result("denied - Microphone permission denied by user")
                        }
                    }
                }
            }
        } else {
            // Đã có trạng thái rồi
            switch currentStatus {
            case .granted:
                result("already_granted - Microphone permission already granted")
            case .denied:
                result("already_denied - Microphone permission already denied")
            default:
                result("unknown - Unknown permission status")
            }
        }
    }

    // MARK: - Kiểm tra lần cài mới
    static func checkFreshInstall(result: @escaping FlutterResult) {
        let status = AVAudioSession.sharedInstance().recordPermission
        result(status == .undetermined)
    }
}
