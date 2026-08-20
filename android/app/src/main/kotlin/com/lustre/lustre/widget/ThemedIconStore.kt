package com.lustre.lustre.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.graphics.BitmapFactory
import android.view.View
import android.widget.RemoteViews
import com.lustre.lustre.R
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

object ThemedIconStore {
    private const val FILE = "lustre_themed_icons"
    private const val QUEUE = "queue"

    private fun prefs(context: Context) =
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun enqueue(context: Context, packageName: String, label: String, iconBytes: ByteArray?) {
        val iconPath = saveIcon(context, packageName, iconBytes)
        val item = JSONObject()
            .put("package", packageName)
            .put("label", label)
            .put("iconPath", iconPath)
        val queue = queue(context)
        queue.put(item)
        prefs(context).edit().putString(QUEUE, queue.toString()).apply()
    }

    fun bindNext(context: Context, widgetId: Int): JSONObject? {
        val existing = load(context, widgetId)
        if (existing != null) return existing
        val queue = queue(context)
        if (queue.length() == 0) return null
        val next = queue.getJSONObject(0)
        val rest = JSONArray()
        for (i in 1 until queue.length()) rest.put(queue.getJSONObject(i))
        prefs(context).edit()
            .putString(QUEUE, rest.toString())
            .putString("id_$widgetId", next.toString())
            .apply()
        return next
    }

    fun load(context: Context, widgetId: Int): JSONObject? {
        val raw = prefs(context).getString("id_$widgetId", null) ?: return null
        return runCatching { JSONObject(raw) }.getOrNull()
    }

    fun remove(context: Context, ids: IntArray) {
        val editor = prefs(context).edit()
        ids.forEach { editor.remove("id_$it") }
        editor.apply()
    }

    fun render(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { id ->
            val cfg = bindNext(context, id)
            val views = RemoteViews(context.packageName, R.layout.widget_themed_icon)
            val packageName = cfg?.optString("package").orEmpty()
            val iconPath = cfg?.optString("iconPath").orEmpty()
            val bitmap = iconPath.takeIf { it.isNotBlank() }?.let { BitmapFactory.decodeFile(it) }
            if (bitmap != null) {
                views.setImageViewBitmap(R.id.themed_icon, bitmap)
                views.setViewVisibility(R.id.themed_icon, View.VISIBLE)
            }
            if (packageName.isNotBlank()) {
                views.setOnClickPendingIntent(
                    R.id.themed_root,
                    ThemedIconApplier.launchPendingIntent(context, packageName, null),
                )
            }
            manager.updateAppWidget(id, views)
        }
    }

    private fun queue(context: Context): JSONArray {
        val raw = prefs(context).getString(QUEUE, null) ?: return JSONArray()
        return runCatching { JSONArray(raw) }.getOrElse { JSONArray() }
    }

    private fun saveIcon(context: Context, packageName: String, iconBytes: ByteArray?): String {
        if (iconBytes == null) return ""
        val dir = File(context.filesDir, "themed_icons").apply { mkdirs() }
        val file = File(dir, "${packageName.replace('.', '_')}.png")
        file.writeBytes(iconBytes)
        return file.absolutePath
    }
}

class ThemedIconProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        ThemedIconStore.render(context, appWidgetManager, appWidgetIds)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        ThemedIconStore.remove(context, appWidgetIds)
    }
}
