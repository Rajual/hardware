package com.example.hardware.probes

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.camera2.CameraManager

object CameraProbe {
    fun probe(context: Context): Map<String, Any?> {
        val hasFeature = context.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)
        val cm = context.getSystemService(Context.CAMERA_SERVICE) as? CameraManager
        val count = try { cm?.cameraIdList?.size ?: 0 } catch (_: Throwable) { 0 }
        if (!hasFeature || count <= 0) {
            return mapOf("present" to false, "info" to null, "reason" to "No se detectaron cámaras físicas en este dispositivo.")
        }
        val info = if (count == 1) "1 cámara física detectada" else "$count cámaras físicas detectadas"
        return mapOf("present" to true, "info" to info, "reason" to null)
    }
}
