package com.classflow.classflow.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.Rect
import android.graphics.RectF
import android.media.MediaMetadataRetriever
import android.net.Uri
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import kotlin.math.min

enum class MediaShape(val id: String, val label: String) {
    ROUNDED("rounded", "Скруглённый"),
    PILL("pill", "Круг/Таблетка"),
    CLOUD("cloud", "Волна (как One UI)");

    companion object {
        fun fromId(raw: String?): MediaShape = when ((raw ?: "").lowercase()) {
            "pill" -> PILL
            "cloud" -> CLOUD
            else -> ROUNDED
        }
    }
}

data class MediaItemEntry(
    val uri: String,
    val thumbPath: String,
    val isVideo: Boolean
)

data class MediaWidgetConfig(
    val shape: MediaShape = MediaShape.CLOUD,
    val showCounter: Boolean = true,
    val currentIndex: Int = 0,
    val items: List<MediaItemEntry> = emptyList()
)

object MediaWidgetStore {
    private const val PREFS = "classflow_media_widgets"
    private const val KEY_PREFIX = "media_cfg_"
    private const val KEY_DEFAULT = "media_cfg_default"

    fun load(context: Context, appWidgetId: Int): MediaWidgetConfig {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_PREFIX + appWidgetId, null)
            ?: prefs.getString(KEY_DEFAULT, null)
            ?: return MediaWidgetConfig()
        return parse(raw)
    }

    fun save(context: Context, appWidgetId: Int, cfg: MediaWidgetConfig) {
        val arr = JSONArray()
        for (item in cfg.items) {
            arr.put(JSONObject().apply {
                put("uri", item.uri)
                put("thumb", item.thumbPath)
                put("isVideo", item.isVideo)
            })
        }
        val obj = JSONObject().apply {
            put("shape", cfg.shape.id)
            put("showCounter", cfg.showCounter)
            put("currentIndex", cfg.currentIndex)
            put("items", arr)
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY_PREFIX + appWidgetId, obj.toString())
            .putString(KEY_DEFAULT, obj.toString())
            .apply()
    }

    fun delete(context: Context, appWidgetId: Int) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .remove(KEY_PREFIX + appWidgetId)
            .apply()
    }

    private fun parse(raw: String): MediaWidgetConfig {
        return try {
            val obj = JSONObject(raw)
            val arr = obj.optJSONArray("items") ?: JSONArray()
            val list = mutableListOf<MediaItemEntry>()
            for (i in 0 until arr.length()) {
                val it = arr.optJSONObject(i) ?: continue
                val uri = it.optString("uri", "")
                val thumb = it.optString("thumb", "")
                if (uri.isNotBlank() && thumb.isNotBlank()) {
                    list.add(MediaItemEntry(uri, thumb, it.optBoolean("isVideo", false)))
                }
            }
            MediaWidgetConfig(
                shape = MediaShape.fromId(obj.optString("shape", "cloud")),
                showCounter = obj.optBoolean("showCounter", true),
                currentIndex = obj.optInt("currentIndex", 0),
                items = list
            )
        } catch (_: Exception) {
            MediaWidgetConfig()
        }
    }

    /** Generates a lightweight compressed JPEG thumbnail (<= 480px) so RAM stays tiny on Galaxy A05s. */
    fun createThumbnail(context: Context, uri: Uri, isVideo: Boolean): String? {
        val dir = File(context.filesDir, "media_thumbs")
        if (!dir.exists()) dir.mkdirs()
        val outFile = File(dir, "thumb_${System.currentTimeMillis()}_${(Math.random() * 9999).toInt()}.jpg")
        val target = 480

        val rawBmp: Bitmap = try {
            if (isVideo) {
                val retriever = MediaMetadataRetriever()
                try {
                    retriever.setDataSource(context, uri)
                    retriever.getFrameAtTime(0L, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
                } finally {
                    retriever.release()
                }
            } else {
                val boundsOpts = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                context.contentResolver.openInputStream(uri)?.use {
                    BitmapFactory.decodeStream(it, null, boundsOpts)
                }
                var sample = 1
                while (boundsOpts.outWidth / sample > target * 2 || boundsOpts.outHeight / sample > target * 2) {
                    sample *= 2
                }
                val opts = BitmapFactory.Options().apply {
                    inSampleSize = sample
                    inPreferredConfig = Bitmap.Config.RGB_565
                }
                context.contentResolver.openInputStream(uri)?.use {
                    BitmapFactory.decodeStream(it, null, opts)
                }
            }
        } catch (_: Exception) {
            null
        } ?: return null

        val square = centerCropSquare(rawBmp, target)
        if (square !== rawBmp) rawBmp.recycle()
        return try {
            FileOutputStream(outFile).use { out ->
                square.compress(Bitmap.CompressFormat.JPEG, 82, out)
            }
            square.recycle()
            outFile.absolutePath
        } catch (_: Exception) {
            square.recycle()
            null
        }
    }

    fun loadMaskedBitmap(thumbPath: String, shape: MediaShape, sizePx: Int = 360): Bitmap? {
        val file = File(thumbPath)
        if (!file.exists()) return null
        val src = BitmapFactory.decodeFile(file.absolutePath) ?: return null
        val cropped = centerCropSquare(src, sizePx)
        if (cropped !== src) src.recycle()

        val out = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val rect = RectF(4f, 4f, sizePx - 4f, sizePx - 4f)
        val path = buildShapePath(rect, shape)

        canvas.drawPath(path, paint)
        paint.xfermode = PorterDuffXfermode(PorterDuff.Mode.SRC_IN)
        canvas.drawBitmap(cropped, null, Rect(0, 0, sizePx, sizePx), paint)
        paint.xfermode = null
        cropped.recycle()

        val stroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 3f
            color = Color.argb(70, 255, 255, 255)
        }
        canvas.drawPath(path, stroke)
        return out
    }

    private fun buildShapePath(r: RectF, shape: MediaShape): Path {
        val p = Path()
        when (shape) {
            MediaShape.ROUNDED -> {
                val rad = min(r.width(), r.height()) * 0.16f
                p.addRoundRect(r, rad, rad, Path.Direction.CW)
            }
            MediaShape.PILL -> {
                p.addOval(r, Path.Direction.CW)
            }
            MediaShape.CLOUD -> {
                // Soft vertical scalloped/cloud shape inspired by Samsung Gallery widget
                val w = r.width()
                val h = r.height()
                val cx = r.centerX()
                val topRad = w * 0.34f
                val midRad = w * 0.36f
                p.addCircle(cx, r.top + topRad * 1.02f, topRad, Path.Direction.CW)
                p.addCircle(cx, r.centerY(), midRad, Path.Direction.CW)
                p.addCircle(cx, r.bottom - topRad * 1.02f, topRad, Path.Direction.CW)
                p.addRoundRect(
                    RectF(r.left + w * 0.18f, r.top + h * 0.18f, r.right - w * 0.18f, r.bottom - h * 0.18f),
                    w * 0.2f, w * 0.2f, Path.Direction.CW
                )
            }
        }
        return p
    }

    private fun centerCropSquare(src: Bitmap, size: Int): Bitmap {
        val w = src.width
        val h = src.height
        val minSide = min(w, h)
        val x = (w - minSide) / 2
        val y = (h - minSide) / 2
        val cropped = Bitmap.createBitmap(src, x, y, minSide, minSide)
        val scaled = Bitmap.createScaledBitmap(cropped, size, size, true)
        if (scaled !== cropped && cropped !== src) cropped.recycle()
        return scaled
    }
}
