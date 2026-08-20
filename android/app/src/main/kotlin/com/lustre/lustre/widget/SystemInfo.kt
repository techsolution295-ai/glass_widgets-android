package com.lustre.lustre.widget

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioManager
import android.os.BatteryManager
import android.provider.CalendarContract
import android.text.format.DateFormat
import android.view.KeyEvent

object SystemInfo {
    data class Battery(val percent: Int, val charging: Boolean, val status: String)

    fun battery(context: Context): Battery {
        val intent = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = intent?.getIntExtra(BatteryManager.EXTRA_LEVEL, 0) ?: 0
        val scale = intent?.getIntExtra(BatteryManager.EXTRA_SCALE, 100)?.coerceAtLeast(1) ?: 100
        val statusCode = intent?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
        val charging = statusCode == BatteryManager.BATTERY_STATUS_CHARGING ||
            statusCode == BatteryManager.BATTERY_STATUS_FULL
        val plugged = intent?.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) ?: 0
        val status = when {
            statusCode == BatteryManager.BATTERY_STATUS_FULL -> "Full"
            charging && plugged == BatteryManager.BATTERY_PLUGGED_USB -> "Charging · USB"
            charging && plugged == BatteryManager.BATTERY_PLUGGED_AC -> "Charging · Power"
            charging && plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS -> "Charging · Wireless"
            charging -> "Charging"
            else -> "On battery"
        }
        return Battery((level * 100) / scale, charging, status)
    }

    fun events(context: Context): List<String> {
        return runCatching {
            val start = System.currentTimeMillis()
            val end = start + 7L * 24 * 60 * 60 * 1000
            val uri = CalendarContract.Instances.CONTENT_URI.buildUpon().let {
                android.content.ContentUris.appendId(it, start)
                android.content.ContentUris.appendId(it, end)
                it.build()
            }
            val rows = mutableListOf<String>()
            context.contentResolver.query(
                uri,
                arrayOf(CalendarContract.Instances.TITLE, CalendarContract.Instances.BEGIN),
                null,
                null,
                "${CalendarContract.Instances.BEGIN} ASC",
            )?.use { cursor ->
                val titleIdx = cursor.getColumnIndex(CalendarContract.Instances.TITLE)
                val beginIdx = cursor.getColumnIndex(CalendarContract.Instances.BEGIN)
                while (cursor.moveToNext() && rows.size < 4) {
                    val title = cursor.getString(titleIdx) ?: "Event"
                    val whenMs = cursor.getLong(beginIdx)
                    val whenLabel = DateFormat.format("EEE HH:mm", whenMs)
                    rows += "$whenLabel  $title"
                }
            }
            rows
        }.getOrElse { emptyList() }
    }

    fun nowPlaying(context: Context): String {
        val manager = context.getSystemService(Context.MEDIA_SESSION_SERVICE) as? android.media.session.MediaSessionManager
            ?: return "Now playing"
        return runCatching {
            val sessions = manager.getActiveSessions(null)
            val title = sessions.firstOrNull()?.metadata?.description?.title
            title?.toString()?.ifBlank { "Now playing" } ?: "Now playing"
        }.getOrElse { "Now playing" }
    }

    fun appLabel(context: Context, packageName: String?): String? {
        if (packageName.isNullOrBlank()) return null
        return runCatching {
            val info = context.packageManager.getApplicationInfo(packageName, 0)
            context.packageManager.getApplicationLabel(info).toString()
        }.getOrNull()
    }

    fun installedApps(context: Context, iconLimit: Int = 16): List<Map<String, Any?>> {
        val launch = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val pm = context.packageManager
        return pm.queryIntentActivities(launch, 0)
            .sortedBy { it.loadLabel(pm).toString().lowercase() }
            .mapIndexed { index, resolve ->
                val icon = if (index < iconLimit) {
                    runCatching { drawableToPng(resolve.loadIcon(pm), 72) }.getOrNull()
                } else {
                    null
                }
                mapOf(
                    "package" to resolve.activityInfo.packageName,
                    "activity" to resolve.activityInfo.name,
                    "label" to resolve.loadLabel(pm).toString(),
                    "icon" to icon,
                )
            }
    }

    private fun drawableToPng(drawable: android.graphics.drawable.Drawable, size: Int): ByteArray {
        val bitmap = android.graphics.Bitmap.createBitmap(size, size, android.graphics.Bitmap.Config.ARGB_8888)
        val canvas = android.graphics.Canvas(bitmap)
        drawable.setBounds(0, 0, size, size)
        drawable.draw(canvas)
        val out = java.io.ByteArrayOutputStream()
        bitmap.compress(android.graphics.Bitmap.CompressFormat.PNG, 85, out)
        return out.toByteArray()
    }

    fun dispatchMedia(context: Context, command: String) {
        val key = when (command) {
            "play", "playPause", "pause" -> KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE
            "next" -> KeyEvent.KEYCODE_MEDIA_NEXT
            "previous" -> KeyEvent.KEYCODE_MEDIA_PREVIOUS
            else -> return
        }
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        audio.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, key))
        audio.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_UP, key))
    }
}
