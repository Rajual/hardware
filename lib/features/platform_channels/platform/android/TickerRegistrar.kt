package com.example.hardware

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

/** Emite un contador cada 1 s mientras haya un oyente (Req. 11.3, 11.4). */
class TickerStreamHandler : EventChannel.StreamHandler {
    private val handler = Handler(Looper.getMainLooper())
    private var counter = 0
    private var runnable: Runnable? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        stop()
        counter = 0
        val sink = events ?: return
        val task = object : Runnable {
            override fun run() {
                counter += 1
                sink.success(counter)
                handler.postDelayed(this, TICK_INTERVAL_MS)
            }
        }
        runnable = task
        handler.postDelayed(task, TICK_INTERVAL_MS)
    }

    override fun onCancel(arguments: Any?) {
        stop()
    }

    private fun stop() {
        runnable?.let { handler.removeCallbacks(it) }
        runnable = null
    }

    companion object {
        const val TICK_INTERVAL_MS = 1000L
    }
}

object TickerRegistrar {
    const val CHANNEL = "hardware/ticker"

    fun register(engine: FlutterEngine) {
        EventChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setStreamHandler(TickerStreamHandler())
    }
}
