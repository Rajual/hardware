package com.example.hardware

import android.content.Context
import com.example.hardware.probes.AccelerometerProbe
import com.example.hardware.probes.AudioProbe
import com.example.hardware.probes.BarometerProbe
import com.example.hardware.probes.BatteryProbe
import com.example.hardware.probes.BiometricsProbe
import com.example.hardware.probes.BleProbe
import com.example.hardware.probes.CameraProbe
import com.example.hardware.probes.ConnectivityProbe
import com.example.hardware.probes.FfiProbe
import com.example.hardware.probes.GpsProbe
import com.example.hardware.probes.GyroscopeProbe
import com.example.hardware.probes.HapticsProbe
import com.example.hardware.probes.InputPeripheralsProbe
import com.example.hardware.probes.LightSensorProbe
import com.example.hardware.probes.MagnetometerProbe
import com.example.hardware.probes.MultiTouchProbe
import com.example.hardware.probes.NfcProbe
import com.example.hardware.probes.PlatformChannelsProbe
import com.example.hardware.probes.PlatformViewsProbe
import com.example.hardware.probes.ProximityProbe
import com.example.hardware.probes.StorageProbe
import com.example.hardware.probes.TemperatureProbe
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Coordinador de sondas nativas de hardware (`hardware/probes`) en Android.
 * Delega cada comprobación física a su sonda modular dentro del feature.
 */
object HardwareProbeRegistrar {
    const val CHANNEL = "hardware/probes"

    fun register(engine: FlutterEngine, context: Context) {
        val appContext = context.applicationContext
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "probeAll") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    result.success(
                        mapOf(
                            "biometrics" to BiometricsProbe.probe(appContext),
                            "accelerometer" to AccelerometerProbe.probe(appContext),
                            "gps" to GpsProbe.probe(appContext),
                            "camera" to CameraProbe.probe(appContext),
                            "gyroscope" to GyroscopeProbe.probe(appContext),
                            "magnetometer" to MagnetometerProbe.probe(appContext),
                            "barometer" to BarometerProbe.probe(appContext),
                            "connectivity" to ConnectivityProbe.probe(appContext),
                            "ble" to BleProbe.probe(appContext),
                            "nfc" to NfcProbe.probe(appContext),
                            "audio" to AudioProbe.probe(appContext),
                            "haptics" to HapticsProbe.probe(appContext),
                            "lightSensor" to LightSensorProbe.probe(appContext),
                            "proximity" to ProximityProbe.probe(appContext),
                            "multiTouch" to MultiTouchProbe.probe(appContext),
                            "battery" to BatteryProbe.probe(appContext),
                            "storage" to StorageProbe.probe(appContext),
                            "inputPeripherals" to InputPeripheralsProbe.probe(),
                            "platformChannels" to PlatformChannelsProbe.probe(),
                            "ffi" to FfiProbe.probe(),
                            "platformViews" to PlatformViewsProbe.probe(),
                            "temperature" to TemperatureProbe.probe(appContext),
                        ),
                    )
                } catch (t: Throwable) {
                    result.error("PROBE_FAILED", t.message, null)
                }
            }
    }
}
