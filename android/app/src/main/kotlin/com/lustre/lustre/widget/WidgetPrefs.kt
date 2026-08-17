package com.lustre.lustre.widget

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

object WidgetPrefs {
    private const val FILE = "lustre_widgets"

    private fun prefs(context: Context) =
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun savePending(context: Context, typeId: String, json: String) {
        prefs(context).edit().putString("pending_$typeId", json).apply()
    }

    fun takePending(context: Context, typeId: String): String? {
        val value = prefs(context).getString("pending_$typeId", null)
        if (value != null) prefs(context).edit().remove("pending_$typeId").apply()
        return value
    }

    fun save(context: Context, appWidgetId: Int, typeId: String, json: String) {
        prefs(context).edit()
            .putString("id_$appWidgetId", json)
            .putString("type_$appWidgetId", typeId)
            .apply()
    }

    fun load(context: Context, appWidgetId: Int): JSONObject {
        val raw = prefs(context).getString("id_$appWidgetId", null) ?: return JSONObject()
        return runCatching { JSONObject(raw) }.getOrElse { JSONObject() }
    }

    fun typeOf(context: Context, appWidgetId: Int): String? =
        prefs(context).getString("type_$appWidgetId", null)

    fun remove(context: Context, ids: IntArray) {
        val editor = prefs(context).edit()
        ids.forEach { id ->
            editor.remove("id_$id")
            editor.remove("type_$id")
        }
        editor.apply()
    }

    fun heading(context: Context): Float = prefs(context).getFloat("heading", 0f)

    fun setHeading(context: Context, value: Float) {
        prefs(context).edit().putFloat("heading", value).apply()
    }

    fun jsonArray(obj: JSONObject, key: String): List<String> {
        val raw = obj.opt(key) ?: return emptyList()
        if (raw is JSONArray) {
            return buildList {
                for (i in 0 until raw.length()) add(raw.optString(i))
            }
        }
        if (raw is List<*>) return raw.map { it.toString() }
        return emptyList()
    }

    fun persistMedia(context: Context, raw: String): String {
        val json = runCatching { JSONObject(raw) }.getOrElse { JSONObject() }
        json.optString("photo").takeIf { it.isNotBlank() }?.let {
            json.put("photo", copyFile(context, it))
        }
        val slides = jsonArray(json, "slides")
        if (slides.isNotEmpty()) {
            val copied = org.json.JSONArray()
            slides.forEach { copied.put(copyFile(context, it)) }
            json.put("slides", copied)
        }
        return json.toString()
    }

    private fun copyFile(context: Context, path: String): String {
        val src = java.io.File(path)
        if (!src.exists()) return path
        val dir = java.io.File(context.filesDir, "widget_media").apply { mkdirs() }
        val dest = java.io.File(dir, "${System.currentTimeMillis()}_${src.name}")
        src.copyTo(dest, overwrite = true)
        return dest.absolutePath
    }
}
