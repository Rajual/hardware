package com.example.hardware.probes

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.biometrics.BiometricManager
import android.os.Build

object BiometricsProbe {
    fun probe(context: Context): Map<String, Any?> {
        val pm = context.packageManager
        val hasFingerprint = pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)
        val hasFace = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            pm.hasSystemFeature(PackageManager.FEATURE_FACE)
        val hasIris = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            pm.hasSystemFeature(PackageManager.FEATURE_IRIS)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val bm = context.getSystemService(BiometricManager::class.java)
            if (bm != null) {
                val status = bm.canAuthenticate(
                    BiometricManager.Authenticators.BIOMETRIC_STRONG or
                        BiometricManager.Authenticators.BIOMETRIC_WEAK,
                )
                return when (status) {
                    BiometricManager.BIOMETRIC_SUCCESS -> entry(
                        true,
                        describe(hasFingerprint, hasFace, hasIris, enrolled = true),
                    )
                    BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> entry(
                        true,
                        describe(hasFingerprint, hasFace, hasIris, enrolled = false),
                    )
                    BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE ->
                        entry(false, reason = "Este dispositivo no tiene hardware biométrico.")
                    BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE ->
                        entry(false, reason = "El hardware biométrico no está disponible actualmente.")
                    else -> fallback(hasFingerprint, hasFace, hasIris)
                }
            }
        }
        return fallback(hasFingerprint, hasFace, hasIris)
    }

    private fun fallback(fp: Boolean, face: Boolean, iris: Boolean): Map<String, Any?> =
        if (fp || face || iris) entry(true, describe(fp, face, iris, enrolled = true))
        else entry(false, reason = "Este dispositivo no tiene hardware biométrico.")

    private fun describe(fp: Boolean, face: Boolean, iris: Boolean, enrolled: Boolean): String {
        val kinds = buildList {
            if (fp) add("Huella")
            if (face) add("Rostro")
            if (iris) add("Iris")
        }
        val hw = if (kinds.isEmpty()) "Sensor biométrico" else kinds.joinToString(" + ")
        return if (enrolled) "$hw disponible" else "$hw presente · Sin biometría inscrita"
    }

    private fun entry(present: Boolean, info: String? = null, reason: String? = null) =
        mapOf("present" to present, "info" to info, "reason" to reason)
}
