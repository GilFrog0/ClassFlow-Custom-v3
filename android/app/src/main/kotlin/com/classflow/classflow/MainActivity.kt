package com.classflow.classflow

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.net.Uri
import android.app.ActivityManager
import android.content.Context
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.provider.OpenableColumns
import com.classflow.classflow.widget.NativeWidgetStyle
import com.classflow.classflow.widget.RightKind
import com.classflow.classflow.widget.StyleArt
import com.classflow.classflow.widget.StyleSpecs
import com.classflow.classflow.widget.Widget2x2
import com.classflow.classflow.widget.Widget4x2
import com.classflow.classflow.widget.Widget4x4
import com.classflow.classflow.widget.WidgetDims
import com.classflow.classflow.widget.WidgetEngine
import com.classflow.classflow.widget.FolderConfigActivity
import com.classflow.classflow.widget.FolderWidgetUpdater
import com.classflow.classflow.widget.MediaConfigActivity
import com.classflow.classflow.widget.MediaWidgetUpdater
import com.classflow.classflow.widget.WidgetFolder2x2
import com.classflow.classflow.widget.WidgetFolder3x3
import com.classflow.classflow.widget.WidgetLock
import com.classflow.classflow.widget.WidgetMedia2x2
import com.classflow.classflow.widget.ExtraWidgetsUpdater
import com.classflow.classflow.widget.WidgetCalendar2x2
import com.classflow.classflow.widget.WidgetClock2x2
import com.classflow.classflow.widget.WidgetMascot2x2
import com.classflow.classflow.widget.WidgetSystem4x2
import com.classflow.classflow.widget.WidgetTemp2x2
import com.classflow.classflow.widget.WidgetUpdater
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedInputStream
import java.io.ByteArrayOutputStream
import java.io.DataInputStream
import java.io.File
import java.io.FileInputStream

class MainActivity : FlutterActivity() {
    private val channelName = "com.classflow.app/widgets"
    private val reqPickFont = 4401
    private val reqSaveText = 4402
    private var pendingFontResult: MethodChannel.Result? = null
    private var pendingSaveResult: MethodChannel.Result? = null
    private var pendingSaveContent: String = ""

    private val maxFontBytes = 10L * 1024L * 1024L
    private val allowedFontMagic = setOf(
        0x00010000,
        0x4F54544F, // "OTTO"
        0x74727565, // "true"
        0x74746366  // "ttcf"
    )

    private val iconAliases = mapOf(
        "face_amber" to "com.classflow.classflow.Icon_face_amber",
        "face_aurora" to "com.classflow.classflow.Icon_face_aurora",
        "face_autumn" to "com.classflow.classflow.Icon_face_autumn",
        "face_blue" to "com.classflow.classflow.Icon_face_blue",
        "face_crimson" to "com.classflow.classflow.Icon_face_crimson",
        "face_emerald" to "com.classflow.classflow.Icon_face_emerald",
        "face_gaming" to "com.classflow.classflow.Icon_face_gaming",
        "face_glasses" to "com.classflow.classflow.Icon_face_glasses",
        "face_ice" to "com.classflow.classflow.Icon_face_ice",
        "face_lavender" to "com.classflow.classflow.Icon_face_lavender",
        "face_main" to "com.classflow.classflow.Icon_face_main",
        "face_newyear" to "com.classflow.classflow.Icon_face_newyear",
        "face_oled_blue" to "com.classflow.classflow.Icon_face_oled_blue",
        "face_sakura" to "com.classflow.classflow.Icon_face_sakura",
        "face_school" to "com.classflow.classflow.Icon_face_school",
        "face_space" to "com.classflow.classflow.Icon_face_space",
        "face_titanium" to "com.classflow.classflow.Icon_face_titanium",
        "face_white" to "com.classflow.classflow.Icon_face_white",
        "face_winter" to "com.classflow.classflow.Icon_face_winter",
        "katana_blue" to "com.classflow.classflow.Icon_katana_blue",
        "katana_bw" to "com.classflow.classflow.Icon_katana_bw",
        "katana_crimson" to "com.classflow.classflow.Icon_katana_crimson",
        "katana_emerald" to "com.classflow.classflow.Icon_katana_emerald",
        "katana_gold" to "com.classflow.classflow.Icon_katana_gold",
        "katana_inverted" to "com.classflow.classflow.Icon_katana_inverted",
        "katana_orig" to "com.classflow.classflow.Icon_katana_orig",
        "user_critical_error" to "com.classflow.classflow.Icon_user_critical_error",
        "user_green_clock" to "com.classflow.classflow.Icon_user_green_clock",
        "user_red_eye" to "com.classflow.classflow.Icon_user_red_eye"
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "syncData" -> {
                        val scheduleJson = call.argument<String>("scheduleJson") ?: "{}"
                        val bellsJson = call.argument<String>("bellsJson") ?: "[]"
                        val themeJson = call.argument<String>("themeJson") ?: "{}"
                        WidgetEngine.saveData(this, scheduleJson, bellsJson, themeJson)
                        WidgetUpdater.updateAll(this)
                        FolderWidgetUpdater.updateAll(this)
                        MediaWidgetUpdater.updateAll(this)
                        ExtraWidgetsUpdater.updateAll(this)
                        result.success(true)
                    }
                    "pinWidget" -> {
                        val size = call.argument<String>("size") ?: "4x2"
                        val cls = when (size) {
                            "2x2" -> Widget2x2::class.java
                            "4x4" -> Widget4x4::class.java
                            "lock" -> WidgetLock::class.java
                            "folder2x2" -> WidgetFolder2x2::class.java
                            "folder3x3" -> WidgetFolder3x3::class.java
                            "media2x2" -> WidgetMedia2x2::class.java
                            "temp2x2" -> WidgetTemp2x2::class.java
                            "system4x2" -> WidgetSystem4x2::class.java
                            "clock2x2" -> WidgetClock2x2::class.java
                            "calendar2x2" -> WidgetCalendar2x2::class.java
                            "mascot2x2" -> WidgetMascot2x2::class.java
                            else -> Widget4x2::class.java
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val mgr = AppWidgetManager.getInstance(this)
                            if (mgr.isRequestPinAppWidgetSupported) {
                                mgr.requestPinAppWidget(ComponentName(this, cls), null, null)
                                result.success(true)
                                return@setMethodCallHandler
                            }
                        }
                        result.success(false)
                    }
                    "setAppIcon" -> {
                        val iconId = call.argument<String>("iconId") ?: "face_main"
                        val targetAlias = iconAliases[iconId] ?: iconAliases["face_main"]!!
                        val pm = packageManager
                        for ((_, clsName) in iconAliases) {
                            val state = if (clsName == targetAlias) {
                                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                            } else {
                                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
                            }
                            pm.setComponentEnabledSetting(
                                ComponentName(this, clsName),
                                state,
                                PackageManager.DONT_KILL_APP
                            )
                        }
                        result.success(true)
                    }
                    "pickFontFile" -> {
                        if (pendingFontResult != null) {
                            result.error("BUSY", "Выбор шрифта уже открыт", null)
                            return@setMethodCallHandler
                        }
                        pendingFontResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                        }
                        @Suppress("DEPRECATION")
                        startActivityForResult(intent, reqPickFont)
                    }
                    "saveTextFile" -> {
                        val fileName = call.argument<String>("fileName") ?: "classflow_chat.md"
                        val content = call.argument<String>("content") ?: ""
                        if (pendingSaveResult != null) {
                            result.error("BUSY", "Сохранение уже открыто", null)
                            return@setMethodCallHandler
                        }
                        pendingSaveResult = result
                        pendingSaveContent = content
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "text/markdown"
                            putExtra(Intent.EXTRA_TITLE, fileName)
                        }
                        @Suppress("DEPRECATION")
                        startActivityForResult(intent, reqSaveText)
                    }
                    "renderWidgetStyleArt" -> {
                        val styleId = call.argument<String>("style") ?: "neon"
                        val sizeKind = call.argument<String>("size") ?: "4x2"
                        val alpha = ((call.argument<Double>("alpha") ?: 1.0) * 255.0).toInt().coerceIn(0, 255)
                        val wDp = (call.argument<Double>("widthDp") ?: 320.0).toFloat()
                        val hDp = (call.argument<Double>("heightDp") ?: 150.0).toFloat()
                        val style = NativeWidgetStyle.fromId(styleId)
                        val spec = StyleSpecs.of(style)
                        val right = if (sizeKind == "4x2") spec.right else RightKind.NONE
                        val bottom = if (sizeKind == "4x2") spec.bottomRow else false
                        val bmp = StyleArt.background(style, WidgetDims(wDp, hDp), alpha, right, bottom)
                        val baos = ByteArrayOutputStream()
                        bmp.compress(Bitmap.CompressFormat.PNG, 100, baos)
                        bmp.recycle()
                        result.success(baos.toByteArray())
                    }
                    "openFolderConfig" -> {
                        startActivity(Intent(this, FolderConfigActivity::class.java))
                        result.success(true)
                    }
                    "openMediaConfig" -> {
                        startActivity(Intent(this, MediaConfigActivity::class.java))
                        result.success(true)
                    }
                    "getDeviceThermalInfo" -> {
                        val bmIntent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                        val tempTenths = bmIntent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1) ?: -1
                        val batteryTempC = if (tempTenths > 0) tempTenths / 10.0 else null
                        val level = bmIntent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
                        val scale = bmIntent?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
                        val batteryPct = if (level >= 0 && scale > 0) (level * 100) / scale else null

                        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                        val mi = ActivityManager.MemoryInfo()
                        am.getMemoryInfo(mi)
                        val totalMb = (mi.totalMem / (1024L * 1024L)).toInt()
                        val availMb = (mi.availMem / (1024L * 1024L)).toInt()
                        val usedMb = (totalMb - availMb).coerceAtLeast(0)

                        var cpuTempC: Double? = null
                        try {
                            val thermalDir = File("/sys/class/thermal")
                            if (thermalDir.exists() && thermalDir.canRead()) {
                                val zones = thermalDir.listFiles { f -> f.name.startsWith("thermal_zone") } ?: emptyArray()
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
                                cpuTempC = best
                            }
                        } catch (_: Exception) {}

                        result.success(
                            mapOf(
                                "batteryTempC" to batteryTempC,
                                "cpuTempC" to cpuTempC,
                                "batteryPct" to batteryPct,
                                "ramUsedMb" to usedMb,
                                "ramTotalMb" to totalMb
                            )
                        )
                    }
                    "openExternalApp" -> {
                        val pkg = call.argument<String>("packageName") ?: ""
                        if (pkg.isEmpty()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val launchIntent = packageManager.getLaunchIntentForPackage(pkg)
                        if (launchIntent != null) {
                            launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(launchIntent)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == reqPickFont) {
            val res = pendingFontResult ?: return
            pendingFontResult = null
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                res.success(null)
                return
            }
            val uri: Uri = data.data!!
            val name = queryFileName(uri) ?: "custom_font.ttf"
            if (!name.lowercase().endsWith(".ttf") && !name.lowercase().endsWith(".otf")) {
                res.error("INVALID_EXT", "Выберите файл .ttf или .otf", null)
                return
            }
            try {
                val outFile = File(filesDir, "custom_user_font.ttf")
                val validationError = copyValidatedFont(uri, outFile)
                if (validationError != null) {
                    res.error("INVALID_FILE", validationError, null)
                    return
                }
                res.success(mapOf("path" to outFile.absolutePath, "name" to name))
            } catch (e: Exception) {
                res.error("READ_ERR", e.message ?: "Ошибка чтения файла", null)
            }
        } else if (requestCode == reqSaveText) {
            val res = pendingSaveResult ?: return
            val content = pendingSaveContent
            pendingSaveResult = null
            pendingSaveContent = ""
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                res.success(false)
                return
            }
            try {
                contentResolver.openOutputStream(data.data!!)?.use { out ->
                    out.write(content.toByteArray(Charsets.UTF_8))
                }
                res.success(true)
            } catch (e: Exception) {
                res.error("WRITE_ERR", e.message ?: "Ошибка записи файла", null)
            }
        }
    }

    private fun copyValidatedFont(uri: Uri, outFile: File): String? {
        val tempFile = File(outFile.parentFile, "${outFile.name}.tmp")
        try {
            val input = contentResolver.openInputStream(uri) ?: return "Не удалось открыть файл"
            input.use { src ->
                tempFile.outputStream().use { dst ->
                    src.copyTo(dst)
                }
            }
            if (tempFile.length() > maxFontBytes) {
                tempFile.delete()
                return "Файл шрифта превышает допустимый размер (10 МБ)"
            }
            DataInputStream(BufferedInputStream(FileInputStream(tempFile))).use { dis ->
                val magic = try {
                    dis.readInt()
                } catch (_: Exception) {
                    tempFile.delete()
                    return "Файл шрифта повреждён"
                }
                if (magic !in allowedFontMagic) {
                    tempFile.delete()
                    return "Недопустимый формат файла шрифта"
                }
            }
            if (outFile.exists()) outFile.delete()
            if (!tempFile.renameTo(outFile)) {
                tempFile.delete()
                return "Не удалось сохранить файл шрифта"
            }
            return null
        } catch (e: Exception) {
            tempFile.delete()
            return e.message ?: "Ошибка чтения файла"
        }
    }

    private fun queryFileName(uri: Uri): String? {
        contentResolver.query(uri, null, null, null, null)?.use { cursor ->
            val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
            if (idx >= 0 && cursor.moveToFirst()) {
                return cursor.getString(idx)
            }
        }
        return uri.lastPathSegment
    }
}
