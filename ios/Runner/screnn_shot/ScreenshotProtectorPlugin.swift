import Flutter
import Photos
import UIKit

class ScreenshotProtectorPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {

    // MARK: - Properties (Thuộc tính)
    private var eventSink: FlutterEventSink?
    // Cửa sổ dùng để hiển thị lớp phủ bảo vệ (ví dụ: khi vào App Switcher)
    private var protectionWindow: UIWindow?
    private var isProtectionEnabled = false
    // Tham chiếu yếu đến cửa sổ chính của Flutter app
    private weak var mainWindow: UIWindow?
    // Observer cho sự kiện chụp màn hình
    private var screenshotObserver: NSObjectProtocol?
    // Timer để kiểm tra liên tục trạng thái quay màn hình
    private var recordingCheckTimer: Timer?

    // UITextField/UITextView ẩn có bật cờ bảo mật (isSecureTextEntry = true)
    // Đây là kỹ thuật "Telegram style" để ngăn screenshot
    private var secureView: UIView?

    // MARK: - Initialization (Khởi tạo)
    init(messenger: FlutterBinaryMessenger, window: UIWindow?) {
        super.init()
        self.mainWindow = window

        // Khởi tạo Method Channel để gọi các hàm từ Flutter sang Native
        let methodChannel = FlutterMethodChannel(
            name: "screenshot_protector",
            binaryMessenger: messenger
        )
        methodChannel.setMethodCallHandler(handle)

        // Khởi tạo Event Channel để gửi sự kiện từ Native (ví dụ: Screenshot Detected) sang Flutter
        let eventChannel = FlutterEventChannel(
            name: "screenshot_protector/events",
            binaryMessenger: messenger
        )
        eventChannel.setStreamHandler(self)

        // Thiết lập cơ chế phát hiện chụp màn hình
        setupScreenshotDetection()
        // Thiết lập cơ chế theo dõi vòng đời ứng dụng (App Lifecycle)
        setupAppLifecycleObservers()
    }

    static func register(with registrar: FlutterPluginRegistrar) {
        // Cần chỉnh sửa trong AppDelegate/SceneDelegate để sử dụng constructor init(messenger:window:)
        // Nếu không, bạn cần thêm logic tìm window ở đây.
        // Ví dụ:
        // let appDelegate = UIApplication.shared.delegate as? FlutterAppDelegate
        // let window = appDelegate?.window
        // let instance = ScreenshotProtectorPlugin(messenger: registrar.messenger(), window: window)
        // registrar.addMethodCallDelegate(instance, channel: channel)
    }

    // MARK: - Method Channel Handler (Xử lý lời gọi từ Flutter)
    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "enableProtection":
            enableProtection()
            result(true)

        case "disableProtection":
            disableProtection()
            result(true)

        case "isProtectionEnabled":
            result(isProtectionEnabled)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - FlutterStreamHandler (Xử lý sự kiện gửi về Flutter)
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
        -> FlutterError?
    {
        // Lưu lại eventSink để có thể gửi dữ liệu về Flutter sau này
        self.eventSink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }

    // MARK: - Screenshot Detection (Phát hiện chụp màn hình)
    private func setupScreenshotDetection() {
        screenshotObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.userDidTakeScreenshotNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleScreenshotDetected()
        }
    }

    private func handleScreenshotDetected() {
        // Gửi sự kiện chụp màn hình về Flutter
        eventSink?(true)

        if isProtectionEnabled {
            // Hiển thị cảnh báo nhỏ (nếu cần)
            showScreenshotWarning()
            // Log lại sự kiện
            logScreenshotAttempt()
        }
    }

    // MARK: - App Lifecycle Observers (Theo dõi vòng đời ứng dụng)
    private func setupAppLifecycleObservers() {
        // Khi ứng dụng sắp chuyển sang trạng thái nền (background) hoặc App Switcher
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )

        // Khi ứng dụng trở lại trạng thái hoạt động
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    // Xử lý khi ứng dụng sắp mất trạng thái active (ví dụ: App Switcher hoặc khóa màn hình)
    @objc private func appWillResignActive() {
        if isProtectionEnabled {
            // Hiện lớp phủ bảo vệ che nội dung trong App Switcher
            showProtectionOverlay()
        }
    }

    // Xử lý khi ứng dụng trở lại trạng thái active
    @objc private func appDidBecomeActive() {
        // Gỡ bỏ lớp phủ bảo vệ
        removeProtectionOverlay()
    }

    // MARK: - Protection Methods (Phương thức bảo vệ)
    private func enableProtection() {
        isProtectionEnabled = true

        // Áp dụng lớp Secure View để ngăn chụp màn hình và quay màn hình
        applySecureLayer()

        if #available(iOS 11.0, *) {
            // Bắt đầu kiểm tra quay màn hình (Screen Recording)
            startScreenRecordingDetection()
        }

        eventSink?(true)
    }

    private func disableProtection() {
        isProtectionEnabled = false
        // Gỡ bỏ lớp Secure View
        removeSecureLayer()
        // Gỡ bỏ lớp phủ App Switcher
        removeProtectionOverlay()
        // Ngừng kiểm tra quay màn hình
        stopScreenRecordingDetection()

        eventSink?(false)
    }

    // Kỹ thuật sử dụng UITextField/UITextView ẩn có isSecureTextEntry
    private func applySecureLayer() {
        guard let window = mainWindow else { return }
        if secureView != nil { return }

        // Sử dụng UITextView vì nó hỗ trợ tốt isSecureTextEntry
        let containerView = UIView(frame: window.bounds)
        containerView.backgroundColor = .clear

        let secureTextView = UITextView(frame: containerView.bounds)
        secureTextView.isSecureTextEntry = true  // Cờ bảo mật: làm mờ nội dung khi chụp/quay
        secureTextView.isUserInteractionEnabled = false  // Không cho tương tác
        secureTextView.alpha = 0.01  // Giữ độ trong suốt rất thấp
        secureTextView.backgroundColor = .clear
        secureTextView.isScrollEnabled = false
        secureTextView.translatesAutoresizingMaskIntoConstraints = false

        containerView.addSubview(secureTextView)

        // Setup Constraints
        NSLayoutConstraint.activate([
            secureTextView.topAnchor.constraint(equalTo: containerView.topAnchor),
            secureTextView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            secureTextView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            secureTextView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
        ])

        // Chèn containerView vào cửa sổ chính
        window.insertSubview(containerView, at: 0)

        containerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.secureView = containerView

    }

    private func removeSecureLayer() {
        secureView?.removeFromSuperview()
        secureView = nil
    }

    // MARK: - Protection Overlay (Lớp phủ cho App Switcher)
    private func showProtectionOverlay() {
        guard protectionWindow == nil else {
            // Nếu cửa sổ đã tồn tại, chỉ cần hiện lại
            protectionWindow?.isHidden = false
            return
        }

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            let window = UIWindow(windowScene: windowScene)
            // Đặt level cao hơn cửa sổ chính để luôn nằm trên
            window.windowLevel = .alert + 1
            window.backgroundColor = .white

            let containerView = UIView(frame: window.bounds)
            containerView.backgroundColor = .systemGray6
            window.addSubview(containerView)

            let label = UILabel()
            label.text = "Nội dung đã được bảo vệ"
            label.numberOfLines = 0
            label.textAlignment = .center
            label.font = UIFont.boldSystemFont(ofSize: 20)
            label.textColor = .systemGray
            label.translatesAutoresizingMaskIntoConstraints = false
            containerView.addSubview(label)

            // Dùng Autolayout để căn giữa label
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
                label.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 40),
                label.trailingAnchor.constraint(
                    equalTo: containerView.trailingAnchor, constant: -40),
            ])

            window.isHidden = false
            self.protectionWindow = window
        }
    }

    private func removeProtectionOverlay() {
        protectionWindow?.isHidden = true
        // Xóa hẳn cửa sổ đi khi không cần thiết
        protectionWindow = nil
    }

    // MARK: - Screenshot Warning (Cảnh báo chụp màn hình)
    private func showScreenshotWarning() {
        guard let window = mainWindow else { return }

        // Đảm bảo không có cảnh báo cũ đang hiển thị
        window.viewWithTag(88888)?.removeFromSuperview()

        let warningHeight: CGFloat = 48
        let warning = UIView(
            frame: CGRect(
                x: 0,
                // Đặt ở vị trí dưới thanh trạng thái
                y: window.safeAreaInsets.top,
                width: window.bounds.width,
                height: warningHeight
            ))
        warning.backgroundColor = UIColor.systemRed.withAlphaComponent(0.9)
        warning.tag = 88888

        let label = UILabel()
        label.text = "Cảnh báo: Đã phát hiện hành vi chụp màn hình!"
        label.textAlignment = .center
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        warning.addSubview(label)

        // Căn giữa label trong view cảnh báo
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: warning.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: warning.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: warning.leadingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: warning.trailingAnchor, constant: -10),
        ])

        window.addSubview(warning)

        // Tự động ẩn cảnh báo sau 3 giây
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            UIView.animate(
                withDuration: 0.3,
                animations: {
                    warning.alpha = 0
                }
            ) { _ in
                warning.removeFromSuperview()
            }
        }
    }

    // MARK: - Screen Recording Detection (Phát hiện quay màn hình)
    @available(iOS 11.0, *)
    private func startScreenRecordingDetection() {
        recordingCheckTimer?.invalidate()
        // Thiết lập Timer kiểm tra mỗi 1 giây
        recordingCheckTimer = Timer.scheduledTimer(
            withTimeInterval: 1.0,
            repeats: true
        ) { [weak self] _ in
            self?.checkScreenRecording()
        }
    }

    private func stopScreenRecordingDetection() {
        recordingCheckTimer?.invalidate()
        recordingCheckTimer = nil
    }

    @available(iOS 11.0, *)
    private func checkScreenRecording() {
        // Sử dụng cờ isCaptured của UIScreen để phát hiện quay/truyền màn hình
        if UIScreen.main.isCaptured {
            handleScreenRecording()
        }
    }

    private func handleScreenRecording() {
        // Gửi sự kiện quay màn hình về Flutter
        eventSink?(true)

        if isProtectionEnabled {
            showScreenRecordingWarning()
        }
    }

    // Hiển thị cảnh báo quay màn hình
    private func showScreenRecordingWarning() {
        guard let window = mainWindow else { return }

        // Đảm bảo không có cảnh báo cũ đang hiển thị
        window.viewWithTag(77777)?.removeFromSuperview()

        let warningHeight: CGFloat = 48
        let warning = UIView(
            frame: CGRect(
                x: 0,
                y: window.safeAreaInsets.top,
                width: window.bounds.width,
                height: warningHeight
            ))
        warning.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.9)
        warning.tag = 77777

        let label = UILabel()
        label.text = "CẢNH BÁO: Đang quay/truyền màn hình!"
        label.textAlignment = .center
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        warning.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: warning.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: warning.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: warning.leadingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: warning.trailingAnchor, constant: -10),
        ])

        window.addSubview(warning)

        // Tự động ẩn cảnh báo nếu quay màn hình dừng sau 5 giây (hoặc giữ lại nếu vẫn đang quay)
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            if #available(iOS 11.0, *) {
                if !UIScreen.main.isCaptured {
                    UIView.animate(
                        withDuration: 0.3,
                        animations: {
                            warning.alpha = 0
                        }
                    ) { _ in
                        warning.removeFromSuperview()
                    }
                }
            }
        }
    }

    // MARK: - Logging (Ghi log)
    private func logScreenshotAttempt() {
        let timestamp = Date()
        // Ở đây bạn có thể gửi log này về server hoặc lưu vào cơ sở dữ liệu nội bộ
    }

    // MARK: - Cleanup (Dọn dẹp)
    deinit {
        // Gỡ bỏ observer khi đối tượng bị hủy
        if let observer = screenshotObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        NotificationCenter.default.removeObserver(self)
        stopScreenRecordingDetection()
        removeSecureLayer()
    }
}
