package com.lustre.lustre.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.os.Bundle
import com.lustre.lustre.MainActivity

abstract class LustreWidgetProvider : AppWidgetProvider() {
    abstract val typeId: String

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        WidgetRenderer.updateAll(context, appWidgetManager, appWidgetIds, typeId)
        if (typeId.startsWith("compass")) CompassService.start(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        WidgetRenderer.updateAll(context, appWidgetManager, intArrayOf(appWidgetId), typeId)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        WidgetPrefs.remove(context, appWidgetIds)
    }

    override fun onDisabled(context: Context) {
        if (typeId.startsWith("compass") && !WidgetRegistry.hasCompass(context)) {
            CompassService.stop(context)
        }
    }

    companion object {
        fun openAppIntent(context: Context): PendingIntent {
            val intent = Intent(context, MainActivity::class.java)
            return PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }
}

class ClockMinimalProvider : LustreWidgetProvider() { override val typeId = "clock_minimal" }
class ClockLargeProvider : LustreWidgetProvider() { override val typeId = "clock_large" }
class ClockDigitalProvider : LustreWidgetProvider() { override val typeId = "clock_digital" }
class ClockDateProvider : LustreWidgetProvider() { override val typeId = "clock_date" }
class ClockDayProvider : LustreWidgetProvider() { override val typeId = "clock_day" }
class ClockPremiumProvider : LustreWidgetProvider() { override val typeId = "clock_premium" }
class BatteryPercentProvider : LustreWidgetProvider() { override val typeId = "battery_percent" }
class BatteryCircularProvider : LustreWidgetProvider() { override val typeId = "battery_circular" }
class BatteryStatusProvider : LustreWidgetProvider() { override val typeId = "battery_status" }
class CalendarDateProvider : LustreWidgetProvider() { override val typeId = "calendar_date" }
class CalendarMonthProvider : LustreWidgetProvider() { override val typeId = "calendar_month" }
class CalendarEventsProvider : LustreWidgetProvider() { override val typeId = "calendar_events" }
class PhotoGlassProvider : LustreWidgetProvider() { override val typeId = "photo_glass" }
class PhotoRoundedProvider : LustreWidgetProvider() { override val typeId = "photo_rounded" }
class PhotoSlideshowProvider : LustreWidgetProvider() { override val typeId = "photo_slideshow" }
class QuoteMotivationProvider : LustreWidgetProvider() { override val typeId = "quote_motivation" }
class QuotePositiveProvider : LustreWidgetProvider() { override val typeId = "quote_positive" }
class QuoteWisdomProvider : LustreWidgetProvider() { override val typeId = "quote_wisdom" }
class CompassGlassProvider : LustreWidgetProvider() { override val typeId = "compass_glass" }
class CompassMinimalProvider : LustreWidgetProvider() { override val typeId = "compass_minimal" }
class MusicGlassProvider : LustreWidgetProvider() { override val typeId = "music_glass" }
class MusicMinimalProvider : LustreWidgetProvider() { override val typeId = "music_minimal" }
class ShortcutAppProvider : LustreWidgetProvider() { override val typeId = "shortcut_app" }
class ShortcutFavoriteProvider : LustreWidgetProvider() { override val typeId = "shortcut_favorite" }
class ShortcutQuickProvider : LustreWidgetProvider() { override val typeId = "shortcut_quick" }
