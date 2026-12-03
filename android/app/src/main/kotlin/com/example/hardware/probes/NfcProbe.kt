package com.example.hardware.probes

import android.content.Context
import android.content.pm.PackageManager
import android.nfc.NfcAdapter

object NfcProbe {
    fun probe(context: Context): Map<String, Any?> {
        val hasNfc = context.packageManager.hasSystemFeature(PackageManager.FEATURE_NFC)
        val adapter = try { NfcAdapter.getDefaultAdapter(context) } catch (_: Throwable) { null }
        if (!hasNfc || adapter == null) {
            return mapOf("present" to false, "info" to null, "reason" to "Este dispositivo no cuenta con controlador NFC.")
        }
        val info = if (adapter.isEnabled) "Controlador NFC activo" else "Hardware NFC presente · Desactivado en ajustes"
        return mapOf("present" to true, "info" to info, "reason" to null)
    }
}
