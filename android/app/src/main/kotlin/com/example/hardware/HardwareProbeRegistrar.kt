package com.example.hardware

import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorManager
import android.hardware.biometrics.BiometricManager
import android.hardware.camera2.CameraManager
import android.location.LocationManager
import android.net.ConnectivityManager
import android.nfc.NfcAdapter
import android.os.BatteryManager
import android.os.Build
import android.os.Vibrator
import android.os.VibratorManager
import android.view.InputDevice
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Sonda nativa de hardware (`hardware/probes`).
 *
 * Inspecciona de forma veraz y sin solicitar permisos qué sensores y
 * subsistemas existen físicamente en el dispositivo Android y pueden probarse.
 */
class HardwareProbeHandler(private val context: Context) {
    private val packageManager: PackageManager = context.packageManager
    private val sensorManager: SensorManager? =
        context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager

    fun probeAll(): Map<String, Map<String, Any?>> = mapOf(
        "biometrics" to probeBiometrics(),
        "accelerometer" to probeSensor(
            Sensor.TYPE_ACCELEROMETER,
            "Este dispositivo no cuenta con acelerómetro físico.",
        ),
        "gps" to probeGps(),
        "camera" to probeCamera(),
        "gyroscope" to probeSensor(
            Sensor.TYPE_GYROSCOPE,
            "Este dispositivo no cuenta con giroscopio físico.",
        ),
        "magnetometer" to probeSensor(
            Sensor.TYPE_MAGNETIC_FIELD,
            "Este dispositivo no cuenta con magnetómetro (brújula).",
        ),
        "barometer" to probeSensor(
            Sensor.TYPE_PRESSURE,
            "Este dispositivo no cuenta con sensor barométrico (presión).",
        ),
        "connectivity" to probeConnectivity(),
        "ble" to probeBle(),
        "nfc" to probeNfc(),
        "audio" to probeAudio(),
        "haptics" to probeHaptics(),
        "lightSensor" to probeSensor(
            Sensor.TYPE_LIGHT,
            "Este dispositivo no cuenta con sensor de luz ambiental.",
        ),
        "proximity" to probeSensor(
            Sensor.TYPE_PROXIMITY,
            "Este dispositivo no cuenta con sensor de proximidad.",
        ),
        "multiTouch" to probeMultiTouch(),
        "battery" to probeBattery(),
        "storage" to probeStorage(),
        "inputPeripherals" to probeInputPeripherals(),
        "platformChannels" to entry(
            present = true,
            info = "Canal nativo Android (${Build.MANUFACTURER} ${Build.MODEL})",
        ),
        "ffi" to entry(
            present = true,
            info = "ABI nativa ${Build.SUPPORTED_ABIS.firstOrNull() ?: "android"}",
        ),
        "platformViews" to entry(
            present = true,
            info = "AndroidView (TextView nativo registrado)",
        ),
    )

    private fun probeSensor(type: Int, missingReason: String): Map<String, Any?> {
        val sensor = sensorManager?.getDefaultSensor(type)
        if (sensor == null) {
            return entry(present = false, reason = missingReason)
        }
        val vendor = sensor.vendor?.trim().orEmpty()
        val label = if (vendor.isNotEmpty()) "${sensor.name} · $vendor" else sensor.name
        return entry(present = true, info = label)
    }

    private fun probeBiometrics(): Map<String, Any?> {
        val hasFingerprintFeature =
            packageManager.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)
        val hasFaceFeature =
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                packageManager.hasSystemFeature(PackageManager.FEATURE_FACE)
        val hasIrisFeature =
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                packageManager.hasSystemFeature(PackageManager.FEATURE_IRIS)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val bm = context.getSystemService(BiometricManager::class.java)
            if (bm != null) {
                val status = bm.canAuthenticate(
                    BiometricManager.Authenticators.BIOMETRIC_STRONG or
                        BiometricManager.Authenticators.BIOMETRIC_WEAK,
                )
                return when (status) {
                    BiometricManager.BIOMETRIC_SUCCESS -> entry(
                        present = true,
                        info = describeBiometricHardware(
                            hasFingerprintFeature,
                            hasFaceFeature,
                            hasIrisFeature,
                            enrolled = true,
                        ),
                    )
                    BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> entry(
                        present = true,
                        info = describeBiometricHardware(
                            hasFingerprintFeature,
                            hasFaceFeature,
                            hasIrisFeature,
                            enrolled = false,
                        ),
                    )
                    BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE -> entry(
                        present = false,
                        reason = "Este dispositivo no tiene hardware biométrico.",
                    )
                    BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE -> entry(
                        present = false,
                        reason = "El hardware biométrico no está disponible actualmente.",
                    )
                    else -> {
                        val anyFeature = hasFingerprintFeature || hasFaceFeature || hasIrisFeature
                        if (anyFeature) {
                            entry(
                                present = true,
                                info = describeBiometricHardware(
                                    hasFingerprintFeature,
                                    hasFaceFeature,
                                    hasIrisFeature,
                                    enrolled = true,
                                ),
                            )
                        } else {
                            entry(
                                present = false,
                                reason = "Este dispositivo no tiene hardware biométrico.",
                            )
                        }
                    }
                }
            }
        }

        val anyFeature = hasFingerprintFeature || hasFaceFeature || hasIrisFeature
        return if (anyFeature) {
            entry(
                present = true,
                info = describeBiometricHardware(
                    hasFingerprintFeature,
                    hasFaceFeature,
                    hasIrisFeature,
                    enrolled = true,
                ),
            )
        } else {
            entry(
                present = false,
                reason = "Este dispositivo no tiene hardware biométrico.",
            )
        }
    }

    private fun describeBiometricHardware(
        fingerprint: Boolean,
        face: Boolean,
        iris: Boolean,
        enrolled: Boolean,
    ): String {
        val kinds = mutableListOf<String>()
        if (fingerprint) kinds.add("Huella")
        if (face) kinds.add("Rostro")
        if (iris) kinds.add("Iris")
        val hw = if (kinds.isEmpty()) "Sensor biométrico" else kinds.joinToString(" + ")
        return if (enrolled) "$hw disponible" else "$hw presente · Sin biometría inscrita"
    }

    private fun probeCamera(): Map<String, Any?> {
        val hasFeature = packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)
        val cameraManager = context.getSystemService(Context.CAMERA_SERVICE) as? CameraManager
        val count = try {
            cameraManager?.cameraIdList?.size ?: 0
        } catch (_: Throwable) {
            0
        }
        if (!hasFeature || count <= 0) {
            return entry(
                present = false,
                reason = "No se detectaron cámaras físicas en este dispositivo.",
            )
        }
        val info = if (count == 1) "1 cámara física detectada" else "$count cámaras físicas detectadas"
        return entry(present = true, info = info)
    }

    private fun probeGps(): Map<String, Any?> {
        val hasGpsFeature = packageManager.hasSystemFeature(PackageManager.FEATURE_LOCATION_GPS)
        val locationManager = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        val hasProvider = try {
            locationManager?.allProviders?.contains(LocationManager.GPS_PROVIDER) == true
        } catch (_: Throwable) {
            false
        }
        if (!hasGpsFeature && !hasProvider) {
            return entry(
                present = false,
                reason = "Este dispositivo no cuenta con receptor GPS.",
            )
        }
        val enabled = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                locationManager?.isLocationEnabled == true
            } else {
                locationManager?.isProviderEnabled(LocationManager.GPS_PROVIDER) == true
            }
        } catch (_: Throwable) {
            true
        }
        val info = if (enabled) {
            "Receptor GPS activo"
        } else {
            "Hardware GPS presente · Ubicación desactivada"
        }
        return entry(present = true, info = info)
    }

    private fun probeConnectivity(): Map<String, Any?> {
        val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
            ?: return entry(
                present = false,
                reason = "Servicio de conectividad de red no disponible.",
            )
        val interfaces = mutableListOf<String>()
        if (packageManager.hasSystemFeature(PackageManager.FEATURE_WIFI)) interfaces.add("Wi-Fi")
        if (packageManager.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)) interfaces.add("Datos móviles")
        if (packageManager.hasSystemFeature(PackageManager.FEATURE_ETHERNET)) interfaces.add("Ethernet")
        val label = if (interfaces.isEmpty()) "Adaptador de red activo" else interfaces.joinToString(" · ")
        return entry(present = true, info = label)
    }

    private fun probeBle(): Map<String, Any?> {
        val hasBle = packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE)
        val btManager = context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
        val adapter = btManager?.adapter
        if (!hasBle || adapter == null) {
            return entry(
                present = false,
                reason = "Este dispositivo no cuenta con adaptador Bluetooth Low Energy.",
            )
        }
        val enabled = try {
            adapter.isEnabled
        } catch (_: Throwable) {
            true
        }
        val info = if (enabled) {
            "Radio Bluetooth LE activa"
        } else {
            "Hardware BLE presente · Bluetooth apagado"
        }
        return entry(present = true, info = info)
    }

    private fun probeNfc(): Map<String, Any?> {
        val hasNfcFeature = packageManager.hasSystemFeature(PackageManager.FEATURE_NFC)
        val adapter = try {
            NfcAdapter.getDefaultAdapter(context)
        } catch (_: Throwable) {
            null
        }
        if (!hasNfcFeature || adapter == null) {
            return entry(
                present = false,
                reason = "Este dispositivo no cuenta con controlador NFC.",
            )
        }
        val info = if (adapter.isEnabled) {
            "Controlador NFC activo"
        } else {
            "Hardware NFC presente · Desactivado en ajustes"
        }
        return entry(present = true, info = info)
    }

    private fun probeAudio(): Map<String, Any?> {
        val hasMic = packageManager.hasSystemFeature(PackageManager.FEATURE_MICROPHONE)
        if (!hasMic) {
            return entry(
                present = false,
                reason = "Este dispositivo no cuenta con micrófono físico.",
            )
        }
        val lowLatency = packageManager.hasSystemFeature(PackageManager.FEATURE_AUDIO_LOW_LATENCY)
        val info = if (lowLatency) {
            "Micrófono y salida de baja latencia"
        } else {
            "Micrófono y salida de audio disponibles"
        }
        return entry(present = true, info = info)
    }

    private fun probeHaptics(): Map<String, Any?> {
        val vibrator: Vibrator? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val vm = context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            vm?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
        val hasVibrator = vibrator?.hasVibrator() == true
        if (!hasVibrator) {
            return entry(
                present = false,
                reason = "Este dispositivo no cuenta con motor háptico / vibrador.",
            )
        }
        val hasAmplitude = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            vibrator?.hasAmplitudeControl() == true
        val info = if (hasAmplitude) {
            "Motor háptico con control de amplitud"
        } else {
            "Motor vibrador estándar"
        }
        return entry(present = true, info = info)
    }

    private fun probeMultiTouch(): Map<String, Any?> {
        val hasTouch = packageManager.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN) ||
            packageManager.hasSystemFeature(PackageManager.FEATURE_FAKETOUCH)
        if (!hasTouch) {
            return entry(
                present = false,
                reason = "Este dispositivo no cuenta con pantalla táctil.",
            )
        }
        val jazzHand = packageManager.hasSystemFeature(
            PackageManager.FEATURE_TOUCHSCREEN_MULTITOUCH_JAZZHAND,
        )
        val distinct = packageManager.hasSystemFeature(
            PackageManager.FEATURE_TOUCHSCREEN_MULTITOUCH_DISTINCT,
        )
        val info = when {
            jazzHand -> "Pantalla multi-touch (5+ puntos independientes)"
            distinct -> "Pantalla multi-touch (2+ puntos independientes)"
            else -> "Pantalla táctil activa"
        }
        return entry(present = true, info = info)
    }

    private fun probeBattery(): Map<String, Any?> {
        val intent = try {
            context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        } catch (_: Throwable) {
            null
        }
        val present = intent?.getBooleanExtra(BatteryManager.EXTRA_PRESENT, true) ?: true
        if (!present) {
            return entry(
                present = false,
                reason = "Este dispositivo no reporta una batería física.",
            )
        }
        val level = intent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = intent?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
        val pct = if (level >= 0 && scale > 0) (level * 100) / scale else null
        val info = if (pct != null) "Batería detectada ($pct%)" else "Batería física detectada"
        return entry(present = true, info = info)
    }

    private fun probeStorage(): Map<String, Any?> {
        val writable = try {
            context.filesDir.canWrite() && context.cacheDir.canWrite()
        } catch (_: Throwable) {
            false
        }
        return if (writable) {
            entry(present = true, info = "Almacenamiento interno de aplicación (lectura/escritura)")
        } else {
            entry(
                present = false,
                reason = "El almacenamiento local de la aplicación no permite escritura.",
            )
        }
    }

    private fun probeInputPeripherals(): Map<String, Any?> {
        val ids = try {
            InputDevice.getDeviceIds()
        } catch (_: Throwable) {
            IntArray(0)
        }
        if (ids.isEmpty()) {
            return entry(
                present = false,
                reason = "No se detectaron periféricos de entrada.",
            )
        }
        return entry(
            present = true,
            info = "${ids.size} dispositivos de entrada registrados",
        )
    }

    private fun entry(
        present: Boolean,
        info: String? = null,
        reason: String? = null,
    ): Map<String, Any?> = mapOf(
        "present" to present,
        "info" to info,
        "reason" to reason,
    )
}

object HardwareProbeRegistrar {
    const val CHANNEL = "hardware/probes"

    fun register(engine: FlutterEngine, context: Context) {
        val handler = HardwareProbeHandler(context.applicationContext)
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "probeAll") {
                    try {
                        result.success(handler.probeAll())
                    } catch (t: Throwable) {
                        result.error("PROBE_FAILED", t.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
