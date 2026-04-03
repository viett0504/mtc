import CoreLocation  // Cần thiết cho Location Channel nếu LocationHandler sử dụng nó
import Flutter
import UIKit

// Đảm bảo LocationHandler là một thuộc tính của AppDelegate
// để giữ CLLocationManager tồn tại.
@main
@objc class AppDelegate: FlutterAppDelegate {

    lazy var locationHandler = LocationPermissionHandler()

    private var screenshotProtectorPlugin: ScreenshotProtectorPlugin?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        guard let controller = window?.rootViewController as? FlutterViewController else {
            return super.application(application, didFinishLaunchingWithOptions: launchOptions)
        }

        // --- 1. Camera Channel Setup ---
        setupCameraChannel(with: controller)

        // --- 2. Location Channel Setup ---
        setupLocationChannel(with: controller)

        // --- 2. Mic Channel Setup ---
        setupMicrophoneChannel(with: controller)

        // Khởi tạo Screenshot Protector Plugin
        screenshotProtectorPlugin = ScreenshotProtectorPlugin(
            messenger: controller.binaryMessenger,
            window: window
        )

        setupBrightnessChannel(with: controller)

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    override func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        return .allButUpsideDown  // Hoặc .all nếu muốn hỗ trợ tất cả
    }

    /// Cấu hình Flutter Method Channel cho các quyền liên quan đến Camera
    private func setupCameraChannel(with controller: FlutterViewController) {
        let cameraChannel = FlutterMethodChannel(
            name: "camera_permission_checker",
            binaryMessenger: controller.binaryMessenger
        )

        cameraChannel.setMethodCallHandler { (call, result) in
            switch call.method {
            case "checkCameraPermission":
                CameraPermissionHandler.checkCameraPermission(result: result)
            case "requestCameraPermission":
                CameraPermissionHandler.requestCameraPermission(result: result)
            case "isFreshInstall":
                CameraPermissionHandler.checkFreshInstall(result: result)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    /// Cấu hình Flutter Method Channel cho các quyền liên quan đến Vị trí
    private func setupLocationChannel(with controller: FlutterViewController) {
        let locationChannel = FlutterMethodChannel(
            name: "location_permission_checker",
            binaryMessenger: controller.binaryMessenger
        )

        // 💡 Cleanup: Không cần [weak self] và guard let self = self nếu LocationHandler là lazy var/thuộc tính
        locationChannel.setMethodCallHandler { [weak self] (call, result) in
            guard let self = self else { return }  // Vẫn nên giữ guard let self để an toàn

            switch call.method {
            case "checkLocationPermission":
                self.locationHandler.checkLocationPermission(result: result)
            case "requestLocationPermission":
                self.locationHandler.requestLocationPermission(result: result)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    /// Cấu hình Flutter Method Channel cho các quyền liên quan đến mic
    private func setupMicrophoneChannel(with controller: FlutterViewController) {
        let micChannel = FlutterMethodChannel(
            name: "microphone_permission_checker",
            binaryMessenger: controller.binaryMessenger
        )

        micChannel.setMethodCallHandler { (call, result) in
            switch call.method {
            case "checkMicrophonePermission":
                MicrophonePermissionHandler.checkMicrophonePermission(result: result)
            case "requestMicrophonePermission":
                MicrophonePermissionHandler.requestMicrophonePermission(result: result)
            case "isFreshInstall":
                MicrophonePermissionHandler.checkFreshInstall(result: result)
            default:
                result(FlutterMethodNotImplemented)
            }

        }

    }
    private func setupBrightnessChannel(with controller: FlutterViewController) {
        let brightnessChannel = FlutterMethodChannel(
            name: "brightness_control",
            binaryMessenger: controller.binaryMessenger
        )

        brightnessChannel.setMethodCallHandler { (call, result) in
            BrightnessChannelHandler.handle(call: call, result: result)
        }
    }
}
