package com.example.hardware

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

object TemperatureRegistrar {
    const val CHANNEL = "hardware/temperature"

    fun register(engine: FlutterEngine, context: Context) {
        val appContext = context.applicationContext
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "readTemperature") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val intent = appContext.registerReceiver(
                    null,
                    IntentFilter(Intent.ACTION_BATTERY_CHANGED),
                )
                val tenths = intent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
                    ?: Int.MIN_VALUE
                val celsius = if (tenths != Int.MIN_VALUE) tenths / 10.0 else null

                val thermalState = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    val pm = appContext.getSystemService(Context.POWER_SERVICE) as? PowerManager
                    when (pm?.currentThermalStatus) {
                        PowerManager.THERMAL_STATUS_NONE,
                        PowerManager.THERMAL_STATUS_LIGHT -> "nominal"
                        PowerManager.THERMAL_STATUS_MODERATE -> "fair"
                        PowerManager.THERMAL_STATUS_SEVERE -> "serious"
                        PowerManager.THERMAL_STATUS_CRITICAL,
                        PowerManager.THERMAL_STATUS_EMERGENCY,
                        PowerManager.THERMAL_STATUS_SHUTDOWN -> "critical"
                        else -> "nominal"
                    }
                } else {
                    "nominal"
                }

                result.success(
                    mapOf(
                        "celsius" to celsius,
                        "thermalState" to thermalState,
                        "source" to "battery",
                    ),
                )
            }
    }
}
