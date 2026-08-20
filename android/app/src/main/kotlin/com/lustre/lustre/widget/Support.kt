package com.lustre.lustre.widget

import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.IBinder
import kotlin.math.abs

class CompassService : Service(), SensorEventListener {
    private var sensorManager: SensorManager? = null
    private val gravity = FloatArray(3)
    private val magnetic = FloatArray(3)
    private var last = -1000f

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        sensorManager = getSystemService(SENSOR_SERVICE) as SensorManager
        sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)?.let {
            sensorManager?.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
        }
        sensorManager?.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)?.let {
            sensorManager?.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
        }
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
        if (abs(heading - last) < 2f) return
        last = heading
        WidgetPrefs.setHeading(this, heading)
        WidgetRegistry.refreshKind(this) { it.startsWith("compass") }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    override fun onDestroy() {
        sensorManager?.unregisterListener(this)
        super.onDestroy()
    }

    companion object {
        fun start(context: Context) {
            runCatching { context.startService(Intent(context, CompassService::class.java)) }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, CompassService::class.java))
        }
    }
}

class MediaReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        SystemInfo.dispatchMedia(context, intent.getStringExtra("cmd") ?: return)
        WidgetRegistry.refreshKind(context) { it.startsWith("music") }
    }

    companion object {
        fun intent(context: Context, command: String): PendingIntent {
            val intent = Intent(context, MediaReceiver::class.java).putExtra("cmd", command)
            return PendingIntent.getBroadcast(
                context,
                command.hashCode(),
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }
}

class PowerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        WidgetRegistry.refreshKind(context) { it.startsWith("battery") }
        if (intent.action == Intent.ACTION_DATE_CHANGED ||
            intent.action == Intent.ACTION_TIMEZONE_CHANGED ||
            intent.action == Intent.ACTION_TIME_CHANGED
        ) {
            WidgetRegistry.refreshKind(context) { it.startsWith("calendar") || it.startsWith("quote") || it.startsWith("clock") }
        }
    }
}
