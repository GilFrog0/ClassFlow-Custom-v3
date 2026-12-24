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

open class BaseFolderWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) {
            FolderWidgetUpdater.updateOne(context, mgr, id)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        mgr: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        FolderWidgetUpdater.updateOne(context, mgr, appWidgetId)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        for (id in appWidgetIds) {
            FolderStore.delete(context, id)
        }
    }
}

class WidgetFolder2x2 : BaseFolderWidget()
class WidgetFolder3x3 : BaseFolderWidget()

object FolderWidgetUpdater {
    fun updateAll(context: Context) {
        val mgr = AppWidgetManager.getInstance(context)
        val ids = mutableListOf<Int>()
        ids.addAll(mgr.getAppWidgetIds(ComponentName(context, WidgetFolder2x2::class.java)).toList())
        ids.addAll(mgr.getAppWidgetIds(ComponentName(context, WidgetFolder3x3::class.java)).toList())
        for (id in ids) {
            updateOne(context, mgr, id)
        }
    }

    fun updateOne(context: Context, mgr: AppWidgetManager, appWidgetId: Int) {
        val cfg = FolderStore.load(context, appWidgetId)
        val look = WidgetEngine.loadLook(context)
        val rv = RemoteViews(context.packageName, R.layout.widget_folder_container)

        val opts = mgr.getAppWidgetOptions(appWidgetId)
        val wDp = opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 180).coerceAtLeast(110).toFloat()
        val hDp = opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 180).coerceAtLeast(110).toFloat()
        val alpha255 = ((cfg.alphaPercent / 100f) * 255f).toInt().coerceIn(0, 255)

        val bgBmp = if (cfg.useThemeStyle && look.style != NativeWidgetStyle.CLASSIC) {
            try {
                StyleArt.background(look.style, WidgetDims(wDp, hDp), alpha255, RightKind.NONE, false)
            } catch (_: Exception) {
                renderGlassBg(wDp, hDp, cfg.bgColor, alpha255, cfg.cornerDp.toFloat())
            }
        } else {
            renderGlassBg(wDp, hDp, cfg.bgColor, alpha255, cfg.cornerDp.toFloat())
        }
        rv.setImageViewBitmap(R.id.folder_bg, bgBmp)

        // Open overlay if user taps the background / title
        val openOverlayIntent = Intent(context, FolderOverlayActivity::class.java).apply {
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val openOverlayPi = PendingIntent.getActivity(
            context,
            20000 + appWidgetId,
            openOverlayIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        rv.setOnClickPendingIntent(R.id.folder_root, openOverlayPi)

        if (cfg.title.isNotBlank()) {
            rv.setViewVisibility(R.id.folder_title, View.VISIBLE)
            rv.setTextViewText(R.id.folder_title, cfg.title)
            rv.setTextColor(R.id.folder_title, look.textColor)
        } else {
            rv.setViewVisibility(R.id.folder_title, View.GONE)
        }

        rv.removeAllViews(R.id.folder_rows)
        val rows = cfg.rows.coerceIn(1, 5)
        val cols = cfg.cols.coerceIn(1, 5)
        val totalSlots = rows * cols
        val pkgs = cfg.packages
        val showMore = pkgs.size > totalSlots
        val visibleApps = if (showMore) pkgs.take(totalSlots - 1) else pkgs

        if (pkgs.isEmpty()) {
            val rowRv = RemoteViews(context.packageName, R.layout.widget_folder_row)
            val itemRv = RemoteViews(context.packageName, R.layout.widget_folder_item)
            itemRv.setImageViewBitmap(R.id.folder_item_icon, FolderStore.createMoreIcon(96, look.textColor))
            itemRv.setViewVisibility(R.id.folder_item_label, View.VISIBLE)
            itemRv.setTextViewText(R.id.folder_item_label, "Настроить")
            itemRv.setTextColor(R.id.folder_item_label, look.textColor)
            val cfgIntent = Intent(context, FolderConfigActivity::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
            val cfgPi = PendingIntent.getActivity(
                context,
                30000 + appWidgetId,
                cfgIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            itemRv.setOnClickPendingIntent(R.id.folder_item_root, cfgPi)
            rowRv.addView(R.id.folder_row_root, itemRv)
            rv.addView(R.id.folder_rows, rowRv)
            mgr.updateAppWidget(appWidgetId, rv)
            return
        }

        var idx = 0
        for (r in 0 until rows) {
            val rowRv = RemoteViews(context.packageName, R.layout.widget_folder_row)
            for (c in 0 until cols) {
                val itemRv = RemoteViews(context.packageName, R.layout.widget_folder_item)
                val slotPos = r * cols + c
                if (idx < visibleApps.size) {
                    val pkg = visibleApps[idx]
                    val icon = FolderStore.loadCachedIcon(context, pkg, 96)
                    if (icon != null) {
                        itemRv.setImageViewBitmap(R.id.folder_item_icon, icon)
                    } else {
                        itemRv.setImageViewBitmap(R.id.folder_item_icon, FolderStore.createMoreIcon(96, look.textColor))
                    }
                    if (cfg.showLabels) {
                        itemRv.setViewVisibility(R.id.folder_item_label, View.VISIBLE)
                        itemRv.setTextViewText(R.id.folder_item_label, FolderStore.appLabel(context, pkg))
                        itemRv.setTextColor(R.id.folder_item_label, look.textColor)
                    } else {
                        itemRv.setViewVisibility(R.id.folder_item_label, View.GONE)
                    }
                    val launchIntent = context.packageManager.getLaunchIntentForPackage(pkg)
                    if (launchIntent != null) {
                        launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        val pi = PendingIntent.getActivity(
                            context,
                            appWidgetId * 100 + slotPos,
                            launchIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        itemRv.setOnClickPendingIntent(R.id.folder_item_root, pi)
                    } else {
                        itemRv.setOnClickPendingIntent(R.id.folder_item_root, openOverlayPi)
                    }
                    idx++
                } else if (showMore && slotPos == totalSlots - 1) {
                    itemRv.setImageViewBitmap(R.id.folder_item_icon, FolderStore.createMoreIcon(96, look.textColor))
                    itemRv.setViewVisibility(R.id.folder_item_label, View.GONE)
                    itemRv.setOnClickPendingIntent(R.id.folder_item_root, openOverlayPi)
                } else {
                    itemRv.setViewVisibility(R.id.folder_item_icon, View.INVISIBLE)
                    itemRv.setViewVisibility(R.id.folder_item_label, View.GONE)
                }
                rowRv.addView(R.id.folder_row_root, itemRv)
            }
            rv.addView(R.id.folder_rows, rowRv)
        }

        mgr.updateAppWidget(appWidgetId, rv)
    }

    private fun renderGlassBg(wDp: Float, hDp: Float, color: Int, alpha255: Int, cornerDp: Float): Bitmap {
        val scale = 2.0f
        val w = (wDp * scale).toInt().coerceIn(220, 720)
        val h = (hDp * scale).toInt().coerceIn(220, 720)
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val rect = RectF(2f, 2f, w - 2f, h - 2f)
        val rad = cornerDp * scale
        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = Color.argb(alpha255, Color.red(color), Color.green(color), Color.blue(color))
        }
        canvas.drawRoundRect(rect, rad, rad, fillPaint)
        val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 2.2f
            this.color = Color.argb((alpha255 * 0.35f).toInt().coerceIn(18, 95), 255, 255, 255)
        }
        canvas.drawRoundRect(rect, rad, rad, strokePaint)
        return bmp
    }
}
