package com.example.hardware.probes

import android.content.Context
import android.content.pm.PackageManager
import android.location.LocationManager
import android.os.Build

object GpsProbe {
    fun probe(context: Context): Map<String, Any?> {
        val pm = context.packageManager
        val hasGpsFeature = pm.hasSystemFeature(PackageManager.FEATURE_LOCATION_GPS)
        val lm = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        val hasProvider = try {
            lm?.allProviders?.contains(LocationManager.GPS_PROVIDER) == true
        } catch (_: Throwable) { false }
        if (!hasGpsFeature && !hasProvider) {
            return mapOf("present" to false, "info" to null, "reason" to "Este dispositivo no cuenta con receptor GPS.")
        }
        val enabled = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) lm?.isLocationEnabled == true
            else lm?.isProviderEnabled(LocationManager.GPS_PROVIDER) == true
        } catch (_: Throwable) { true }
        val info = if (enabled) "Receptor GPS activo" else "Hardware GPS presente · Ubicación desactivada"
        return mapOf("present" to true, "info" to info, "reason" to null)
    }
}
