package com.example.hardware.probes

import android.view.InputDevice

object InputPeripheralsProbe {
    fun probe(): Map<String, Any?> {
        val ids = try { InputDevice.getDeviceIds() } catch (_: Throwable) { IntArray(0) }
        if (ids.isEmpty()) {
            return mapOf("present" to false, "info" to null, "reason" to "No se detectaron periféricos de entrada.")
        }
        return mapOf("present" to true, "info" to "${ids.size} dispositivos de entrada registrados", "reason" to null)
    }
}
