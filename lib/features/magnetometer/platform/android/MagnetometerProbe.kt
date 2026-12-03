package com.example.hardware.probes

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorManager

object MagnetometerProbe {
    fun probe(context: Context): Map<String, Any?> {
        val sm = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        val sensor = sm?.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
            ?: return mapOf("present" to false, "info" to null, "reason" to "Este dispositivo no cuenta con magnetómetro (brújula).")
        val vendor = sensor.vendor?.trim().orEmpty()
        val label = if (vendor.isNotEmpty()) "${sensor.name} · $vendor" else sensor.name
        return mapOf("present" to true, "info" to label, "reason" to null)
    }
}
