package com.lustre.lustre.widget

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context

object WidgetRegistry {
    data class Spec(
        val typeId: String,
        val clazz: Class<out LustreWidgetProvider>,
        val label: String,
    )

    val all = listOf(
        Spec("clock_minimal", ClockMinimalProvider::class.java, "Minimal Glass Clock"),
        Spec("clock_large", ClockLargeProvider::class.java, "Large Glass Clock"),
        Spec("clock_digital", ClockDigitalProvider::class.java, "Digital Glass Clock"),
        Spec("clock_date", ClockDateProvider::class.java, "Glass Clock + Date"),
        Spec("clock_day", ClockDayProvider::class.java, "Glass Clock + Day"),
        Spec("clock_premium", ClockPremiumProvider::class.java, "Premium Blur Clock"),
        Spec("battery_percent", BatteryPercentProvider::class.java, "Glass Battery Percentage"),
        Spec("battery_circular", BatteryCircularProvider::class.java, "Circular Glass Battery"),
        Spec("battery_status", BatteryStatusProvider::class.java, "Battery + Charging Status"),
        Spec("calendar_date", CalendarDateProvider::class.java, "Glass Date Calendar"),
        Spec("calendar_month", CalendarMonthProvider::class.java, "Monthly Glass Calendar"),
        Spec("calendar_events", CalendarEventsProvider::class.java, "Today + Upcoming Events"),
        Spec("photo_glass", PhotoGlassProvider::class.java, "Glass Photo"),
        Spec("photo_rounded", PhotoRoundedProvider::class.java, "Rounded Photo"),
        Spec("photo_slideshow", PhotoSlideshowProvider::class.java, "Photo Slideshow"),
        Spec("quote_motivation", QuoteMotivationProvider::class.java, "Motivation Quote"),
        Spec("quote_positive", QuotePositiveProvider::class.java, "Positive Quote"),
        Spec("quote_wisdom", QuoteWisdomProvider::class.java, "Daily Wisdom"),
        Spec("compass_glass", CompassGlassProvider::class.java, "Glass Compass"),
        Spec("compass_minimal", CompassMinimalProvider::class.java, "Minimal Compass"),
        Spec("music_glass", MusicGlassProvider::class.java, "Glass Music Player"),
        Spec("music_minimal", MusicMinimalProvider::class.java, "Minimal Music Controls"),
        Spec("shortcut_app", ShortcutAppProvider::class.java, "App Shortcut"),
        Spec("shortcut_favorite", ShortcutFavoriteProvider::class.java, "Favorite App"),
        Spec("shortcut_quick", ShortcutQuickProvider::class.java, "Quick Launch"),
    )

    fun spec(typeId: String) = all.first { it.typeId == typeId }

    fun component(context: Context, typeId: String) =
        ComponentName(context, spec(typeId).clazz)

    fun refreshAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        all.forEach { spec ->
            val ids = manager.getAppWidgetIds(ComponentName(context, spec.clazz))
            if (ids.isNotEmpty()) {
                WidgetRenderer.updateAll(context, manager, ids, spec.typeId)
            }
        }
    }

    fun refreshKind(context: Context, predicate: (String) -> Boolean) {
        val manager = AppWidgetManager.getInstance(context)
        all.filter { predicate(it.typeId) }.forEach { spec ->
            val ids = manager.getAppWidgetIds(ComponentName(context, spec.clazz))
            if (ids.isNotEmpty()) {
                WidgetRenderer.updateAll(context, manager, ids, spec.typeId)
            }
        }
    }

    fun hasCompass(context: Context): Boolean {
        val manager = AppWidgetManager.getInstance(context)
        return listOf(CompassGlassProvider::class.java, CompassMinimalProvider::class.java).any {
            manager.getAppWidgetIds(ComponentName(context, it)).isNotEmpty()
        }
    }
}
