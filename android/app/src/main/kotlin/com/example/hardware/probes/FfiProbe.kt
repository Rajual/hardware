package com.example.hardware.probes

import android.os.Build

object FfiProbe {
    fun probe(): Map<String, Any?> = mapOf(
        "present" to true,
        "info" to "ABI nativa ${Build.SUPPORTED_ABIS.firstOrNull() ?: "android"}",
        "reason" to null,
    )
}
