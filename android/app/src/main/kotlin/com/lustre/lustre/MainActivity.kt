package com.lustre.lustre

import android.Manifest
import android.app.WallpaperManager
import android.content.ContentValues
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.lustre.lustre.widget.SystemInfo
import com.lustre.lustre.widget.ThemedIconApplier
import com.lustre.lustre.widget.WidgetPrefs
import com.lustre.lustre.widget.WidgetRegistry
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var calendarResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lustre/native")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getBattery" -> {
                        val battery = SystemInfo.battery(this)
                        result.success(
                            mapOf(
                                "percent" to battery.percent,
                                "charging" to battery.charging,
                                "status" to battery.status,
                            ),
                        )
                    }
                    "getCalendarEvents" -> {
                        result.success(
                            SystemInfo.events(this).map {
                                val parts = it.split("  ", limit = 2)
                                mapOf("when" to parts.getOrElse(0) { "" }, "title" to parts.getOrElse(1) { it })
                            },
                        )
                    }
                    "getInstalledApps" -> {
                        val limit = call.argument<Int>("iconLimit") ?: 16
                        Thread {
                            val apps = runCatching { SystemInfo.installedApps(this, limit) }
                                .getOrElse { emptyList() }
                            runOnUiThread { result.success(apps) }
                        }.start()
                    }
                    "iconApplyCapabilities" -> result.success(ThemedIconApplier.capabilities(this))
                    "openHomeShortcutPermission" -> result.success(ThemedIconApplier.openHomeShortcutPermission(this))
                    "applyThemedIcon" -> {
                        val args = call.arguments as Map<*, *>
                        result.success(
                            ThemedIconApplier.apply(
                                this,
                                packageName = args["package"] as String? ?: "",
                                label = args["label"] as String? ?: "",
                                activity = args["activity"] as String?,
                                iconBytes = args["icon"] as ByteArray?,
                                preferWidget = args["preferWidget"] == true,
                            ),
                        )
                    }
                    "canPinShortcuts" -> {
                        val caps = ThemedIconApplier.capabilities(this)
                        result.success(caps["pinShortcuts"] == true || caps["xiaomi"] == true || caps["pinWidgets"] == true)
                    }
                    "pinThemedShortcut" -> {
                        val args = call.arguments as Map<*, *>
                        val applied = ThemedIconApplier.apply(
                            this,
                            packageName = args["package"] as String? ?: "",
                            label = args["label"] as String? ?: "",
                            activity = args["activity"] as String?,
                            iconBytes = args["icon"] as ByteArray?,
                            preferWidget = false,
                        )
                        result.success(applied["ok"] == true)
                    }
                    "pinWidget" -> {
                        val typeId = call.argument<String>("widgetId") ?: ""
                        val json = WidgetPrefs.persistMedia(this, call.argument<String>("configJson") ?: "{}")
                        WidgetPrefs.savePending(this, typeId, json)
                        val manager = android.appwidget.AppWidgetManager.getInstance(this)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && manager.isRequestPinAppWidgetSupported) {
                            manager.requestPinAppWidget(WidgetRegistry.component(this, typeId), null, null)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    "setWallpaper" -> {
                        try {
                            val bytes = call.arguments as ByteArray
                            val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                            val wm = WallpaperManager.getInstance(this)
                            // Off main path pressure; MIUI may still recreate the Activity.
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                wm.setBitmap(bitmap, null, true, WallpaperManager.FLAG_SYSTEM)
                            } else {
                                @Suppress("DEPRECATION")
                                wm.setBitmap(bitmap)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("wallpaper", e.message, null)
                        }
                    }
                    "saveWallpaper" -> {
                        val args = call.arguments as Map<*, *>
                        val bytes = args["bytes"] as ByteArray
                        val name = args["name"] as String
                        result.success(savePng(bytes, name))
                    }
                    "mediaCommand" -> {
                        SystemInfo.dispatchMedia(this, call.arguments as String)
                        result.success(null)
                    }
                    "nowPlaying" -> result.success(SystemInfo.nowPlaying(this))
                    "requestCalendar" -> {
                        if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CALENDAR) ==
                            PackageManager.PERMISSION_GRANTED
                        ) {
                            result.success(true)
                        } else {
                            calendarResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.READ_CALENDAR),
                                71,
                            )
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "lustre/sensors")
            .setStreamHandler(HeadingStream(this))
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 71) {
            calendarResult?.success(grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED)
            calendarResult = null
        }
    }

    private fun savePng(bytes: ByteArray, name: String): Boolean {
        return runCatching {
            val values = ContentValues().apply {
                put(MediaStore.Images.Media.DISPLAY_NAME, "Lustre-$name.png")
                put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/Lustre")
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
            }
            val uri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values) ?: return false
            contentResolver.openOutputStream(uri)?.use { it.write(bytes) }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                values.clear()
                values.put(MediaStore.Images.Media.IS_PENDING, 0)
                contentResolver.update(uri, values, null, null)
            }
            true
        }.getOrElse { false }
    }
}

private class HeadingStream(private val context: FlutterActivity) : EventChannel.StreamHandler, SensorEventListener {
    private var manager: SensorManager? = null
    private var events: EventChannel.EventSink? = null
    private val gravity = FloatArray(3)
    private val magnetic = FloatArray(3)

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        onCancel(null)
        this.events = events
        manager = context.getSystemService(FlutterActivity.SENSOR_SERVICE) as SensorManager
        manager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)?.let {
            manager?.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
        }
        manager?.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)?.let {
            manager?.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
        }
    }

    override fun onCancel(arguments: Any?) {
        runCatching { manager?.unregisterListener(this) }
        manager = null
        events = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (event.sensor.type == Sensor.TYPE_ACCELEROMETER) {
            System.arraycopy(event.values, 0, gravity, 0, 3)
        } else if (event.sensor.type == Sensor.TYPE_MAGNETIC_FIELD) {
            System.arraycopy(event.values, 0, magnetic, 0, 3)
        }
        val rotation = FloatArray(9)
        if (!SensorManager.getRotationMatrix(rotation, null, gravity, magnetic)) return
        val orientation = FloatArray(3)
        SensorManager.getOrientation(rotation, orientation)
        val heading = Math.toDegrees(orientation[0].toDouble()).toFloat().let { if (it < 0) it + 360 else it }
        WidgetPrefs.setHeading(context, heading)
        events?.success(heading.toDouble())
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
}
