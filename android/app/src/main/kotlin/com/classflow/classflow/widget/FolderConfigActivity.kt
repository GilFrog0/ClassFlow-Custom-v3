package com.classflow.classflow.widget

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.text.Editable
import android.text.TextWatcher
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.Button
import android.widget.CheckBox
import android.widget.EditText
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.SeekBar
import android.widget.Switch
import android.widget.TextView
import android.widget.Toast

class FolderConfigActivity : Activity() {
    private var appWidgetId = AppWidgetManager.INVALID_APPWIDGET_ID
    private var allApps: List<FolderAppEntry> = emptyList()
    private var filteredApps: List<FolderAppEntry> = emptyList()
    private val selectedPackages = LinkedHashSet<String>()
    private var gridRows = 3
    private var gridCols = 3
    private var showLabels = false
    private var useThemeStyle = true
    private var alphaPercent = 65
    private var cornerDp = 26

    private lateinit var adapter: AppListAdapter
    private lateinit var countText: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)

        appWidgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID

        val cfg = FolderStore.load(this, appWidgetId)
        gridRows = cfg.rows
        gridCols = cfg.cols
        showLabels = cfg.showLabels
        useThemeStyle = cfg.useThemeStyle
        alphaPercent = cfg.alphaPercent
        cornerDp = cfg.cornerDp
        selectedPackages.addAll(cfg.packages)

        allApps = FolderStore.queryLaunchableApps(this)
        filteredApps = allApps

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.parseColor("#0B0D14"))
            setPadding(dp(16), dp(20), dp(16), dp(16))
        }

        val header = TextView(this).apply {
            text = "Настройка папки для Stack"
            textSize = 20f
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
            setPadding(0, 0, 0, dp(8))
        }
        root.addView(header)

        val titleInput = EditText(this).apply {
            hint = "Название папки (необязательно)"
            setText(cfg.title)
            setTextColor(Color.WHITE)
            setHintTextColor(Color.parseColor("#8892A6"))
            background = cardBg("#171B28", 14f)
            setPadding(dp(12), dp(10), dp(12), dp(10))
            isSingleLine = true
        }
        root.addView(titleInput, lpMatchWrap(bottom = 10))

        // Grid presets row
        val gridRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        val gridPresets = listOf(
            "2×2" to (2 to 2),
            "3×3" to (3 to 3),
            "2×3" to (2 to 3),
            "3×2" to (3 to 2),
            "4×4" to (4 to 4)
        )
        val gridButtons = mutableListOf<Button>()
        fun refreshGridButtons() {
            gridPresets.forEachIndexed { idx, (_, pair) ->
                val active = gridRows == pair.first && gridCols == pair.second
                gridButtons[idx].background = cardBg(if (active) "#4F6BFF" else "#171B28", 12f)
                gridButtons[idx].setTextColor(Color.WHITE)
            }
        }
        for ((label, pair) in gridPresets) {
            val btn = Button(this).apply {
                text = label
                isAllCaps = false
                textSize = 12f
                setPadding(dp(6), dp(4), dp(6), dp(4))
                setOnClickListener {
                    gridRows = pair.first
                    gridCols = pair.second
                    refreshGridButtons()
                }
            }
            gridButtons.add(btn)
            gridRow.addView(btn, LinearLayout.LayoutParams(0, dp(36), 1f).apply {
                marginEnd = dp(4)
            })
        }
        refreshGridButtons()
        root.addView(gridRow, lpMatchWrap(bottom = 10))

        // Switches row
        val labelsSwitch = Switch(this).apply {
            text = "Показывать подписи"
            isChecked = showLabels
            setTextColor(Color.WHITE)
            setOnCheckedChangeListener { _, isChecked -> showLabels = isChecked }
        }
        root.addView(labelsSwitch, lpMatchWrap(bottom = 4))

        val themeSwitch = Switch(this).apply {
            text = "Использовать стиль ClassFlow"
            isChecked = useThemeStyle
            setTextColor(Color.WHITE)
            setOnCheckedChangeListener { _, isChecked -> useThemeStyle = isChecked }
        }
        root.addView(themeSwitch, lpMatchWrap(bottom = 6))

        // Alpha slider
        val alphaLabel = TextView(this).apply {
            text = "Непрозрачность фона: $alphaPercent%"
            setTextColor(Color.parseColor("#CBD5E1"))
            textSize = 12f
        }
        root.addView(alphaLabel)
        val alphaBar = SeekBar(this).apply {
            max = 100
            progress = alphaPercent
            setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
                override fun onProgressChanged(sb: SeekBar?, p: Int, fromUser: Boolean) {
                    alphaPercent = p
                    alphaLabel.text = "Непрозрачность фона: $alphaPercent%"
                }
                override fun onStartTrackingTouch(sb: SeekBar?) {}
                override fun onStopTrackingTouch(sb: SeekBar?) {}
            })
        }
        root.addView(alphaBar, lpMatchWrap(bottom = 8))

        // Search box
        val searchBox = EditText(this).apply {
            hint = "Поиск приложения..."
            setTextColor(Color.WHITE)
            setHintTextColor(Color.parseColor("#8892A6"))
            background = cardBg("#171B28", 14f)
            setPadding(dp(12), dp(8), dp(12), dp(8))
            isSingleLine = true
        }
        root.addView(searchBox, lpMatchWrap(bottom = 6))

        countText = TextView(this).apply {
            textSize = 12f
            setTextColor(Color.parseColor("#94A3B8"))
            setPadding(dp(2), 0, 0, dp(6))
        }
        updateCount()
        root.addView(countText)

        // Apps list
        adapter = AppListAdapter()
        val listView = ListView(this).apply {
            dividerHeight = 0
            this.adapter = this@FolderConfigActivity.adapter
        }
        root.addView(listView, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f
        ))

        searchBox.addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {
                val q = (s?.toString() ?: "").trim().lowercase()
                filteredApps = if (q.isEmpty()) allApps else {
                    allApps.filter {
                        it.label.lowercase().contains(q) || it.packageName.lowercase().contains(q)
                    }
                }
                adapter.notifyDataSetChanged()
            }
            override fun afterTextChanged(s: Editable?) {}
        })

        // Save button
        val saveBtn = Button(this).apply {
            text = "Сохранить виджет"
            isAllCaps = false
            textSize = 15f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            background = cardBg("#4F6BFF", 16f)
            setOnClickListener {
                val newCfg = FolderConfig(
                    title = titleInput.text.toString().trim(),
                    rows = gridRows,
                    cols = gridCols,
                    showLabels = showLabels,
                    alphaPercent = alphaPercent,
                    cornerDp = cornerDp,
                    useThemeStyle = useThemeStyle,
                    packages = selectedPackages.toList()
                )
                if (appWidgetId != AppWidgetManager.INVALID_APPWIDGET_ID) {
                    FolderStore.save(this@FolderConfigActivity, appWidgetId, newCfg)
                    FolderWidgetUpdater.updateOne(
                        this@FolderConfigActivity,
                        AppWidgetManager.getInstance(this@FolderConfigActivity),
                        appWidgetId
                    )
                    val res = Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                    setResult(RESULT_OK, res)
                } else {
                    FolderStore.save(this@FolderConfigActivity, 0, newCfg)
                    FolderWidgetUpdater.updateAll(this@FolderConfigActivity)
                    Toast.makeText(
                        this@FolderConfigActivity,
                        "Настройки сохранены — добавь виджет Папка на рабочий стол",
                        Toast.LENGTH_SHORT
                    ).show()
                }
                finish()
            }
        }
        root.addView(saveBtn, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, dp(48)
        ).apply { topMargin = dp(10) })

        setContentView(root)
    }

    private fun updateCount() {
        countText.text = "Выбрано приложений: ${selectedPackages.size} (сетка ${gridRows}×${gridCols})"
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

    private inner class AppListAdapter : BaseAdapter() {
        override fun getCount(): Int = filteredApps.size
        override fun getItem(position: Int): FolderAppEntry = filteredApps[position]
        override fun getItemId(position: Int): Long = position.toLong()

        override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
            val app = getItem(position)
            val row = (convertView as? LinearLayout) ?: LinearLayout(this@FolderConfigActivity).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                setPadding(dp(8), dp(8), dp(8), dp(8))
                background = cardBg("#141824", 12f)
                val icon = ImageView(this@FolderConfigActivity).apply {
                    tag = "icon"
                }
                addView(icon, LinearLayout.LayoutParams(dp(36), dp(36)).apply {
                    marginEnd = dp(10)
                })
                val label = TextView(this@FolderConfigActivity).apply {
                    tag = "label"
                    setTextColor(Color.WHITE)
                    textSize = 14f
                    isSingleLine = true
                }
                addView(label, LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f))
                val cb = CheckBox(this@FolderConfigActivity).apply {
                    tag = "cb"
                    isFocusable = false
                    isClickable = false
                }
                addView(cb)
            }

            val iconView = row.findViewWithTag<ImageView>("icon")
            val labelView = row.findViewWithTag<TextView>("label")
            val checkView = row.findViewWithTag<CheckBox>("cb")

            labelView.text = app.label
            val bmp = FolderStore.loadCachedIcon(this@FolderConfigActivity, app.packageName, 72)
            if (bmp != null) iconView.setImageBitmap(bmp) else iconView.setImageDrawable(null)
            checkView.isChecked = selectedPackages.contains(app.packageName)

            row.setOnClickListener {
                if (!selectedPackages.remove(app.packageName)) {
                    selectedPackages.add(app.packageName)
                }
                checkView.isChecked = selectedPackages.contains(app.packageName)
                updateCount()
            }
            return row
        }
    }
}
