package com.example.hardware

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * [FEATURE: biometrics]
 * `local_auth` exige extender [FlutterFragmentActivity] (en lugar de `FlutterActivity`)
 * para que `BiometricPrompt` funcione correctamente en Android.
 */
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // [FEATURE: platform_channels] MethodChannel tipado (Pigeon) + EventChannel ticker
        DeviceInfoRegistrar.register(flutterEngine)
        TickerRegistrar.register(flutterEngine)

        // [FEATURE: platform_views] Vista nativa AndroidView (TextView coloreado)
        NativeViewRegistrar.register(flutterEngine)

        // [CORE] Sonda de disponibilidad física de los 21 subsistemas de hardware
        HardwareProbeRegistrar.register(flutterEngine, applicationContext)

        // [FEATURE: light_sensor] EventChannel `hardware/light` (Sensor.TYPE_LIGHT)
        LightSensorRegistrar.register(flutterEngine, applicationContext)

        // [FEATURE: proximity] EventChannel `hardware/proximity` (TYPE_PROXIMITY + fusión óptica)
        ProximitySensorRegistrar.register(flutterEngine, applicationContext)

        // [FEATURE: temperature] MethodChannel `hardware/temperature` (térmico + batería)
        TemperatureRegistrar.register(flutterEngine, applicationContext)
    }
}
