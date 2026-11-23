package com.example.hardware

import android.content.Context
import android.graphics.Color
import android.view.Gravity
import android.view.View
import android.widget.TextView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

/** Vista nativa (TextView) creada desde Dart con `{color, text}` (Req. 11.9, 11.10). */
class NativeView(
    context: Context,
    viewId: Int,
    args: Any?,
    messenger: BinaryMessenger,
) : PlatformView {
    private val textView = TextView(context).apply {
        gravity = Gravity.CENTER
        textSize = 20f
    }
    private val channel = MethodChannel(messenger, "${NativeViewRegistrar.CHANNEL_PREFIX}$viewId")

    init {
        apply(args)
        channel.setMethodCallHandler { call, result ->
            if (call.method == "update") {
                apply(call.arguments)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    override fun getView(): View = textView

    override fun dispose() {
        channel.setMethodCallHandler(null)
    }

    private fun apply(args: Any?) {
        val map = args as? Map<*, *> ?: return
        (map["color"] as? Number)?.let { number ->
            val argb = number.toInt()
            textView.setBackgroundColor(argb)
            val luminance = (0.299 * Color.red(argb) + 0.587 * Color.green(argb) +
                0.114 * Color.blue(argb)) / 255.0
            textView.setTextColor(if (luminance > 0.5) Color.BLACK else Color.WHITE)
        }
        (map["text"] as? String)?.let { textView.text = it }
    }
}

class NativeViewFactory(private val messenger: BinaryMessenger) :
    PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        NativeView(context, viewId, args, messenger)
}

object NativeViewRegistrar {
    const val VIEW_TYPE = "hardware/native_view"
    const val CHANNEL_PREFIX = "hardware/native_view_"

    fun register(engine: FlutterEngine) {
        engine.platformViewsController.registry.registerViewFactory(
            VIEW_TYPE,
            NativeViewFactory(engine.dartExecutor.binaryMessenger),
        )
    }
}
