import Flutter
import UIKit

/// Handler xử lý việc điều chỉnh độ sáng màn hình iOS
class BrightnessChannelHandler {
    private static var originalBrightness: CGFloat = UIScreen.main.brightness

    static func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setMaxBrightness":
            setMaxBrightness(result: result)
        case "restoreBrightness":
            restoreBrightness(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    /// Ghi nhớ độ sáng hiện tại và tăng lên tối đa
    private static func setMaxBrightness(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            originalBrightness = UIScreen.main.brightness
            UIScreen.main.brightness = 1.0
            result(true)
        }
    }

    /// Khôi phục độ sáng ban đầu
    private static func restoreBrightness(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            UIScreen.main.brightness = originalBrightness
            result(true)
        }
    }
}

