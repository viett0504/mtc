package com.devthinhcuong.brightness

import android.app.Activity
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding

class BrightnessControlPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {

    private lateinit var channel: MethodChannel
    private var activity: Activity? = null
    private var originalBrightness: Float = -1f

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "brightness_control")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onDetachedFromActivityForConfigChanges() {}

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setMaxBrightness" -> {
                setMaxBrightness()
                result.success(true)
            }

            "restoreBrightness" -> {
                restoreBrightness()
                result.success(true)
            }

            "setBrightness" -> {  // Giữ lại nếu cần dùng
                val value = call.argument<Double>("value") ?: 1.0
                setScreenBrightness(value)
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }

    // Method mới: Tăng độ sáng tối đa
    private fun setMaxBrightness() {
        activity?.runOnUiThread {
            val window = activity?.window ?: return@runOnUiThread
            val params = window.attributes

            if (originalBrightness < 0) {
                originalBrightness = params.screenBrightness
            }

            try {
                params.screenBrightness = 1f
                window.attributes = params
            } catch (e: Exception) {
                e.printStackTrace()
            }

            // Một số máy cần thêm đoạn này để thực sự tăng sáng
            try {
                val resolver = activity?.contentResolver
                android.provider.Settings.System.putInt(
                    resolver,
                    android.provider.Settings.System.SCREEN_BRIGHTNESS,
                    255
                )
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }


    //  Method mới: Khôi phục độ sáng
    private fun restoreBrightness() {
        activity?.runOnUiThread {
            val window = activity?.window ?: return@runOnUiThread
            val params = window.attributes

            // Khôi phục độ sáng đã lưu
            params.screenBrightness = if (originalBrightness >= 0) {
                originalBrightness
            } else {
                WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE  // Dùng độ sáng hệ thống
            }

            window.attributes = params
            originalBrightness = -1f  // Reset
        }
    }

    // Method cũ (giữ lại nếu cần)
    private fun setScreenBrightness(value: Double) {
        activity?.runOnUiThread {
            val params = activity?.window?.attributes
            params?.screenBrightness = value.toFloat()
            activity?.window?.attributes = params
        }
    }
}