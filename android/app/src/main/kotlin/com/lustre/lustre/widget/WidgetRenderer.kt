package com.lustre.lustre.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.widget.RemoteViews
import com.lustre.lustre.R
import org.json.JSONObject
import java.io.File
import java.util.Calendar
import java.util.GregorianCalendar
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

object WidgetRenderer {
    fun updateAll(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray,
        typeId: String,
    ) {
        ids.forEach { id ->
            var json = WidgetPrefs.load(context, id)
            if (json.length() == 0) {
                val pending = WidgetPrefs.takePending(context, typeId)
                if (pending != null) {
                    json = JSONObject(pending)
                    WidgetPrefs.save(context, id, typeId, pending)
                } else {
                    WidgetPrefs.save(context, id, typeId, json.toString())
                }
            }
            if (json.optString("look") == "led" && !json.has("glassColor")) {
                json.put("glassColor", 0xFF000000.toInt())
                json.put("textColor", 0xFF39FF14.toInt())
                json.put("showBorder", false)
                if (!json.has("backgroundOpacity")) json.put("backgroundOpacity", 1.0)
            }
            val views = build(context, id, typeId, json)
            manager.updateAppWidget(id, views)
        }
    }

    private fun build(context: Context, appWidgetId: Int, typeId: String, cfg: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_frame)
        val density = context.resources.displayMetrics.density
        val options = AppWidgetManager.getInstance(context).getAppWidgetOptions(appWidgetId)
        val widthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).takeIf { it > 0 } ?: 180
        val heightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT).takeIf { it > 0 } ?: 110
        val width = (widthDp * density).toInt().coerceAtLeast(200)
        val height = (heightDp * density).toInt().coerceAtLeast(140)
        val textColor = cfg.optInt("textColor", 0xFFFFFFFF.toInt())
        val accentColor = cfg.optInt("accentColor", 0xFF7B5CFF.toInt())
        val fontSize = cfg.optDouble("fontSize", 18.0).toFloat()
        val radius = (cfg.optDouble("borderRadius", 28.0) * density).toFloat()
        val time24 = cfg.optBoolean("time24", true)
        val showSeconds = cfg.optBoolean("showSeconds", false)
        val showDate = cfg.optBoolean("showDate", true)
        val look = cfg.optString("look", "glass")
        val cityTz = cfg.optString("cityTz")
        val dateFormat = cfg.optString("dateFormat", "EEE d MMM")

        views.setImageViewBitmap(R.id.glass_bg, glassPanel(width, height, cfg, radius))
        hideAll(views)
        views.setInt(R.id.content, "setGravity", gravityOf(cfg.optString("alignment", "center")))
        views.setTextColor(R.id.title, textColor)
        views.setTextColor(R.id.subtitle, textColor)
        views.setTextColor(R.id.clock, textColor)
        views.setTextViewTextSize(R.id.title, TypedValue.COMPLEX_UNIT_SP, fontSize)
        views.setTextViewTextSize(R.id.subtitle, TypedValue.COMPLEX_UNIT_SP, (fontSize * 0.7f))
        views.setTextViewTextSize(R.id.clock, TypedValue.COMPLEX_UNIT_SP, fontSize + 14)
        views.setOnClickPendingIntent(R.id.root, LustreWidgetProvider.openAppIntent(context))

        when (typeId) {
            "clock_minimal", "clock_large" -> {
                views.setViewVisibility(R.id.analog, View.VISIBLE)
            }
            "clock_digital", "clock_date", "clock_day", "clock_premium" -> {
                val twelve = when {
                    showSeconds && time24 -> "HH:mm:ss"
                    showSeconds -> "h:mm:ss a"
                    time24 -> "HH:mm"
                    else -> "h:mm a"
                }
                val twentyFour = twelve
                if (look == "led") {
                    views.setTextViewTextSize(R.id.clock, TypedValue.COMPLEX_UNIT_SP, fontSize + 18)
                    views.setViewVisibility(R.id.title, View.VISIBLE)
                    views.setTextViewText(R.id.title, if (showSeconds) "HOUR     MIN     SEC" else "HOUR     MIN")
                    views.setTextViewTextSize(R.id.title, TypedValue.COMPLEX_UNIT_SP, 10f)
                    val led = if (showSeconds) {
                        if (time24) "HH : mm : ss" else "hh : mm : ss"
                    } else {
                        if (time24) "HH : mm" else "hh : mm"
                    }
                    showClock(views, led, led, if (showDate) dateFormat else null)
                } else if (typeId == "clock_digital") {
                    showClock(views, twelve, twentyFour, if (showDate) dateFormat else null)
                } else if (typeId == "clock_date") {
                    showClock(views, twelve, twentyFour, if (showDate) dateFormat.ifBlank { "EEE, MMM d" } else null)
                } else if (typeId == "clock_day") {
                    showClock(views, twelve, twentyFour, if (showDate) "EEEE" else null)
                } else {
                    views.setTextViewTextSize(R.id.clock, TypedValue.COMPLEX_UNIT_SP, fontSize + 22)
                    showClock(views, twelve, twentyFour, if (showDate) "MMMM d" else null)
                }
                if (cityTz.isNotBlank()) {
                    views.setString(R.id.clock, "setTimeZone", cityTz)
                }
            }
            "battery_percent" -> {
                val battery = SystemInfo.battery(context)
                val layout = cfg.optString("selectedLayout")
                val showPercent = cfg.optBoolean("showPercent", true)
                val showCharging = cfg.optBoolean("showCharging", true)
                if (layout == "circular") {
                    views.setViewVisibility(R.id.art, View.VISIBLE)
                    views.setImageViewBitmap(
                        R.id.art,
                        batteryRing(width, height, battery.percent, accentColor, showPercent),
                    )
                } else if (layout == "linear") {
                    views.setViewVisibility(R.id.art, View.VISIBLE)
                    views.setImageViewBitmap(
                        R.id.art,
                        batteryBar(width, height, battery.percent, accentColor, textColor, showPercent, showCharging && battery.charging),
                    )
                } else {
                    val title = if (showPercent) "${battery.percent}%" else "Battery"
                    val subtitle = when {
                        !showCharging -> null
                        battery.charging -> "Charging"
                        else -> "Battery"
                    }
                    showText(views, title, subtitle)
                }
            }
            "battery_circular" -> {
                val battery = SystemInfo.battery(context)
                views.setViewVisibility(R.id.art, View.VISIBLE)
                views.setImageViewBitmap(
                    R.id.art,
                    batteryRing(width, height, battery.percent, accentColor, cfg.optBoolean("showPercent", true)),
                )
            }
            "battery_status" -> {
                val battery = SystemInfo.battery(context)
                val showPercent = cfg.optBoolean("showPercent", true)
                val showCharging = cfg.optBoolean("showCharging", true)
                val title = if (showPercent) "${battery.percent}%" else "Battery"
                val subtitle = if (showCharging) battery.status else null
                showText(views, title, subtitle)
            }
            "calendar_date" -> {
                val now = Calendar.getInstance()
                val showMonth = cfg.optBoolean("showMonth", true)
                val showWeekday = cfg.optBoolean("showWeekday", true)
                val day = now.get(Calendar.DAY_OF_MONTH).toString()
                val parts = buildList {
                    if (showWeekday) add(android.text.format.DateFormat.format("EEEE", now).toString())
                    if (showMonth) add(android.text.format.DateFormat.format("MMMM", now).toString())
                }
                showText(views, day, parts.joinToString(", ").ifBlank { null })
            }
            "calendar_month" -> {
                views.setViewVisibility(R.id.art, View.VISIBLE)
                views.setImageViewBitmap(
                    R.id.art,
                    monthGrid(width, height, textColor, accentColor, cfg.optBoolean("showMonth", true)),
                )
            }
            "calendar_events" -> {
                val events = SystemInfo.events(context)
                val now = android.text.format.DateFormat.format("EEEE, MMM d", Calendar.getInstance())
                val body = if (events.isEmpty()) "No upcoming events" else events.take(3).joinToString("\n")
                showText(views, now.toString(), body)
            }
            "photo_glass", "photo_rounded", "photo_slideshow" -> {
                val path = photoPath(cfg, typeId)
                views.setViewVisibility(R.id.art, View.VISIBLE)
                val bmp = loadPhoto(path, width, height, cfg)
                if (bmp != null) views.setImageViewBitmap(R.id.art, bmp)
            }
            "quote_motivation", "quote_positive", "quote_wisdom" -> {
                val quote = Quotes.daily(typeId)
                showText(views, "“${quote.first}”", quote.second)
            }
            "compass_glass", "compass_minimal" -> {
                views.setViewVisibility(R.id.art, View.VISIBLE)
                views.setImageViewBitmap(
                    R.id.art,
                    compass(width, height, WidgetPrefs.heading(context), textColor, typeId == "compass_minimal"),
                )
            }
            "music_glass", "music_minimal" -> {
                if (typeId == "music_glass") {
                    views.setViewVisibility(R.id.title, View.VISIBLE)
                    views.setTextViewText(R.id.title, SystemInfo.nowPlaying(context))
                }
                views.setViewVisibility(R.id.music_row, View.VISIBLE)
                bindMedia(context, views)
            }
            "shortcut_app", "shortcut_favorite", "shortcut_quick" -> {
                val pkg = cfg.optString("package")
                val label = SystemInfo.appLabel(context, pkg) ?: "Choose app"
                showText(views, label, if (typeId == "shortcut_favorite") "Favorite" else "Open")
                val launch = context.packageManager.getLaunchIntentForPackage(pkg)
                if (launch != null) {
                    views.setOnClickPendingIntent(
                        R.id.root,
                        PendingIntent.getActivity(
                            context,
                            appWidgetId,
                            launch,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                        ),
                    )
                }
            }
        }
        return views
    }

    private fun hideAll(views: RemoteViews) {
        listOf(R.id.analog, R.id.clock, R.id.title, R.id.subtitle, R.id.art, R.id.music_row).forEach {
            views.setViewVisibility(it, View.GONE)
        }
    }

    private fun showClock(views: RemoteViews, twelve: String, twentyFour: String, subtitleFormat: String?) {
        views.setViewVisibility(R.id.clock, View.VISIBLE)
        views.setCharSequence(R.id.clock, "setFormat12Hour", twelve)
        views.setCharSequence(R.id.clock, "setFormat24Hour", twentyFour)
        if (subtitleFormat != null) {
            views.setViewVisibility(R.id.subtitle, View.VISIBLE)
            views.setCharSequence(R.id.subtitle, "setText", android.text.format.DateFormat.format(subtitleFormat, Calendar.getInstance()))
        }
    }

    private fun showText(views: RemoteViews, title: String, subtitle: String?) {
        views.setViewVisibility(R.id.title, View.VISIBLE)
        views.setTextViewText(R.id.title, title)
        if (!subtitle.isNullOrBlank()) {
            views.setViewVisibility(R.id.subtitle, View.VISIBLE)
            views.setTextViewText(R.id.subtitle, subtitle)
        }
    }

    private fun bindMedia(context: Context, views: RemoteViews) {
        views.setOnClickPendingIntent(R.id.btn_prev, MediaReceiver.intent(context, "previous"))
        views.setOnClickPendingIntent(R.id.btn_play, MediaReceiver.intent(context, "playPause"))
        views.setOnClickPendingIntent(R.id.btn_next, MediaReceiver.intent(context, "next"))
    }

    private fun gravityOf(alignment: String) = when (alignment) {
        "left" -> Gravity.START or Gravity.CENTER_VERTICAL
        "right" -> Gravity.END or Gravity.CENTER_VERTICAL
        else -> Gravity.CENTER
    }

    private fun photoPath(cfg: JSONObject, typeId: String): String? {
        if (typeId == "photo_slideshow") {
            val slides = WidgetPrefs.jsonArray(cfg, "slides")
            if (slides.isEmpty()) return cfg.optString("photo").ifBlank { null }
            val index = ((System.currentTimeMillis() / 300_000L) % slides.size).toInt()
            return slides[index]
        }
        return cfg.optString("photo").ifBlank { null }
    }

    private fun loadPhoto(path: String?, width: Int, height: Int, cfg: JSONObject): Bitmap? {
        if (path.isNullOrBlank()) return null
        val file = File(path)
        if (!file.exists()) return null
        val bmp = BitmapFactory.decodeFile(path) ?: return null
        val scaled = Bitmap.createScaledBitmap(bmp, width, height, true)
        val radius = (cfg.optDouble("borderRadius", 28.0) * 2).toFloat().coerceIn(8f, width / 2f)
        val round = cfg.optString("frameStyle") != "square"
        val out = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        if (round) {
            canvas.drawRoundRect(RectF(0f, 0f, width.toFloat(), height.toFloat()), radius, radius, paint)
            paint.xfermode = android.graphics.PorterDuffXfermode(android.graphics.PorterDuff.Mode.SRC_IN)
        }
        canvas.drawBitmap(scaled, 0f, 0f, paint)
        val overlay = cfg.optInt("overlayColor", 0)
        if (overlay != 0 && (overlay ushr 24) > 0) {
            val overlayPaint = Paint().apply { color = overlay }
            canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), overlayPaint)
        }
        return out
    }

    private fun glassPanel(width: Int, height: Int, cfg: JSONObject, radius: Float): Bitmap {
        val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val mode = cfg.optString("backgroundMode", "solid")
        val opacity = if (mode == "transparent") 0.0 else cfg.optDouble("backgroundOpacity", 0.22).coerceIn(0.0, 1.0)
        val color = cfg.optInt("glassColor", 0xFFFFFFFF.toInt())
        val end = cfg.optInt("gradientEnd", 0xFF7EE0D6.toInt())
        val alpha = (opacity * 255).toInt().coerceIn(0, 255)
        val rect = RectF(2f, 2f, width - 2f, height - 2f)
        val fill = Paint(Paint.ANTI_ALIAS_FLAG)
        val useGradient = mode == "gradient" || cfg.optString("style") == "gradient"
        if (useGradient && alpha > 0) {
            val start = (alpha shl 24) or (color and 0x00FFFFFF)
            val stop = (alpha shl 24) or (end and 0x00FFFFFF)
            val direction = cfg.optString("gradientDirection", "tlbr")
            val x1: Float
            val y1: Float
            val x2: Float
            val y2: Float
            when (direction) {
                "tb" -> {
                    x1 = 0f; y1 = 0f; x2 = 0f; y2 = height.toFloat()
                }
                "lr" -> {
                    x1 = 0f; y1 = 0f; x2 = width.toFloat(); y2 = 0f
                }
                else -> {
                    x1 = 0f; y1 = 0f; x2 = width.toFloat(); y2 = height.toFloat()
                }
            }
            fill.shader = android.graphics.LinearGradient(
                x1, y1, x2, y2,
                start, stop,
                android.graphics.Shader.TileMode.CLAMP,
            )
        } else {
            fill.color = (alpha shl 24) or (color and 0x00FFFFFF)
        }
        canvas.drawRoundRect(rect, radius, radius, fill)
        if (cfg.optBoolean("showBorder", true)) {
            val stroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = 2f
                this.color = 0x55FFFFFF
            }
            canvas.drawRoundRect(rect, radius, radius, stroke)
        }
        return bmp
    }

    private fun batteryRing(width: Int, height: Int, percent: Int, color: Int, showPercent: Boolean): Bitmap {
        val size = min(width, height)
        val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val pad = size * 0.16f
        val rect = RectF(pad, pad, size - pad, size - pad)
        val bg = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = size * 0.07f
            this.color = color and 0x00FFFFFF or 0x33000000
        }
        val fg = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeCap = Paint.Cap.ROUND
            strokeWidth = size * 0.07f
            this.color = color
        }
        canvas.drawArc(rect, 0f, 360f, false, bg)
        canvas.drawArc(rect, -90f, 360f * percent / 100f, false, fg)
        if (showPercent) {
            val text = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                this.color = color
                textAlign = Paint.Align.CENTER
                textSize = size * 0.18f
                typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.NORMAL)
            }
            canvas.drawText("$percent%", size / 2f, size / 2f + text.textSize / 3f, text)
        }
        return bmp
    }

    private fun batteryBar(
        width: Int,
        height: Int,
        percent: Int,
        accent: Int,
        textColor: Int,
        showPercent: Boolean,
        charging: Boolean,
    ): Bitmap {
        val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val pad = width * 0.12f
        val barH = height * 0.12f
        val top = height * 0.55f
        val bg = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = textColor and 0x00FFFFFF or 0x33000000 }
        val fg = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = accent }
        val rect = RectF(pad, top, width - pad, top + barH)
        canvas.drawRoundRect(rect, barH, barH, bg)
        val fill = RectF(pad, top, pad + (width - pad * 2) * percent / 100f, top + barH)
        canvas.drawRoundRect(fill, barH, barH, fg)
        if (showPercent) {
            val text = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = textColor
                textAlign = Paint.Align.CENTER
                textSize = height * 0.22f
            }
            val label = if (charging) "$percent%  Charging" else "$percent%"
            canvas.drawText(label, width / 2f, top - text.textSize * 0.4f, text)
        }
        return bmp
    }

    private fun monthGrid(width: Int, height: Int, color: Int, accent: Int, showMonth: Boolean): Bitmap {
        val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val cal = GregorianCalendar()
        val today = cal.get(Calendar.DAY_OF_MONTH)
        cal.set(Calendar.DAY_OF_MONTH, 1)
        val first = cal.get(Calendar.DAY_OF_WEEK) - 1
        val days = cal.getActualMaximum(Calendar.DAY_OF_MONTH)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            textAlign = Paint.Align.CENTER
            textSize = min(width, height) / 16f
        }
        val title = android.text.format.DateFormat.format("MMMM y", Calendar.getInstance()).toString()
        if (showMonth) canvas.drawText(title, width / 2f, paint.textSize * 1.4f, paint)
        val cellW = width / 7f
        val cellH = (height - paint.textSize * 2.2f) / 6f
        for (i in 0 until days) {
            val slot = first + i
            val col = slot % 7
            val row = slot / 7
            val x = col * cellW + cellW / 2f
            val y = paint.textSize * 2.4f + row * cellH
            val day = i + 1
            if (day == today) {
                canvas.drawCircle(x, y - paint.textSize / 3f, cellW * 0.28f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    this.color = accent
                })
            }
            canvas.drawText(day.toString(), x, y, paint)
        }
        return bmp
    }

    private fun compass(width: Int, height: Int, heading: Float, color: Int, minimal: Boolean): Bitmap {
        val size = min(width, height)
        val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        canvas.translate(size / 2f, size / 2f)
        canvas.rotate(-heading)
        val r = size * 0.36f
        val ring = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 2f
            this.color = color
        }
        canvas.drawCircle(0f, 0f, r, ring)
        val needle = Paint(Paint.ANTI_ALIAS_FLAG).apply { this.color = color }
        val path = android.graphics.Path().apply {
            moveTo(0f, -r + 8)
            lineTo(-10f, 14f)
            lineTo(10f, 14f)
            close()
        }
        canvas.drawPath(path, needle)
        if (!minimal) {
            val text = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                this.color = color
                textAlign = Paint.Align.CENTER
                textSize = 28f
            }
            canvas.drawText("N", 0f, -r + 36f, text)
        }
        return bmp
    }
}

object Quotes {
    private val motivation = listOf(
        "Begin before the mood arrives." to "Lustre",
        "Quiet work still counts." to "Lustre",
        "One honest hour can turn a day." to "Lustre",
        "Make it smaller, then start." to "Lustre",
        "Direction beats intensity." to "Lustre",
        "Finish the next true thing." to "Lustre",
        "Practice is a form of hope." to "Lustre",
        "The draft is allowed to be ugly." to "Lustre",
        "Protect the first twenty minutes." to "Lustre",
        "Leave the desk kinder than you found it." to "Lustre",
    )
    private val positive = listOf(
        "There is room for a gentle pace." to "Lustre",
        "Soft light still warms a room." to "Lustre",
        "You can start again at 2 p.m." to "Lustre",
        "Kindness is a practical skill." to "Lustre",
        "Let today be enough." to "Lustre",
        "Breathe once, then choose." to "Lustre",
        "Good enough can be beautiful." to "Lustre",
        "The window is still there." to "Lustre",
        "You are allowed to rest on purpose." to "Lustre",
        "A clear desk is a small mercy." to "Lustre",
    )
    private val wisdom = listOf(
        "You have power over your mind — not outside events." to "Marcus Aurelius",
        "We suffer more in imagination than in reality." to "Seneca",
        "No man is free who is not master of himself." to "Epictetus",
        "The obstacle is the way." to "Marcus Aurelius",
        "If it is not right, do not do it." to "Marcus Aurelius",
        "Measure twice. Speak once." to "Lustre",
        "What you repeat, you become." to "Lustre",
        "A still pond shows the sky more clearly." to "Lustre",
        "Leave margin in the day." to "Lustre",
        "Luck is preparation meeting opportunity." to "Seneca",
    )

    fun daily(typeId: String): Pair<String, String> {
        val list = when (typeId) {
            "quote_motivation" -> motivation
            "quote_positive" -> positive
            else -> wisdom
        }
        val day = Calendar.getInstance().get(Calendar.DAY_OF_YEAR)
        return list[day % list.size]
    }
}
