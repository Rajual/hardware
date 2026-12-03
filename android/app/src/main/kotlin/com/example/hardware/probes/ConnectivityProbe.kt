package com.example.hardware.probes

import android.content.Context
import android.content.pm.PackageManager
import android.net.ConnectivityManager

object ConnectivityProbe {
    fun probe(context: Context): Map<String, Any?> {
        context.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
            ?: return mapOf("present" to false, "info" to null, "reason" to "Servicio de conectividad de red no disponible.")
        val pm = context.packageManager
        val interfaces = buildList {
            if (pm.hasSystemFeature(PackageManager.FEATURE_WIFI)) add("Wi-Fi")
            if (pm.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)) add("Datos móviles")
            if (pm.hasSystemFeature(PackageManager.FEATURE_ETHERNET)) add("Ethernet")
        }
        val label = if (interfaces.isEmpty()) "Adaptador de red activo" else interfaces.joinToString(" · ")
        return mapOf("present" to true, "info" to label, "reason" to null)
    }
}
