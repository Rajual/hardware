package com.example.hardware.probes

import android.content.Context
import android.os.Build
import android.os.Vibrator
import android.os.VibratorManager

object HapticsProbe {
    fun probe(context: Context): Map<String, Any?> {
        val vibrator: Vibrator? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
        if (vibrator?.hasVibrator() != true) {
            return mapOf("present" to false, "info" to null, "reason" to "Este dispositivo no cuenta con motor háptico / vibrador.")
        }
        val hasAmplitude = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && vibrator.hasAmplitudeControl()
        val info = if (hasAmplitude) "Motor háptico con control de amplitud" else "Motor vibrador estándar"
        return mapOf("present" to true, "info" to info, "reason" to null)
    }
}
