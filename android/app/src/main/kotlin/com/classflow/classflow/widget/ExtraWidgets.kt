package com.classflow.classflow.widget

import android.app.ActivityManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.widget.RemoteViews
import com.classflow.classflow.MainActivity
import com.classflow.classflow.R
import java.io.File
import java.util.Calendar
import java.util.Locale

private object DeviceStatsReader {
    data class Stats(
        val batteryPct: Int,
        val batteryTempC: Double?,
        val cpuTempC: Double?,
        val ramUsedMb: Int,
        val ramTotalMb: Int
    )

    fun read(context: Context): Stats {
        val bm = context.applicationContext.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = bm?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = bm?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
        val pct = if (level >= 0 && scale > 0) (level * 100) / scale else 0
        val tenths = bm?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1) ?: -1
        val batTemp = if (tenths > 0) tenths / 10.0 else null

        val am = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val mi = ActivityManager.MemoryInfo()
        am.getMemoryInfo(mi)
        val totalMb = (mi.totalMem / (1024L * 1024L)).toInt().coerceAtLeast(1)
        val availMb = (mi.availMem / (1024L * 1024L)).toInt().coerceAtLeast(0)
        val usedMb = (totalMb - availMb).coerceAtLeast(0)

        var cpuTemp: Double? = null
        try {
            val dir = File("/sys/class/thermal")
            if (dir.exists() && dir.canRead()) {
                val zones = dir.listFiles { f -> f.name.startsWith("thermal_zone") } ?: emptyArray()
                var best: Double? = null
                for (z in zones) {
                    val tf = File(z, "temp")
                    if (tf.exists() && tf.canRead()) {
                        val raw = tf.readText().trim().toDoubleOrNull() ?: continue
                        val c = if (raw > 1000) raw / 1000.0 else if (raw > 150) raw / 10.0 else raw
                        if (c in 15.0..115.0) {
                            if (best == null || c > best) best = c
                        }
                    }
                }
                cpuTemp = best
            }
        } catch (_: Exception) {}

        return Stats(pct, batTemp, cpuTemp, usedMb, totalMb)
    }

    fun openAppPending(context: Context): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }
}

class WidgetTemp2x2 : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        update(context, mgr, ids)
    }

    companion object {
        fun update(context: Context, mgr: AppWidgetManager, ids: IntArray) {
            val s = DeviceStatsReader.read(context)
            val batStr = if (s.batteryTempC != null) String.format(Locale.US, "%.0f°C", s.batteryTempC) else "Н/Д"
            val cpuStr = if (s.cpuTempC != null) String.format(Locale.US, "%.0f°C", s.cpuTempC) else "Н/Д"
            val barVal = (s.cpuTempC ?: s.batteryTempC ?: 30.0).toInt().coerceIn(0, 60)
            val pi = DeviceStatsReader.openAppPending(context)
            for (id in ids) {
                val rv = RemoteViews(context.packageName, R.layout.widget_temp_2x2)
                rv.setTextViewText(R.id.wt_bat_temp, batStr)
                rv.setTextViewText(R.id.wt_cpu_temp, cpuStr)
                rv.setProgressBar(R.id.wt_bar, 60, barVal, false)
                rv.setOnClickPendingIntent(R.id.wt_root, pi)
                mgr.updateAppWidget(id, rv)
            }
        }
    }
}

class WidgetSystem4x2 : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        update(context, mgr, ids)
    }

    companion object {
        fun update(context: Context, mgr: AppWidgetManager, ids: IntArray) {
            val s = DeviceStatsReader.read(context)
            val batTempStr = if (s.batteryTempC != null) String.format(Locale.US, "%.0f°C", s.batteryTempC) else "Н/Д"
            val cpuStr = if (s.cpuTempC != null) String.format(Locale.US, "%.0f°C", s.cpuTempC) else "Н/Д"
            val cpuBar = (s.cpuTempC ?: s.batteryTempC ?: 35.0).toInt().coerceIn(0, 100)
            val ramPct = ((s.ramUsedMb * 100) / s.ramTotalMb).coerceIn(0, 100)
            val ramStr = String.format(Locale.US, "%.1f / %.0f ГБ", s.ramUsedMb / 1024.0, s.ramTotalMb / 1024.0)
            val pi = DeviceStatsReader.openAppPending(context)
            for (id in ids) {
                val rv = RemoteViews(context.packageName, R.layout.widget_system_4x2)
                rv.setTextViewText(R.id.ws_bat_val, "${s.batteryPct}% · $batTempStr")
                rv.setProgressBar(R.id.ws_bat_bar, 100, s.batteryPct.coerceIn(0, 100), false)
                rv.setTextViewText(R.id.ws_cpu_val, cpuStr)
                rv.setProgressBar(R.id.ws_cpu_bar, 100, cpuBar, false)
                rv.setTextViewText(R.id.ws_ram_val, ramStr)
                rv.setProgressBar(R.id.ws_ram_bar, 100, ramPct, false)
                rv.setOnClickPendingIntent(R.id.ws_root, pi)
                mgr.updateAppWidget(id, rv)
            }
        }
    }
}

class WidgetClock2x2 : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        val pi = DeviceStatsReader.openAppPending(context)
        for (id in ids) {
            val rv = RemoteViews(context.packageName, R.layout.widget_clock_2x2)
            rv.setOnClickPendingIntent(R.id.wc_root, pi)
            mgr.updateAppWidget(id, rv)
        }
    }
}

class WidgetCalendar2x2 : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        update(context, mgr, ids)
    }

    companion object {
        private val months = arrayOf(
            "ЯНВАРЬ", "ФЕВРАЛЬ", "МАРТ", "АПРЕЛЬ", "МАЙ", "ИЮНЬ",
            "ИЮЛЬ", "АВГУСТ", "СЕНТЯБРЬ", "ОКТЯБРЬ", "НОЯБРЬ", "ДЕКАБРЬ"
        )
        private val weekdays = arrayOf(
            "Воскресенье", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота"
        )

        fun update(context: Context, mgr: AppWidgetManager, ids: IntArray) {
            val cal = Calendar.getInstance()
            val m = months[cal.get(Calendar.MONTH).coerceIn(0, 11)]
            val d = cal.get(Calendar.DAY_OF_MONTH).toString()
            val wd = weekdays[(cal.get(Calendar.DAY_OF_WEEK) - 1).coerceIn(0, 6)]
            val pi = DeviceStatsReader.openAppPending(context)
            for (id in ids) {
                val rv = RemoteViews(context.packageName, R.layout.widget_calendar_2x2)
                rv.setTextViewText(R.id.wcal_month, m)
                rv.setTextViewText(R.id.wcal_day, d)
                rv.setTextViewText(R.id.wcal_weekday, wd)
                rv.setOnClickPendingIntent(R.id.wcal_root, pi)
                mgr.updateAppWidget(id, rv)
            }
        }
    }
}

class WidgetMascot2x2 : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        update(context, mgr, ids)
    }

    companion object {
        fun update(context: Context, mgr: AppWidgetManager, ids: IntArray) {
            val pi = DeviceStatsReader.openAppPending(context)
            for (id in ids) {
                val rv = RemoteViews(context.packageName, R.layout.widget_mascot_2x2)
                rv.setOnClickPendingIntent(R.id.wm_root, pi)
                mgr.updateAppWidget(id, rv)
            }
        }
    }
}

object ExtraWidgetsUpdater {
    fun updateAll(context: Context) {
        val mgr = AppWidgetManager.getInstance(context)
        val tempIds = mgr.getAppWidgetIds(ComponentName(context, WidgetTemp2x2::class.java))
        if (tempIds.isNotEmpty()) WidgetTemp2x2.update(context, mgr, tempIds)
        val sysIds = mgr.getAppWidgetIds(ComponentName(context, WidgetSystem4x2::class.java))
        if (sysIds.isNotEmpty()) WidgetSystem4x2.update(context, mgr, sysIds)
        val calIds = mgr.getAppWidgetIds(ComponentName(context, WidgetCalendar2x2::class.java))
        if (calIds.isNotEmpty()) WidgetCalendar2x2.update(context, mgr, calIds)
        val mascotIds = mgr.getAppWidgetIds(ComponentName(context, WidgetMascot2x2::class.java))
        if (mascotIds.isNotEmpty()) WidgetMascot2x2.update(context, mgr, mascotIds)
    }
}
