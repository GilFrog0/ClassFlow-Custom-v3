package com.classflow.classflow.widget

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.FrameLayout
import android.widget.GridLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class FolderOverlayActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.setBackgroundDrawable(ColorDrawable(Color.parseColor("#A605070D")))

        val widgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID

        val cfg = FolderStore.load(this, widgetId)

        val outer = FrameLayout(this).apply {
            setOnClickListener { finish() }
        }

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#E6121622"))
                cornerRadius = 28f * resources.displayMetrics.density
                setStroke(dp(1), Color.parseColor("#38FFFFFF"))
            }
            setPadding(dp(16), dp(16), dp(16), dp(16))
            setOnClickListener { /* keep open */ }
        }

        val headerRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(0, 0, 0, dp(12))
        }
        val title = TextView(this).apply {
            text = cfg.title.ifBlank { "Папка приложений" }
            setTextColor(Color.WHITE)
            textSize = 18f
            typeface = Typeface.DEFAULT_BOLD
        }
        headerRow.addView(title, LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f))

        val editBtn = Button(this).apply {
            text = "⚙"
            textSize = 16f
            setTextColor(Color.WHITE)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#26FFFFFF"))
                cornerRadius = 14f * resources.displayMetrics.density
            }
            setOnClickListener {
                val i = Intent(this@FolderOverlayActivity, FolderConfigActivity::class.java).apply {
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                }
                startActivity(i)
                finish()
            }
        }
        headerRow.addView(editBtn, LinearLayout.LayoutParams(dp(42), dp(38)))
        card.addView(headerRow)

        val scroll = ScrollView(this)
        val grid = GridLayout(this).apply {
            columnCount = 4
            useDefaultMargins = false
        }

        if (cfg.packages.isEmpty()) {
            val empty = TextView(this).apply {
                text = "Папка пуста. Нажми ⚙, чтобы добавить приложения."
                setTextColor(Color.parseColor("#CBD5E1"))
                textSize = 14f
                gravity = Gravity.CENTER
                setPadding(dp(12), dp(24), dp(12), dp(24))
            }
            card.addView(empty)
        } else {
            for (pkg in cfg.packages) {
                val cell = LinearLayout(this).apply {
                    orientation = LinearLayout.VERTICAL
                    gravity = Gravity.CENTER_HORIZONTAL
                    setPadding(dp(6), dp(8), dp(6), dp(8))
                    setOnClickListener {
                        packageManager.getLaunchIntentForPackage(pkg)?.let { li ->
                            li.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(li)
                        }
                        finish()
                    }
                }
                val icon = ImageView(this).apply {
                    FolderStore.loadCachedIcon(this@FolderOverlayActivity, pkg, 112)?.let {
                        setImageBitmap(it)
                    }
                }
                cell.addView(icon, LinearLayout.LayoutParams(dp(50), dp(50)))
                val lbl = TextView(this).apply {
                    text = FolderStore.appLabel(this@FolderOverlayActivity, pkg)
                    setTextColor(Color.WHITE)
                    textSize = 11f
                    gravity = Gravity.CENTER
                    maxLines = 1
                    setPadding(0, dp(4), 0, 0)
                }
                cell.addView(lbl, LinearLayout.LayoutParams(dp(68), ViewGroup.LayoutParams.WRAP_CONTENT))
                grid.addView(cell)
            }
            scroll.addView(grid)
            card.addView(scroll, LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, dp(320)
            ))
        }

        outer.addView(card, FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT,
            Gravity.CENTER
        ).apply {
            leftMargin = dp(20)
            rightMargin = dp(20)
        })

        setContentView(outer)
    }

    private fun dp(v: Int): Int = (v * resources.displayMetrics.density).toInt()
}
