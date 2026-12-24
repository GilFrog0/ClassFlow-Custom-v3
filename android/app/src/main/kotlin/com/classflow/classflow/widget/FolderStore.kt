package com.classflow.classflow.widget

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream

data class FolderAppEntry(
    val packageName: String,
    val label: String
)

data class FolderConfig(
    val title: String = "",
    val rows: Int = 3,
    val cols: Int = 3,
    val showLabels: Boolean = false,
    val alphaPercent: Int = 65,
    val cornerDp: Int = 26,
    val bgColor: Int = 0xFF202126.toInt(),
    val useThemeStyle: Boolean = false,
    val packages: List<String> = emptyList()
)

object FolderStore {
    private const val PREFS = "classflow_folder_widgets"
    private const val KEY_PREFIX = "folder_cfg_"
    private const val KEY_GLOBAL_DEFAULT = "folder_cfg_default"

    fun load(context: Context, appWidgetId: Int): FolderConfig {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_PREFIX + appWidgetId, null)
            ?: prefs.getString(KEY_GLOBAL_DEFAULT, null)
            ?: return FolderConfig()
        return parse(raw)
    }

    fun save(context: Context, appWidgetId: Int, cfg: FolderConfig) {
        val obj = JSONObject().apply {
            put("title", cfg.title)
            put("rows", cfg.rows.coerceIn(1, 5))
            put("cols", cfg.cols.coerceIn(1, 5))
            put("showLabels", cfg.showLabels)
            put("alphaPercent", cfg.alphaPercent.coerceIn(0, 100))
            put("cornerDp", cfg.cornerDp.coerceIn(0, 48))
            put("bgColor", cfg.bgColor)
            put("useThemeStyle", cfg.useThemeStyle)
            val arr = JSONArray()
            cfg.packages.forEach { arr.put(it) }
            put("packages", arr)
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY_PREFIX + appWidgetId, obj.toString())
            .putString(KEY_GLOBAL_DEFAULT, obj.toString())
            .apply()
    }

    fun delete(context: Context, appWidgetId: Int) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .remove(KEY_PREFIX + appWidgetId)
            .apply()
    }

    private fun parse(raw: String): FolderConfig {
        return try {
            val obj = JSONObject(raw)
            val arr = obj.optJSONArray("packages") ?: JSONArray()
            val pkgs = mutableListOf<String>()
            for (i in 0 until arr.length()) {
                val p = arr.optString(i, "")
                if (p.isNotBlank()) pkgs.add(p)
            }
            FolderConfig(
                title = obj.optString("title", ""),
                rows = obj.optInt("rows", 3).coerceIn(1, 5),
                cols = obj.optInt("cols", 3).coerceIn(1, 5),
                showLabels = obj.optBoolean("showLabels", false),
                alphaPercent = obj.optInt("alphaPercent", 65).coerceIn(0, 100),
                cornerDp = obj.optInt("cornerDp", 26).coerceIn(0, 48),
                bgColor = obj.optInt("bgColor", 0xFF202126.toInt()),
                useThemeStyle = obj.optBoolean("useThemeStyle", false),
                packages = pkgs
            )
        } catch (_: Exception) {
            FolderConfig()
        }
    }

    fun queryLaunchableApps(context: Context): List<FolderAppEntry> {
        val pm = context.packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val list = pm.queryIntentActivities(intent, 0)
        val seen = HashSet<String>()
        val result = mutableListOf<FolderAppEntry>()
        for (ri in list) {
            val pkg = ri.activityInfo?.packageName ?: continue
            if (!seen.add(pkg)) continue
            val label = try {
                ri.loadLabel(pm).toString()
            } catch (_: Exception) {
                pkg
            }
            result.add(FolderAppEntry(pkg, label))
        }
        result.sortBy { it.label.lowercase() }
        return result
    }

    fun appLabel(context: Context, packageName: String): String {
        return try {
            val pm = context.packageManager
            val info = pm.getApplicationInfo(packageName, 0)
            pm.getApplicationLabel(info).toString()
        } catch (_: Exception) {
            packageName.substringAfterLast('.')
        }
    }

    /** Cached 96x96 PNG app icon to keep launcher RemoteViews RAM tiny on Galaxy A05s. */
    fun loadCachedIcon(context: Context, packageName: String, sizePx: Int = 96): Bitmap? {
        val dir = File(context.filesDir, "folder_icons")
        if (!dir.exists()) dir.mkdirs()
        val safeName = packageName.replace(Regex("[^a-zA-Z0-9._-]"), "_") + ".png"
        val file = File(dir, safeName)
        if (file.exists() && file.length() > 0L) {
            BitmapFactory.decodeFile(file.absolutePath)?.let { return it }
        }
        return try {
            val drawable = context.packageManager.getApplicationIcon(packageName)
            val bmp = drawableToBitmap(drawable, sizePx)
            FileOutputStream(file).use { out ->
                bmp.compress(Bitmap.CompressFormat.PNG, 90, out)
            }
            bmp
        } catch (_: PackageManager.NameNotFoundException) {
            null
        } catch (_: Exception) {
            null
        }
    }

    fun createMoreIcon(sizePx: Int = 96, dotColor: Int = Color.WHITE): Bitmap {
        val bmp = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(60, 255, 255, 255)
        }
        c.drawCircle(sizePx / 2f, sizePx / 2f, sizePx * 0.44f, bgPaint)

        val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = dotColor }
        val r = sizePx * 0.085f
        val cy = sizePx / 2f
        val gap = sizePx * 0.22f
        c.drawCircle(sizePx / 2f - gap, cy, r, dotPaint)
        c.drawCircle(sizePx / 2f, cy, r, dotPaint)
        c.drawCircle(sizePx / 2f + gap, cy, r, dotPaint)
        return bmp
    }

    private fun drawableToBitmap(drawable: Drawable, sizePx: Int): Bitmap {
        if (drawable is BitmapDrawable && drawable.bitmap != null) {
            return Bitmap.createScaledBitmap(drawable.bitmap, sizePx, sizePx, true)
        }
        val bmp = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        drawable.setBounds(0, 0, sizePx, sizePx)
        drawable.draw(canvas)
        return bmp
    }
}
