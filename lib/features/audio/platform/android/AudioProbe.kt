package com.example.hardware.probes

import android.content.Context
import android.content.pm.PackageManager

object AudioProbe {
    fun probe(context: Context): Map<String, Any?> {
        val pm = context.packageManager
        if (!pm.hasSystemFeature(PackageManager.FEATURE_MICROPHONE)) {
            return mapOf("present" to false, "info" to null, "reason" to "Este dispositivo no cuenta con micrófono físico.")
        }
        val lowLatency = pm.hasSystemFeature(PackageManager.FEATURE_AUDIO_LOW_LATENCY)
        val info = if (lowLatency) "Micrófono y salida de baja latencia" else "Micrófono y salida de audio disponibles"
        return mapOf("present" to true, "info" to info, "reason" to null)
    }
}
