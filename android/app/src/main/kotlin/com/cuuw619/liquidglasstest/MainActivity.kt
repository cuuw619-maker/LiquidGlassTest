package com.cuuw619.liquidglasstest

import android.content.Context
import android.graphics.Color
import android.view.View
import android.widget.FrameLayout
import com.example.liquidglass.GlassMaterial
import com.example.liquidglass.LiquidGlassView
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class MainActivity : FlutterActivity() {
    private val glassViews = mutableMapOf<Int, LiquidGlassView>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        flutterEngine.platformViewsController.registry.registerViewFactory(
            "liquid_glass/native_view",
            LiquidGlassFactory(
                onCreated = { id, view -> glassViews[id] = view },
                onDisposed = { id -> glassViews.remove(id) }
            )
        )

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "liquid_glass/controls")
            .setMethodCallHandler { call, result ->
                if (call.method != "update") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val args = call.arguments as? Map<*, *>
                val id = (args?.get("viewId") as? Number)?.toInt()
                val glass = id?.let { glassViews[it] }
                if (glass == null) {
                    result.success(false)
                    return@setMethodCallHandler
                }

                args?.let { values ->
                    (values["refraction"] as? Number)?.let { glass.refractionHeight = it.toFloat() }
                    (values["dispersion"] as? Number)?.let { glass.dispersionStrength = it.toFloat() }
                    (values["bevel"] as? Number)?.let { glass.bevelWidth = it.toFloat() }
                    (values["blur"] as? Number)?.let { glass.blurAmount = it.toFloat() }
                    (values["saturation"] as? Number)?.let { glass.saturation = it.toFloat() }
                    (values["sensor"] as? Boolean)?.let { glass.enableSensorHighlight = it }
                    (values["adaptive"] as? Boolean)?.let { glass.enableAdaptiveTint = it }
                    (values["material"] as? String)?.let {
                        glass.material = if (it == "clear") GlassMaterial.CLEAR else GlassMaterial.REGULAR
                    }
                }
                glass.invalidate()
                result.success(true)
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        glassViews.clear()
        super.cleanUpFlutterEngine(flutterEngine)
    }
}

private class LiquidGlassFactory(
    private val onCreated: (Int, LiquidGlassView) -> Unit,
    private val onDisposed: (Int) -> Unit
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val values = args as? Map<*, *> ?: emptyMap<Any, Any>()
        val glass = LiquidGlassView(context).apply {
            setBackgroundColor(Color.TRANSPARENT)
            enableDynamicBackground = true
            useShaderPipeline = true
            material = if (values["material"] == "clear") GlassMaterial.CLEAR else GlassMaterial.REGULAR
            cornerRadius = ((values["radius"] as? Number)?.toFloat() ?: 28f) *
                resources.displayMetrics.density
            refractionHeight = (values["refraction"] as? Number)?.toFloat() ?: 160f
            bevelWidth = (values["bevel"] as? Number)?.toFloat() ?: 48f
            refractionFalloff = 2f
            dispersionStrength = (values["dispersion"] as? Number)?.toFloat() ?: 0.16f
            enableSensorHighlight = values["sensor"] as? Boolean ?: true
            enableAdaptiveTint = values["adaptive"] as? Boolean ?: true
            enableEdgeHighlight = true
            enableBackdropBlur = true
            blurAmount = (values["blur"] as? Number)?.toFloat() ?: 0.045f
            saturation = (values["saturation"] as? Number)?.toFloat() ?: 145f
            enablePressEffect = true
            pressScale = 0.975f
            elevation = 8f * resources.displayMetrics.density
            clipChildren = false
            clipToPadding = false
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
            importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
        }
        onCreated(viewId, glass)
        return object : PlatformView {
            override fun getView(): View = glass
            override fun dispose() {
                onDisposed(viewId)
            }
        }
    }
}
