package com.example.hardware.probes

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager

object TemperatureProbe {
    fun probe(context: Context): Map<String, Any?> {
        val intent = try {
            context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        } catch (_: Throwable) { null }
        val tenths = intent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
            ?: Int.MIN_VALUE
        val info = if (tenths != Int.MIN_VALUE) {
            "Sensor térmico (${tenths / 10.0} °C)"
        } else {
            "Canal térmico Android activo"
        }
        return mapOf("present" to true, "info" to info, "reason" to null)
    }
}
