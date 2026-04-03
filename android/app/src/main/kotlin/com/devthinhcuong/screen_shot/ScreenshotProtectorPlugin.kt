package com.devthinhcuong.base_getx

import android.app.Activity
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Class triển khai FlutterPlugin (để kết nối với Flutter Engine), 
// MethodCallHandler (xử lý lời gọi hàm) và ActivityAware (để truy cập Activity/Window)
class ScreenshotProtectorPlugin: FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    
    // Channel để gọi hàm từ Flutter
    private lateinit var methodChannel: MethodChannel
    // Channel để gửi sự kiện (Event Stream) từ Native sang Flutter
    private lateinit var eventChannel: EventChannel
    // Tham chiếu đến Activity hiện tại của ứng dụng Flutter
    private var activity: Activity? = null
    // Trạng thái bảo vệ chụp màn hình
    private var isProtectionEnabled = false
    // Sink để gửi dữ liệu/sự kiện về Flutter
    private var eventSink: EventChannel.EventSink? = null

    // Được gọi khi Plugin được gắn vào Flutter Engine
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        // Thiết lập Method Channel
        methodChannel = MethodChannel(
            flutterPluginBinding.binaryMessenger,
            "screenshot_protector" // Tên Channel phải trùng với bên Dart
        )
        methodChannel.setMethodCallHandler(this)
        
        // Thiết lập Event Channel
        eventChannel = EventChannel(
            flutterPluginBinding.binaryMessenger,
            "screenshot_protector/events" // Tên Event Channel
        )
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            // Khi Flutter bắt đầu lắng nghe sự kiện
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events // Lưu lại sink để gửi sự kiện
            }

            // Khi Flutter dừng lắng nghe sự kiện
            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })
    }

    // Xử lý các lời gọi hàm từ Flutter
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "enableProtection" -> {
                // Kích hoạt bảo vệ
                val success = enableProtection()
                result.success(success)
            }
            "disableProtection" -> {
                // Vô hiệu hóa bảo vệ
                val success = disableProtection()
                result.success(success)
            }
            "isProtectionEnabled" -> {
                // Trả về trạng thái bảo vệ
                result.success(isProtectionEnabled)
            }
            else -> {
                result.notImplemented() // Hàm không được hỗ trợ
            }
        }
    }

    // Phương thức kích hoạt bảo vệ (Android)
    private fun enableProtection(): Boolean {
        return try {
            // Sử dụng FLAG_SECURE để ngăn chụp màn hình và quay màn hình
            activity?.window?.setFlags(
                WindowManager.LayoutParams.FLAG_SECURE,
                WindowManager.LayoutParams.FLAG_SECURE
            )
            isProtectionEnabled = true
            
            // Gửi sự kiện về Flutter (tùy chọn)
            eventSink?.success(true)
            
            true // Thành công
        } catch (e: Exception) {
            e.printStackTrace()
            false // Thất bại
        }
    }

    // Phương thức vô hiệu hóa bảo vệ (Android)
    private fun disableProtection(): Boolean {
        return try {
            // Xóa cờ FLAG_SECURE
            activity?.window?.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            isProtectionEnabled = false
            
            // Gửi sự kiện về Flutter (tùy chọn)
            eventSink?.success(false)
            
            true // Thành công
        } catch (e: Exception) {
            e.printStackTrace()
            false // Thất bại
        }
    }

    // Được gọi khi Plugin bị gỡ khỏi Flutter Engine
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        eventSink = null
    }
    
    // MARK: - ActivityAware Lifecycle

    // Được gọi khi Plugin được gắn vào Activity
    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity // Lưu lại Activity
    }

    // Được gọi khi Activity bị tách ra do thay đổi cấu hình (ví dụ: xoay màn hình)
    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    // Được gọi khi Activity được gắn lại sau thay đổi cấu hình
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    // Được gọi khi Activity bị tách hoàn toàn (ví dụ: ứng dụng bị đóng)
    override fun onDetachedFromActivity() {
        activity = null
    }
}
