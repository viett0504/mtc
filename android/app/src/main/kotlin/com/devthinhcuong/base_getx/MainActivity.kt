package com.devthinhcuong.base_getx

import com.devthinhcuong.brightness.BrightnessControlPlugin
import com.devthinhcuong.device_info_plugin.DeviceInfoPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        flutterEngine.plugins.add(ScreenshotProtectorPlugin())
        flutterEngine.plugins.add(DeviceInfoPlugin())
        flutterEngine.plugins.add(BrightnessControlPlugin())


    }
}
