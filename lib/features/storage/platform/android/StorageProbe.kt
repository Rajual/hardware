package com.example.hardware.probes

import android.content.Context

object StorageProbe {
    fun probe(context: Context): Map<String, Any?> {
        val writable = try {
            context.filesDir.canWrite() && context.cacheDir.canWrite()
        } catch (_: Throwable) { false }
        return if (writable) {
            mapOf("present" to true, "info" to "Almacenamiento interno de aplicación (lectura/escritura)", "reason" to null)
        } else {
            mapOf("present" to false, "info" to null, "reason" to "El almacenamiento local de la aplicación no permite escritura.")
        }
    }
}
