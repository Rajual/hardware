package com.example.hardware.probes

import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.pm.PackageManager

object BleProbe {
    fun probe(context: Context): Map<String, Any?> {
        val hasBle = context.packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE)
        val adapter = (context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter
        if (!hasBle || adapter == null) {
            return mapOf("present" to false, "info" to null, "reason" to "Este dispositivo no cuenta con adaptador Bluetooth Low Energy.")
        }
        val enabled = try { adapter.isEnabled } catch (_: Throwable) { true }
        val info = if (enabled) "Radio Bluetooth LE activa" else "Hardware BLE presente · Bluetooth apagado"
        return mapOf("present" to true, "info" to info, "reason" to null)
    }
}
