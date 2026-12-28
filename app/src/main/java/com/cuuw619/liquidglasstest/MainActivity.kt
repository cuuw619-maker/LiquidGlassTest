package com.cuuw619.liquidglasstest

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.SeekBar
import android.widget.TextView
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.ui.Modifier
import androidx.compose.ui.viewinterop.AndroidView
import com.example.liquidglass.GlassMaterial
import com.example.liquidglass.LiquidGlassView
import kotlin.math.roundToInt

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        window.statusBarColor = Color.TRANSPARENT
        window.navigationBarColor = Color.TRANSPARENT
        setContent {
            AndroidView(
                modifier = Modifier.fillMaxSize(),
                factory = { LiquidGlassPlayground(it) }
            )
        }
    }
}

private class LiquidGlassPlayground(context: Context) : FrameLayout(context) {
    private val density = resources.displayMetrics.density
    private val lensViews = mutableListOf<LiquidGlassView>()
    private var refraction = 160f
    private var dispersion = 16
    private var bevel = 48f

    private fun dp(value: Int): Int = (value * density).roundToInt()

    init {
        clipChildren = false
        clipToPadding = false
        setBackgroundColor(Color.rgb(15, 20, 38))

        addView(ImageViewCompat.wallpaper(context), LayoutParams(
            LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT
        ))
        addView(BackdropDetails(context), LayoutParams(
            LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT
        ))

        addHeader()
        addHeroPanel()
        addControlPanel()
        addFloatingLens()
        addFooter()
    }

    private fun addHeader() {
        val header = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(24), dp(54), dp(24), 0)
        }
        header.addView(label("LIQUID GLASS LAB", 11f, 0xCCFFFFFF.toInt(), true))
        header.addView(label("Оптика, которую можно потрогать", 25f, Color.WHITE, true).apply {
            setPadding(0, dp(7), 0, 0)
        })
        header.addView(label("Живая демонстрация SDF-преломления", 13f, 0xCCFFFFFF.toInt(), false).apply {
            setPadding(0, dp(5), 0, 0)
        })
        addView(header, LayoutParams(LayoutParams.MATCH_PARENT, dp(145), Gravity.TOP))
    }

    private fun addHeroPanel() {
        val glass = createGlass(30, 208)
        val content = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(22), dp(18), dp(22), dp(18))
        }
        content.addView(label("LIVE REFRACTION", 11f, 0xD9FFFFFF.toInt(), true))
        content.addView(label("Стеклянная линза", 23f, Color.WHITE, true).apply {
            setPadding(0, dp(8), 0, dp(5))
        })
        content.addView(label(
            "Перемещай устройство или меняй параметры ниже. Свет, цвет и детали фона проходят через настоящую линзу.",
            13f, 0xE6FFFFFF.toInt(), false
        ))
        content.addView(label("SDF  •  DISPERSION  •  SPECULAR", 10f, 0xCCFFFFFF.toInt(), true).apply {
            setPadding(0, dp(14), 0, 0)
        })
        glass.addView(content, LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT))
        addView(glass, LayoutParams(LayoutParams.MATCH_PARENT, dp(208), Gravity.TOP).apply {
            setMargins(dp(20), dp(170), dp(20), 0)
        })
    }

    private fun addControlPanel() {
        val glass = createGlass(24, 292)
        val panel = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(17), dp(20), dp(12))
        }
        panel.addView(label("ПАРАМЕТРЫ ЛИНЗЫ", 11f, 0xD9FFFFFF.toInt(), true))
        panel.addView(label("Настрой эффект в реальном времени", 16f, Color.WHITE, true).apply {
            setPadding(0, dp(5), 0, dp(8))
        })
        panel.addView(parameter("Высота преломления", 0, 300, refraction.roundToInt()) {
            refraction = it.toFloat()
            lensViews.forEach { lens -> lens.refractionHeight = refraction }
        })
        panel.addView(parameter("Цветовая дисперсия", 0, 40, dispersion) {
            dispersion = it
            lensViews.forEach { lens -> lens.dispersionStrength = dispersion / 100f }
        })
        panel.addView(parameter("Толщина края", 2, 100, bevel.roundToInt()) {
            bevel = it.toFloat()
            lensViews.forEach { lens -> lens.bevelWidth = bevel }
        })
        panel.addView(label("Переключатели и материалы", 12f, 0xE6FFFFFF.toInt(), true).apply {
            setPadding(0, dp(5), 0, dp(7))
        })
        panel.addView(toggleRow("Физические блики датчика", true) { enabled ->
            lensViews.forEach { it.enableSensorHighlight = enabled }
        })
        panel.addView(toggleRow("Адаптивный оттенок", true) { enabled ->
            lensViews.forEach { it.enableAdaptiveTint = enabled }
        })
        glass.addView(panel, LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT))
        addView(glass, LayoutParams(LayoutParams.MATCH_PARENT, dp(292), Gravity.TOP).apply {
            setMargins(dp(20), dp(398), dp(20), 0)
        })
    }

    private fun addFloatingLens() {
        val glass = createGlass(999, 58)
        val text = label("✦  DRAG THE GLASS", 12f, Color.WHITE, true).apply {
            gravity = Gravity.CENTER
        }
        glass.addView(text, LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT))
        val params = LayoutParams(dp(190), dp(58), Gravity.TOP or Gravity.END).apply {
            setMargins(0, dp(112), dp(22), 0)
        }
        addView(glass, params)

        var downX = 0f
        var downY = 0f
        var startX = 0f
        var startY = 0f
        glass.setOnTouchListener { view, event ->
            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    downX = event.rawX
                    downY = event.rawY
                    startX = view.x
                    startY = view.y
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    view.x = (startX + event.rawX - downX).coerceIn(0f, (width - view.width).toFloat())
                    view.y = (startY + event.rawY - downY).coerceIn(0f, (height - view.height).toFloat())
                    true
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    view.performClick()
                    true
                }
                else -> true
            }
        }
    }

    private fun addFooter() {
        addView(label("ORIGINAL LIQUID GLASS ENGINE  •  QWEA0", 9f, 0xBFFFFFFF.toInt(), true).apply {
            gravity = Gravity.CENTER
            textAlignment = TEXT_ALIGNMENT_CENTER
        }, LayoutParams(LayoutParams.MATCH_PARENT, dp(28), Gravity.BOTTOM).apply {
            bottomMargin = dp(10)
        })
    }

    private fun createGlass(radiusDp: Int, heightDp: Int): LiquidGlassView {
        return LiquidGlassView(context).apply {
            layoutParams = LayoutParams(LayoutParams.MATCH_PARENT, dp(heightDp))
            enableDynamicBackground = true
            useShaderPipeline = true
            material = GlassMaterial.REGULAR
            cornerRadius = dp(radiusDp).toFloat()
            refractionHeight = refraction
            bevelWidth = bevel
            refractionFalloff = 2f
            dispersionStrength = dispersion / 100f
            enableSensorHighlight = true
            enableAdaptiveTint = true
            enableEdgeHighlight = true
            enableBackdropBlur = true
            blurAmount = 0.045f
            saturation = 145f
            enablePressEffect = true
            pressScale = 0.975f
            elevation = dp(8).toFloat()
            lensViews.add(this)
        }
    }

    private fun parameter(
        title: String,
        min: Int,
        max: Int,
        initial: Int,
        onChanged: (Int) -> Unit
    ): View {
        val block = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
        }
        val row = LinearLayout(context).apply {
            gravity = Gravity.CENTER_VERTICAL
        }
        row.addView(label(title, 12f, 0xF2FFFFFF.toInt(), false), LinearLayout.LayoutParams(0, dp(25), 1f))
        val value = label(initial.toString(), 12f, Color.WHITE, true).apply {
            gravity = Gravity.END or Gravity.CENTER_VERTICAL
        }
        row.addView(value, LinearLayout.LayoutParams(dp(42), dp(25)))
        block.addView(row)
        val seek = SeekBar(context).apply {
            this.max = max - min
            progress = initial - min
            progressTintList = android.content.res.ColorStateList.valueOf(Color.WHITE)
            thumbTintList = android.content.res.ColorStateList.valueOf(Color.WHITE)
            progressBackgroundTintList = android.content.res.ColorStateList.valueOf(0x55FFFFFF)
            setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
                override fun onProgressChanged(bar: SeekBar?, progress: Int, fromUser: Boolean) {
                    val current = progress + min
                    value.text = current.toString()
                    onChanged(current)
                }
                override fun onStartTrackingTouch(bar: SeekBar?) = Unit
                override fun onStopTrackingTouch(bar: SeekBar?) = Unit
            })
        }
        block.addView(seek, LayoutParams(LayoutParams.MATCH_PARENT, dp(34)))
        return block
    }

    private fun toggleRow(title: String, initial: Boolean, onChanged: (Boolean) -> Unit): View {
        val row = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            minimumHeight = dp(34)
        }
        row.addView(label(title, 12f, 0xF2FFFFFF.toInt(), false), LinearLayout.LayoutParams(0, dp(34), 1f))
        val toggle = android.widget.Switch(context).apply {
            isChecked = initial
            buttonTintList = android.content.res.ColorStateList.valueOf(Color.WHITE)
            setOnCheckedChangeListener { _, checked -> onChanged(checked) }
        }
        row.addView(toggle)
        return row
    }

    private fun label(textValue: String, size: Float, color: Int, bold: Boolean): TextView =
        TextView(context).apply {
            text = textValue
            textSize = size
            setTextColor(color)
            typeface = if (bold) Typeface.create("sans-serif-medium", Typeface.NORMAL) else Typeface.create("sans-serif", Typeface.NORMAL)
            includeFontPadding = false
        }
}

private object ImageViewCompat {
    fun wallpaper(context: Context): android.widget.ImageView =
        android.widget.ImageView(context).apply {
            setImageResource(R.drawable.wallpaper)
            scaleType = android.widget.ImageView.ScaleType.CENTER_CROP
            contentDescription = null
        }
}

private class BackdropDetails(context: Context) : View(context) {
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val colors = intArrayOf(
        0xFF8D6BB7.toInt(), 0xFF3D789D.toInt(), 0xFFD17D88.toInt(),
        0xFFDBA75C.toInt(), 0xFF557D9B.toInt(), 0xFF9673A8.toInt()
    )

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val density = resources.displayMetrics.density
        val size = 42f * density
        val gap = 13f * density
        val top = 0.47f * height
        for (row in 0..2) {
            for (column in 0..5) {
                val left = 18f * density + column * (size + gap)
                val y = top + row * (size + gap)
                paint.color = colors[(row * 3 + column) % colors.size]
                canvas.drawRoundRect(left, y, left + size, y + size, 13f * density, 13f * density, paint)
                paint.color = 0x66FFFFFF
                paint.textSize = 19f * density
                paint.textAlign = Paint.Align.CENTER
                canvas.drawText(listOf("✦", "◈", "●", "⌁", "◇", "◎")[(row + column) % 6],
                    left + size / 2f, y + size * .64f, paint)
            }
        }
    }
}
