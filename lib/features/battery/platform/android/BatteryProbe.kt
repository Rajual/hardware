package com.example.hardware.probes

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager

object BatteryProbe {
    fun probe(context: Context): Map<String, Any?> {
        val intent = try {
            context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        } catch (_: Throwable) { null }
        val present = intent?.getBooleanExtra(BatteryManager.EXTRA_PRESENT, true) ?: true
        if (!present) {
            return mapOf("present" to false, "info" to null, "reason" to "Este dispositivo no reporta una batería física.")
        }
        val level = intent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = intent?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
        val pct = if (level >= 0 && scale > 0) (level * 100) / scale else null
        val info = if (pct != null) "Batería detectada ($pct%)" else "Batería física detectada"
        return mapOf("present" to true, "info" to info, "reason" to null)
    }
}
