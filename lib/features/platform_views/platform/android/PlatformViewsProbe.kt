package com.example.hardware.probes

object PlatformViewsProbe {
    fun probe(): Map<String, Any?> = mapOf(
        "present" to true,
        "info" to "AndroidView (TextView nativo registrado)",
        "reason" to null,
    )
}
