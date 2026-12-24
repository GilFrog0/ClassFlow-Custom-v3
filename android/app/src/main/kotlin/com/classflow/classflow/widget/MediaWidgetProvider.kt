package com.classflow.classflow.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import com.classflow.classflow.R

class WidgetMedia2x2 : AppWidgetProvider() {
    companion object {
        const val ACTION_PREV = "com.classflow.classflow.MEDIA_PREV"
        const val ACTION_NEXT = "com.classflow.classflow.MEDIA_NEXT"
    }

    override fun onUpdate(context: Context, mgr: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) {
            val cfg = MediaWidgetStore.load(context, id)
            if (cfg.items.size > 1) {
                MediaWidgetStore.save(context, id, cfg.copy(currentIndex = (cfg.currentIndex + 1) % cfg.items.size))
            }
            MediaWidgetUpdater.updateOne(context, mgr, id)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        mgr: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        MediaWidgetUpdater.updateOne(context, mgr, appWidgetId)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val action = intent.action ?: return
        if (action == ACTION_PREV || action == ACTION_NEXT) {
            val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
            if (id != AppWidgetManager.INVALID_APPWIDGET_ID) {
                val cfg = MediaWidgetStore.load(context, id)
                if (cfg.items.isNotEmpty()) {
                    val step = if (action == ACTION_NEXT) 1 else -1
                    val nextIdx = ((cfg.currentIndex + step) % cfg.items.size + cfg.items.size) % cfg.items.size
                    MediaWidgetStore.save(context, id, cfg.copy(currentIndex = nextIdx))
                }
                MediaWidgetUpdater.updateOne(context, AppWidgetManager.getInstance(context), id)
            }
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        for (id in appWidgetIds) {
            MediaWidgetStore.delete(context, id)
        }
    }
}

object MediaWidgetUpdater {
    fun updateAll(context: Context) {
        val mgr = AppWidgetManager.getInstance(context)
        val ids = mgr.getAppWidgetIds(ComponentName(context, WidgetMedia2x2::class.java))
        for (id in ids) {
            updateOne(context, mgr, id)
        }
    }

    fun updateOne(context: Context, mgr: AppWidgetManager, appWidgetId: Int) {
        val cfg = MediaWidgetStore.load(context, appWidgetId)
        val rv = RemoteViews(context.packageName, R.layout.widget_media_2x2)

        if (cfg.items.isEmpty()) {
            val emptyBmp = createEmptyPlaceholder()
            rv.setImageViewBitmap(R.id.media_image, emptyBmp)
            rv.setViewVisibility(R.id.media_empty_hint, View.VISIBLE)
            rv.setViewVisibility(R.id.media_play_badge, View.GONE)
            rv.setViewVisibility(R.id.media_counter, View.GONE)
            val cfgIntent = Intent(context, MediaConfigActivity::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
            val cfgPi = PendingIntent.getActivity(
                context,
                40000 + appWidgetId,
                cfgIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            rv.setOnClickPendingIntent(R.id.media_tap_open, cfgPi)
            rv.setOnClickPendingIntent(R.id.media_tap_prev, cfgPi)
            rv.setOnClickPendingIntent(R.id.media_tap_next, cfgPi)
            mgr.updateAppWidget(appWidgetId, rv)
            return
        }

        val safeIdx = ((cfg.currentIndex % cfg.items.size) + cfg.items.size) % cfg.items.size
        val item = cfg.items[safeIdx]
        val masked = MediaWidgetStore.loadMaskedBitmap(item.thumbPath, cfg.shape, 360)
        if (masked != null) {
            rv.setImageViewBitmap(R.id.media_image, masked)
        } else {
            rv.setImageViewBitmap(R.id.media_image, createEmptyPlaceholder())
        }

        rv.setViewVisibility(R.id.media_empty_hint, View.GONE)
        rv.setViewVisibility(R.id.media_play_badge, if (item.isVideo) View.VISIBLE else View.GONE)

        if (cfg.showCounter && cfg.items.size > 1) {
            rv.setViewVisibility(R.id.media_counter, View.VISIBLE)
            rv.setTextViewText(R.id.media_counter, "${safeIdx + 1}/${cfg.items.size}")
        } else {
            rv.setViewVisibility(R.id.media_counter, View.GONE)
        }

        // Prev/Next tap zones
        val prevIntent = Intent(context, WidgetMedia2x2::class.java).apply {
            action = WidgetMedia2x2.ACTION_PREV
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
        }
        val nextIntent = Intent(context, WidgetMedia2x2::class.java).apply {
            action = WidgetMedia2x2.ACTION_NEXT
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
        }
        rv.setOnClickPendingIntent(
            R.id.media_tap_prev,
            PendingIntent.getBroadcast(
                context, 41000 + appWidgetId, prevIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        )
        rv.setOnClickPendingIntent(
            R.id.media_tap_next,
            PendingIntent.getBroadcast(
                context, 42000 + appWidgetId, nextIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        )

        // Center tap: play video or open config/viewer
        val openIntent = if (item.isVideo) {
            Intent(context, VideoPlayerActivity::class.java).apply {
                putExtra("mediaUri", item.uri)
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
        } else {
            Intent(context, MediaConfigActivity::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
        }
        rv.setOnClickPendingIntent(
            R.id.media_tap_open,
            PendingIntent.getActivity(
                context, 43000 + appWidgetId, openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        )

        mgr.updateAppWidget(appWidgetId, rv)
    }

    private fun createEmptyPlaceholder(): Bitmap {
        val bmp = Bitmap.createBitmap(320, 320, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        val bg = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb(175, 18, 22, 34) }
        c.drawRoundRect(RectF(4f, 4f, 316f, 316f), 56f, 56f, bg)
        val st = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 3f
            color = Color.argb(90, 255, 255, 255)
        }
        c.drawRoundRect(RectF(4f, 4f, 316f, 316f), 56f, 56f, st)
        return bmp
    }
}
