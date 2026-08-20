package com.lustre.lustre.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.util.Log

object ThemedIconApplier {
    private const val TAG = "LustreIcons"

    fun isXiaomi(): Boolean {
        val manufacturer = Build.MANUFACTURER.lowercase()
        val brand = Build.BRAND.lowercase()
        if (listOf("xiaomi", "redmi", "poco", "blackshark").any {
                manufacturer.contains(it) || brand.contains(it)
            }
        ) {
            return true
        }
        return !miuiVersion().isNullOrBlank()
    }

    fun capabilities(context: Context): Map<String, Any> {
        val pinShortcuts = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.getSystemService(ShortcutManager::class.java)?.isRequestPinShortcutSupported == true
        } else {
            false
        }
        val pinWidgets = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            AppWidgetManager.getInstance(context).isRequestPinAppWidgetSupported
        } else {
            false
        }
        return mapOf(
            "xiaomi" to isXiaomi(),
            "pinShortcuts" to pinShortcuts,
            "pinWidgets" to pinWidgets,
        )
    }

    fun apply(
        context: Context,
        packageName: String,
        label: String,
        activity: String?,
        iconBytes: ByteArray?,
        preferWidget: Boolean,
    ): Map<String, Any> {
        val launch = launchIntent(context, packageName, activity)
            ?: return mapOf("ok" to false, "method" to "none")
        val bitmap = iconBitmap(iconBytes)

        if (preferWidget) {
            val ok = pinWidget(context, packageName, label, iconBytes)
            Log.i(TAG, "widget $packageName $ok")
            return mapOf("ok" to ok, "method" to "widget")
        }

        if (isXiaomi()) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                AppWidgetManager.getInstance(context).isRequestPinAppWidgetSupported
            ) {
                val ok = pinWidget(context, packageName, label, iconBytes)
                Log.i(TAG, "xiaomi widget $packageName $ok")
                if (ok) return mapOf("ok" to true, "method" to "widget")
            }
            val ok = installShortcut(context, launch, label, bitmap)
            Log.i(TAG, "xiaomi shortcut $packageName $ok")
            return mapOf("ok" to ok, "method" to "broadcast")
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = context.getSystemService(ShortcutManager::class.java)
            if (manager?.isRequestPinShortcutSupported == true) {
                val ok = pinShortcut(context, manager, packageName, label, launch, bitmap)
                if (ok) return mapOf("ok" to true, "method" to "pinShortcut")
            }
        }

        if (installShortcut(context, launch, label, bitmap)) {
            return mapOf("ok" to true, "method" to "broadcast")
        }

        val widget = pinWidget(context, packageName, label, iconBytes)
        return mapOf("ok" to widget, "method" to if (widget) "widget" else "none")
    }

    fun openHomeShortcutPermission(context: Context): Boolean {
        val pkg = context.packageName
        val attempts = listOf(
            Intent("miui.intent.action.APP_PERM_EDITOR")
                .setClassName("com.miui.securitycenter", "com.miui.permcenter.permissions.PermissionsEditorActivity")
                .putExtra("extra_pkgname", pkg),
            Intent("miui.intent.action.APP_PERM_EDITOR")
                .setClassName("com.miui.securitycenter", "com.miui.permcenter.permissions.AppPermissionsEditorActivity")
                .putExtra("extra_pkgname", pkg),
            Intent("miui.intent.action.APP_PERM_EDITOR").putExtra("extra_pkgname", pkg),
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).setData(Uri.parse("package:$pkg")),
        )
        for (intent in attempts) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            val launched = runCatching {
                context.startActivity(intent)
                true
            }.getOrDefault(false)
            if (launched) return true
        }
        return false
    }

    private fun miuiVersion(): String? {
        return runCatching {
            val clazz = Class.forName("android.os.SystemProperties")
            val value = clazz.getMethod("get", String::class.java).invoke(null, "ro.miui.ui.version.name") as? String
            value?.takeIf { it.isNotBlank() }
        }.getOrNull()
    }

    private fun launchIntent(context: Context, packageName: String, activity: String?): Intent? {
        val base = if (!activity.isNullOrBlank()) {
            Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_LAUNCHER)
                setClassName(packageName, activity)
            }
        } else {
            context.packageManager.getLaunchIntentForPackage(packageName)
        } ?: return null
        return Intent(base).apply {
            action = Intent.ACTION_MAIN
            addCategory(Intent.CATEGORY_LAUNCHER)
            flags = 0
        }
    }

    private fun iconBitmap(iconBytes: ByteArray?): Bitmap {
        val decoded = if (iconBytes != null) {
            BitmapFactory.decodeByteArray(iconBytes, 0, iconBytes.size)
        } else {
            null
        }
        val source = decoded ?: Bitmap.createBitmap(128, 128, Bitmap.Config.ARGB_8888)
        return scale(source, 128)
    }

    private fun scale(source: Bitmap, size: Int): Bitmap {
        if (source.width == size && source.height == size) return source
        return Bitmap.createScaledBitmap(source, size, size, true)
    }

    private fun installShortcut(context: Context, launch: Intent, label: String, icon: Bitmap): Boolean {
        val extras = Bundle().apply {
            putParcelable(Intent.EXTRA_SHORTCUT_INTENT, launch)
            putString(Intent.EXTRA_SHORTCUT_NAME, label.take(24))
            putParcelable(Intent.EXTRA_SHORTCUT_ICON, icon)
            putBoolean("duplicate", false)
        }
        val actions = listOf("com.android.launcher.action.INSTALL_SHORTCUT")
        var sent = false
        for (action in actions) {
            val intent = Intent(action).putExtras(extras)
            sent = runCatching {
                context.sendBroadcast(intent)
                true
            }.getOrDefault(false) || sent
        }
        return sent
    }

    private fun pinShortcut(
        context: Context,
        manager: ShortcutManager,
        packageName: String,
        label: String,
        launch: Intent,
        bitmap: Bitmap,
    ): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val icon = android.graphics.drawable.Icon.createWithBitmap(bitmap)
        val shortcut = ShortcutInfo.Builder(context, "lustre.icon.$packageName")
            .setShortLabel(label.take(24))
            .setLongLabel(label)
            .setIcon(icon)
            .setIntent(launch)
            .build()
        return runCatching { manager.requestPinShortcut(shortcut, null) }.getOrDefault(false)
    }

    private fun pinWidget(
        context: Context,
        packageName: String,
        label: String,
        iconBytes: ByteArray?,
    ): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val manager = AppWidgetManager.getInstance(context)
        if (!manager.isRequestPinAppWidgetSupported) return false
        ThemedIconStore.enqueue(context, packageName, label, iconBytes)
        return runCatching {
            manager.requestPinAppWidget(
                ComponentName(context, ThemedIconProvider::class.java),
                null,
                null,
            )
        }.getOrDefault(false)
    }

    fun launchPendingIntent(context: Context, packageName: String, activity: String?): PendingIntent {
        val launch = launchIntent(context, packageName, activity)
            ?: Intent(context, com.lustre.lustre.MainActivity::class.java)
        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return PendingIntent.getActivity(
            context,
            packageName.hashCode(),
            launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
