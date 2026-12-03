package com.example.hardware.probes

import android.content.Context
import android.content.pm.PackageManager

object MultiTouchProbe {
    fun probe(context: Context): Map<String, Any?> {
        val pm = context.packageManager
        val hasTouch = pm.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN) ||
            pm.hasSystemFeature(PackageManager.FEATURE_FAKETOUCH)
        if (!hasTouch) {
            return mapOf("present" to false, "info" to null, "reason" to "Este dispositivo no cuenta con pantalla táctil.")
        }
        val info = when {
            pm.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN_MULTITOUCH_JAZZHAND) ->
                "Pantalla multi-touch (5+ puntos independientes)"
            pm.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN_MULTITOUCH_DISTINCT) ->
                "Pantalla multi-touch (2+ puntos independientes)"
            else -> "Pantalla táctil activa"
        }
        return mapOf("present" to true, "info" to info, "reason" to null)
    }
}
