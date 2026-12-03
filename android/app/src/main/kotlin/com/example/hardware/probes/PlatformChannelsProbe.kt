package com.example.hardware.probes

import android.os.Build

object PlatformChannelsProbe {
    fun probe(): Map<String, Any?> = mapOf(
        "present" to true,
        "info" to "Canal nativo Android (${Build.MANUFACTURER} ${Build.MODEL})",
        "reason" to null,
    )
}
