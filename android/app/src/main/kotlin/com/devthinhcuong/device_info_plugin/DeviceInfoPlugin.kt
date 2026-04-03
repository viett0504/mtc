package com.devthinhcuong.device_info_plugin

import android.annotation.SuppressLint
import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.opengl.GLES20
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.util.DisplayMetrics
import android.view.WindowManager
import androidx.annotation.RequiresPermission
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.RandomAccessFile
import javax.microedition.khronos.egl.EGL10
import javax.microedition.khronos.egl.EGLConfig
import javax.microedition.khronos.egl.EGLContext

class DeviceInfoPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {

    companion object {
        private const val CHANNEL_NAME = "device_info_native"

        // Method names
        private const val METHOD_GET_ALL_INFO = "getAllDeviceInfo"
        private const val METHOD_GET_OS_INFO = "getOSInfo"
        private const val METHOD_GET_HARDWARE_INFO = "getHardwareInfo"
        private const val METHOD_GET_MEMORY_INFO = "getMemoryInfo"
        private const val METHOD_GET_STORAGE_INFO = "getStorageInfo"
        private const val METHOD_GET_DISPLAY_INFO = "getDisplayInfo"
        private const val METHOD_GET_GPU_INFO = "getGPUInfo"
        private const val METHOD_GET_CPU_INFO = "getCPUInfo"
        private const val METHOD_GET_BATTERY_INFO = "getBatteryInfo"
    }

    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
    }

    @RequiresPermission("android.permission.READ_PRIVILEGED_PHONE_STATE")
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                METHOD_GET_ALL_INFO -> {
                    result.success(getAllDeviceInfo())
                }
                METHOD_GET_OS_INFO -> {
                    result.success(getOSInfo())
                }
                METHOD_GET_HARDWARE_INFO -> {
                    result.success(getHardwareInfo())
                }
                METHOD_GET_MEMORY_INFO -> {
                    result.success(getMemoryInfo())
                }
                METHOD_GET_STORAGE_INFO -> {
                    result.success(getStorageInfo())
                }
                METHOD_GET_DISPLAY_INFO -> {
                    result.success(getDisplayInfo())
                }
                METHOD_GET_GPU_INFO -> {
                    result.success(getGPUInfo())
                }
                METHOD_GET_CPU_INFO -> {
                    result.success(getCPUInfo())
                }
                METHOD_GET_BATTERY_INFO -> {
                    result.success(getBatteryInfo())
                }
                else -> {
                    result.notImplemented()
                }
            }
        } catch (e: Exception) {
            result.error("DEVICE_INFO_ERROR", e.message, e.stackTraceToString())
        }
    }

    // Lấy tất cả thông tin thiết bị
    @RequiresPermission("android.permission.READ_PRIVILEGED_PHONE_STATE")
    private fun getAllDeviceInfo(): Map<String, Any> {
        return mapOf(
            "os" to getOSInfo(),
            "hardware" to getHardwareInfo(),
            "memory" to getMemoryInfo(),
            "storage" to getStorageInfo(),
            "display" to getDisplayInfo(),
            "gpu" to getGPUInfo(),
            "cpu" to getCPUInfo(),
            "battery" to getBatteryInfo()
        )
    }

    // Thông tin hệ điều hành
    private fun getOSInfo(): Map<String, Any> {
        return mapOf(
            "osName" to "Android",
            "osVersion" to Build.VERSION.RELEASE,
            "sdkVersion" to Build.VERSION.SDK_INT,
            "securityPatch" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Build.VERSION.SECURITY_PATCH ?: "Unknown"
            } else "Unknown",
            "buildId" to Build.ID,
            "incremental" to Build.VERSION.INCREMENTAL,
            "codename" to Build.VERSION.CODENAME,
            "baseOS" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Build.VERSION.BASE_OS.ifEmpty { "Unknown" }
            } else "Unknown"
        )
    }

    // Thông tin phần cứng
    @RequiresPermission("android.permission.READ_PRIVILEGED_PHONE_STATE")
    private fun getHardwareInfo(): Map<String, Any> {
        return mapOf(
            "manufacturer" to Build.MANUFACTURER,
            "brand" to Build.BRAND,
            "model" to Build.MODEL,
            "device" to Build.DEVICE,
            "product" to Build.PRODUCT,
            "board" to Build.BOARD,
            "hardware" to Build.HARDWARE,
            "deviceId" to Build.ID,
            "fingerprint" to Build.FINGERPRINT,
            "serialNumber" to getSerialNumber(),
            "isPhysicalDevice" to isPhysicalDevice(),
            "supportedABIs" to Build.SUPPORTED_ABIS.toList(),
            "supported32BitABIs" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                Build.SUPPORTED_32_BIT_ABIS.toList()
            } else emptyList<String>(),
            "supported64BitABIs" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                Build.SUPPORTED_64_BIT_ABIS.toList()
            } else emptyList<String>()
        )
    }

    // Thông tin bộ nhớ RAM
    @SuppressLint("DefaultLocale")
    private fun getMemoryInfo(): Map<String, Any> {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memoryInfo = ActivityManager.MemoryInfo()
        activityManager.getMemoryInfo(memoryInfo)

        return mapOf(
            "totalRAM" to memoryInfo.totalMem,
            "totalRAM_GB" to String.format("%.2f", memoryInfo.totalMem / (1024.0 * 1024.0 * 1024.0)),
            "availableRAM" to memoryInfo.availMem,
            "availableRAM_GB" to String.format("%.2f", memoryInfo.availMem / (1024.0 * 1024.0 * 1024.0)),
            "usedRAM" to (memoryInfo.totalMem - memoryInfo.availMem),
            "usedRAM_GB" to String.format("%.2f", (memoryInfo.totalMem - memoryInfo.availMem) / (1024.0 * 1024.0 * 1024.0)),
            "threshold" to memoryInfo.threshold,
            "isLowMemory" to memoryInfo.lowMemory,
            "memoryClass" to activityManager.memoryClass,
            "largeMemoryClass" to activityManager.largeMemoryClass
        )
    }

    // Thông tin bộ nhớ trong
    @SuppressLint("DefaultLocale")
    private fun getStorageInfo(): Map<String, Any> {
        val internalPath = Environment.getDataDirectory()
        val internalStat = StatFs(internalPath.path)

        val externalPath = Environment.getExternalStorageDirectory()
        val externalStat = StatFs(externalPath.path)

        val blockSize = internalStat.blockSizeLong
        val totalBlocks = internalStat.blockCountLong
        val availableBlocks = internalStat.availableBlocksLong

        val externalBlockSize = externalStat.blockSizeLong
        val externalTotalBlocks = externalStat.blockCountLong
        val externalAvailableBlocks = externalStat.availableBlocksLong

        return mapOf(
            "internal" to mapOf(
                "totalStorage" to (totalBlocks * blockSize),
                "totalStorage_GB" to String.format("%.2f", (totalBlocks * blockSize) / (1024.0 * 1024.0 * 1024.0)),
                "availableStorage" to (availableBlocks * blockSize),
                "availableStorage_GB" to String.format("%.2f", (availableBlocks * blockSize) / (1024.0 * 1024.0 * 1024.0)),
                "usedStorage" to ((totalBlocks - availableBlocks) * blockSize),
                "usedStorage_GB" to String.format("%.2f", ((totalBlocks - availableBlocks) * blockSize) / (1024.0 * 1024.0 * 1024.0))
            ),
            "external" to mapOf(
                "totalStorage" to (externalTotalBlocks * externalBlockSize),
                "totalStorage_GB" to String.format("%.2f", (externalTotalBlocks * externalBlockSize) / (1024.0 * 1024.0 * 1024.0)),
                "availableStorage" to (externalAvailableBlocks * externalBlockSize),
                "availableStorage_GB" to String.format("%.2f", (externalAvailableBlocks * externalBlockSize) / (1024.0 * 1024.0 * 1024.0)),
                "usedStorage" to ((externalTotalBlocks - externalAvailableBlocks) * externalBlockSize),
                "usedStorage_GB" to String.format("%.2f", ((externalTotalBlocks - externalAvailableBlocks) * externalBlockSize) / (1024.0 * 1024.0 * 1024.0))
            ),
            "isExternalStorageEmulated" to Environment.isExternalStorageEmulated(),
            "isExternalStorageRemovable" to Environment.isExternalStorageRemovable()
        )
    }

    // Thông tin màn hình
    @SuppressLint("DefaultLocale")
    private fun getDisplayInfo(): Map<String, Any> {
        val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val displayMetrics = DisplayMetrics()

        @Suppress("DEPRECATION")
        windowManager.defaultDisplay.getMetrics(displayMetrics)

        val widthPixels = displayMetrics.widthPixels
        val heightPixels = displayMetrics.heightPixels
        val density = displayMetrics.density
        val densityDpi = displayMetrics.densityDpi
        val xdpi = displayMetrics.xdpi
        val ydpi = displayMetrics.ydpi

        // Tính kích thước màn hình theo inch
        val widthInches = widthPixels / xdpi
        val heightInches = heightPixels / ydpi
        val diagonalInches = Math.sqrt((widthInches * widthInches + heightInches * heightInches).toDouble())

        @Suppress("DEPRECATION")
        val refreshRate = windowManager.defaultDisplay.refreshRate

        return mapOf(
            "widthPixels" to widthPixels,
            "heightPixels" to heightPixels,
            "resolution" to "${widthPixels}x${heightPixels}",
            "density" to density,
            "densityDpi" to densityDpi,
            "densityName" to getDensityName(densityDpi),
            "xdpi" to xdpi,
            "ydpi" to ydpi,
            "screenSizeInches" to String.format("%.2f", diagonalInches),
            "scaledDensity" to displayMetrics.scaledDensity,
            "refreshRate" to refreshRate
        )
    }

    // Thông tin GPU
    private fun getGPUInfo(): Map<String, Any> {
        val gpuInfo = mutableMapOf<String, Any>()

        try {
            val egl = EGLContext.getEGL() as EGL10
            val display = egl.eglGetDisplay(EGL10.EGL_DEFAULT_DISPLAY)

            val version = IntArray(2)
            egl.eglInitialize(display, version)

            val configAttribs = intArrayOf(
                EGL10.EGL_RENDERABLE_TYPE, 4,
                EGL10.EGL_NONE
            )
            val configs = arrayOfNulls<EGLConfig>(1)
            val numConfigs = IntArray(1)
            egl.eglChooseConfig(display, configAttribs, configs, 1, numConfigs)

            val contextAttribs = intArrayOf(
                0x3098, 2,
                EGL10.EGL_NONE
            )
            val eglContext = egl.eglCreateContext(display, configs[0], EGL10.EGL_NO_CONTEXT, contextAttribs)

            val surfaceAttribs = intArrayOf(
                EGL10.EGL_WIDTH, 1,
                EGL10.EGL_HEIGHT, 1,
                EGL10.EGL_NONE
            )
            val surface = egl.eglCreatePbufferSurface(display, configs[0], surfaceAttribs)
            egl.eglMakeCurrent(display, surface, surface, eglContext)

            gpuInfo["vendor"] = GLES20.glGetString(GLES20.GL_VENDOR) ?: "Unknown"
            gpuInfo["renderer"] = GLES20.glGetString(GLES20.GL_RENDERER) ?: "Unknown"
            gpuInfo["version"] = GLES20.glGetString(GLES20.GL_VERSION) ?: "Unknown"
            gpuInfo["glslVersion"] = GLES20.glGetString(GLES20.GL_SHADING_LANGUAGE_VERSION) ?: "Unknown"
            gpuInfo["extensions"] = GLES20.glGetString(GLES20.GL_EXTENSIONS) ?: "Unknown"

            egl.eglMakeCurrent(display, EGL10.EGL_NO_SURFACE, EGL10.EGL_NO_SURFACE, EGL10.EGL_NO_CONTEXT)
            egl.eglDestroySurface(display, surface)
            egl.eglDestroyContext(display, eglContext)
            egl.eglTerminate(display)

        } catch (e: Exception) {
            gpuInfo["error"] = "Unable to get GPU info: ${e.message}"
            gpuInfo["vendor"] = "Unknown"
            gpuInfo["renderer"] = "Unknown"
        }

        return gpuInfo
    }

    // Thông tin CPU
    private fun getCPUInfo(): Map<String, Any> {
        val cpuInfo = mutableMapOf<String, Any>()

        try {
            // Đọc thông tin từ /proc/cpuinfo
            val cpuInfoFile = File("/proc/cpuinfo")
            if (cpuInfoFile.exists()) {
                val content = cpuInfoFile.readText()
                val lines = content.split("\n")

                var processor = "Unknown"
                var hardware = "Unknown"
                var features = "Unknown"

                for (line in lines) {
                    when {
                        line.startsWith("Processor") -> {
                            processor = line.split(":").getOrNull(1)?.trim() ?: "Unknown"
                        }
                        line.startsWith("Hardware") -> {
                            hardware = line.split(":").getOrNull(1)?.trim() ?: "Unknown"
                        }
                        line.startsWith("Features") -> {
                            features = line.split(":").getOrNull(1)?.trim() ?: "Unknown"
                        }
                    }
                }

                cpuInfo["processor"] = processor
                cpuInfo["hardware"] = hardware
                cpuInfo["features"] = features
            }

            // Số lõi CPU
            cpuInfo["coreCount"] = Runtime.getRuntime().availableProcessors()

            // Tần số CPU
            val cpuFreq = getCPUFrequency()
            cpuInfo["minFrequency"] = cpuFreq["min"] ?: 0
            cpuInfo["maxFrequency"] = cpuFreq["max"] ?: 0
            cpuInfo["currentFrequency"] = cpuFreq["current"] ?: 0

            // CPU Architecture
            cpuInfo["architecture"] = System.getProperty("os.arch") ?: "Unknown"

        } catch (e: Exception) {
            cpuInfo["error"] = "Unable to get CPU info: ${e.message}"
        }

        return cpuInfo
    }

    // Thông tin pin - FIX: Sử dụng BroadcastReceiver thay vì BatteryManager properties
    private fun getBatteryInfo(): Map<String, Any> {
        val batteryInfo = mutableMapOf<String, Any>()

        try {
            // Sử dụng IntentFilter để lấy thông tin pin
            val batteryStatus: Intent? = context.registerReceiver(
                null,
                IntentFilter(Intent.ACTION_BATTERY_CHANGED)
            )

            batteryStatus?.let { intent ->
                // Lấy % pin
                val level = intent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1)
                val scale = intent.getIntExtra(BatteryManager.EXTRA_SCALE, -1)
                val batteryPct = if (level >= 0 && scale > 0) {
                    (level * 100 / scale.toFloat()).toInt()
                } else 0

                // Lấy nhiệt độ (đơn vị: 0.1 độ C)
                val temperature = intent.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, 0) / 10.0

                // Lấy điện áp (đơn vị: mV)
                val voltage = intent.getIntExtra(BatteryManager.EXTRA_VOLTAGE, 0) / 1000.0

                // Lấy trạng thái sạc
                val status = intent.getIntExtra(BatteryManager.EXTRA_STATUS, -1)
                val statusText = when (status) {
                    BatteryManager.BATTERY_STATUS_CHARGING -> "Charging"
                    BatteryManager.BATTERY_STATUS_DISCHARGING -> "Discharging"
                    BatteryManager.BATTERY_STATUS_FULL -> "Full"
                    BatteryManager.BATTERY_STATUS_NOT_CHARGING -> "Not Charging"
                    else -> "Unknown"
                }

                // Lấy sức khỏe pin
                val health = intent.getIntExtra(BatteryManager.EXTRA_HEALTH, -1)
                val healthText = when (health) {
                    BatteryManager.BATTERY_HEALTH_GOOD -> "Good"
                    BatteryManager.BATTERY_HEALTH_OVERHEAT -> "Overheat"
                    BatteryManager.BATTERY_HEALTH_DEAD -> "Dead"
                    BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE -> "Over Voltage"
                    BatteryManager.BATTERY_HEALTH_COLD -> "Cold"
                    else -> "Unknown"
                }

                // Lấy công nghệ pin
                val technology = intent.getStringExtra(BatteryManager.EXTRA_TECHNOLOGY) ?: "Unknown"

                // Lấy nguồn sạc
                val plugged = intent.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1)
                val pluggedText = when (plugged) {
                    BatteryManager.BATTERY_PLUGGED_AC -> "AC"
                    BatteryManager.BATTERY_PLUGGED_USB -> "USB"
                    BatteryManager.BATTERY_PLUGGED_WIRELESS -> "Wireless"
                    else -> "Not Plugged"
                }

                batteryInfo["level"] = batteryPct
                batteryInfo["temperature"] = temperature
                batteryInfo["voltage"] = voltage
                batteryInfo["status"] = statusText
                batteryInfo["health"] = healthText
                batteryInfo["technology"] = technology
                batteryInfo["plugged"] = pluggedText
                batteryInfo["isCharging"] = (status == BatteryManager.BATTERY_STATUS_CHARGING ||
                        status == BatteryManager.BATTERY_STATUS_FULL)
            }

        } catch (e: Exception) {
            batteryInfo["error"] = "Unable to get battery info: ${e.message}"
            batteryInfo["level"] = 0
            batteryInfo["temperature"] = 0.0
            batteryInfo["voltage"] = 0.0
            batteryInfo["status"] = "Unknown"
            batteryInfo["health"] = "Unknown"
            batteryInfo["technology"] = "Unknown"
        }

        return batteryInfo
    }

    // Helper functions
    @RequiresPermission("android.permission.READ_PRIVILEGED_PHONE_STATE")
    private fun getSerialNumber(): String {
        return try {
            // Không cần permission READ_PRIVILEGED_PHONE_STATE
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                // Từ Android 8.0 trở lên, cần permission để lấy serial
                // Nếu không có permission, trả về "Unknown" thay vì crash
                try {
                    Build.getSerial()
                } catch (e: SecurityException) {
                    "Requires Permission"
                }
            } else {
                @Suppress("DEPRECATION")
                Build.SERIAL
            }
        } catch (e: Exception) {
            "Unknown"
        }
    }

    private fun isPhysicalDevice(): Boolean {
        return !(Build.FINGERPRINT.startsWith("generic")
                || Build.FINGERPRINT.startsWith("unknown")
                || Build.MODEL.contains("google_sdk")
                || Build.MODEL.contains("Emulator")
                || Build.MODEL.contains("Android SDK built for x86")
                || Build.MANUFACTURER.contains("Genymotion")
                || (Build.BRAND.startsWith("generic") && Build.DEVICE.startsWith("generic"))
                || "google_sdk" == Build.PRODUCT)
    }

    private fun getDensityName(densityDpi: Int): String {
        return when {
            densityDpi <= 120 -> "LDPI"
            densityDpi <= 160 -> "MDPI"
            densityDpi <= 213 -> "TVDPI"
            densityDpi <= 240 -> "HDPI"
            densityDpi <= 320 -> "XHDPI"
            densityDpi <= 480 -> "XXHDPI"
            densityDpi <= 640 -> "XXXHDPI"
            else -> "ULTRA_HIGH"
        }
    }

    private fun getCPUFrequency(): Map<String, Long> {
        val freq = mutableMapOf<String, Long>()
        try {
            val minFreq = readCPUFreqFile("/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_min_freq")
            val maxFreq = readCPUFreqFile("/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq")
            val currentFreq = readCPUFreqFile("/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq")

            freq["min"] = minFreq
            freq["max"] = maxFreq
            freq["current"] = currentFreq
        } catch (e: Exception) {
            freq["min"] = 0
            freq["max"] = 0
            freq["current"] = 0
        }
        return freq
    }

    private fun readCPUFreqFile(path: String): Long {
        return try {
            val file = RandomAccessFile(path, "r")
            val value = file.readLine().toLongOrNull() ?: 0L
            file.close()
            value / 1000 // Convert to MHz
        } catch (e: Exception) {
            0L
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}