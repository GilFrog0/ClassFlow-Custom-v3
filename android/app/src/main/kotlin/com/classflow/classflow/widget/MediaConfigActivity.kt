package com.classflow.classflow.widget

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.Switch
import android.widget.TextView
import android.widget.Toast

class MediaConfigActivity : Activity() {
    private val reqPickMedia = 5501
    private var appWidgetId = AppWidgetManager.INVALID_APPWIDGET_ID
    private val items = mutableListOf<MediaItemEntry>()
    private var shape = MediaShape.CLOUD
    private var showCounter = true
    private lateinit var infoText: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)

        appWidgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID

        val cfg = MediaWidgetStore.load(this, appWidgetId)
        shape = cfg.shape
        showCounter = cfg.showCounter
        items.addAll(cfg.items)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.parseColor("#0B0D14"))
            setPadding(dp(18), dp(22), dp(18), dp(18))
        }

        root.addView(TextView(this).apply {
            text = "Галерея и видео-виджет"
            textSize = 20f
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
        })
        root.addView(TextView(this).apply {
            text = "Для экономии ОЗУ на Galaxy A05s виджет хранит сжатые миниатюры (~60 КБ), а видео открывает в лёгком плеере по нажатию."
            textSize = 12f
            setTextColor(Color.parseColor("#94A3B8"))
            setPadding(0, dp(4), 0, dp(14))
        })

        // Shape selector
        val shapeLabel = TextView(this).apply {
            text = "Форма виджета:"
            textSize = 14f
            setTextColor(Color.WHITE)
            setPadding(0, 0, 0, dp(6))
        }
        root.addView(shapeLabel)

        val shapeRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        val shapes = listOf(MediaShape.ROUNDED, MediaShape.PILL, MediaShape.CLOUD)
        val shapeBtns = mutableListOf<Button>()
        fun refreshShapes() {
            shapes.forEachIndexed { idx, s ->
                val active = s == shape
                shapeBtns[idx].background = cardBg(if (active) "#4F6BFF" else "#171B28", 14f)
                shapeBtns[idx].setTextColor(Color.WHITE)
            }
        }
        for (s in shapes) {
            val b = Button(this).apply {
                text = s.label
                isAllCaps = false
                textSize = 11f
                setOnClickListener {
                    shape = s
                    refreshShapes()
                }
            }
            shapeBtns.add(b)
            shapeRow.addView(b, LinearLayout.LayoutParams(0, dp(42), 1f).apply { marginEnd = dp(4) })
        }
        refreshShapes()
        root.addView(shapeRow, lpMatchWrap(bottom = 14))

        val counterSwitch = Switch(this).apply {
            text = "Показывать счётчик слайдов (1/5)"
            isChecked = showCounter
            setTextColor(Color.WHITE)
            setOnCheckedChangeListener { _, isChecked -> showCounter = isChecked }
        }
        root.addView(counterSwitch, lpMatchWrap(bottom = 14))

        infoText = TextView(this).apply {
            textSize = 14f
            setTextColor(Color.parseColor("#E2E8F0"))
            background = cardBg("#141824", 14f)
            setPadding(dp(14), dp(14), dp(14), dp(14))
        }
        updateInfo()
        root.addView(infoText, lpMatchWrap(bottom = 12))

        val pickBtn = Button(this).apply {
            text = "+ Добавить фото или видео"
            isAllCaps = false
            textSize = 14f
            setTextColor(Color.WHITE)
            background = cardBg("#1F2937", 14f)
            setOnClickListener {
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "*/*"
                    putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/*", "video/*"))
                    putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
                }
                @Suppress("DEPRECATION")
                startActivityForResult(intent, reqPickMedia)
            }
        }
        root.addView(pickBtn, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, dp(46)
        ).apply { bottomMargin = dp(8) })

        val clearBtn = Button(this).apply {
            text = "Очистить список"
            isAllCaps = false
            textSize = 13f
            setTextColor(Color.parseColor("#FCA5A5"))
            background = cardBg("#1F1620", 14f)
            setOnClickListener {
                items.clear()
                updateInfo()
            }
        }
        root.addView(clearBtn, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, dp(42)
        ).apply { bottomMargin = dp(18) })

        val saveBtn = Button(this).apply {
            text = "Сохранить виджет"
            isAllCaps = false
            textSize = 15f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            background = cardBg("#4F6BFF", 16f)
            setOnClickListener {
                val newCfg = MediaWidgetConfig(
                    shape = shape,
                    showCounter = showCounter,
                    currentIndex = 0,
                    items = items.toList()
                )
                if (appWidgetId != AppWidgetManager.INVALID_APPWIDGET_ID) {
                    MediaWidgetStore.save(this@MediaConfigActivity, appWidgetId, newCfg)
                    MediaWidgetUpdater.updateOne(
                        this@MediaConfigActivity,
                        AppWidgetManager.getInstance(this@MediaConfigActivity),
                        appWidgetId
                    )
                    setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId))
                } else {
                    MediaWidgetStore.save(this@MediaConfigActivity, 0, newCfg)
                    MediaWidgetUpdater.updateAll(this@MediaConfigActivity)
                    Toast.makeText(
                        this@MediaConfigActivity,
                        "Сохранено — добавь виджет Галерея 2×2 на рабочий стол",
                        Toast.LENGTH_SHORT
                    ).show()
                }
                finish()
            }
        }
        root.addView(saveBtn, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, dp(48)
        ))

        setContentView(root)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != reqPickMedia || resultCode != RESULT_OK || data == null) return

        val uris = mutableListOf<Uri>()
        data.clipData?.let { clip ->
            for (i in 0 until clip.itemCount) {
                clip.getItemAt(i).uri?.let { uris.add(it) }
            }
        } ?: data.data?.let { uris.add(it) }

        var added = 0
        for (uri in uris) {
            try {
                contentResolver.takePersistableUriPermission(
                    uri, Intent.FLAG_GRANT_READ_URI_PERMISSION
                )
            } catch (_: Exception) {}
            val mime = contentResolver.getType(uri) ?: ""
            val isVideo = mime.startsWith("video/")
            val thumb = MediaWidgetStore.createThumbnail(this, uri, isVideo)
            if (thumb != null) {
                items.add(MediaItemEntry(uri.toString(), thumb, isVideo))
                added++
            }
        }
        updateInfo()
        if (added > 0) {
            Toast.makeText(this, "Добавлено: $added", Toast.LENGTH_SHORT).show()
        }
    }

    private fun updateInfo() {
        val photos = items.count { !it.isVideo }
        val videos = items.count { it.isVideo }
        infoText.text = if (items.isEmpty()) {
            "Пока пусто. Нажми «+ Добавить фото или видео»."
        } else {
            "В виджете: ${items.size} (фото: $photos, видео: $videos)\nТап по краям — листать слайды, по центру — открыть видео."
        }
    }

    private fun dp(v: Int): Int = (v * resources.displayMetrics.density).toInt()
    private fun lpMatchWrap(bottom: Int = 0): LinearLayout.LayoutParams =
        LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
        ).apply { bottomMargin = dp(bottom) }
    private fun cardBg(hex: String, radiusDp: Float): GradientDrawable =
        GradientDrawable().apply {
            setColor(Color.parseColor(hex))
            cornerRadius = radiusDp * resources.displayMetrics.density
        }
}
