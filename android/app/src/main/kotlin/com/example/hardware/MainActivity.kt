package com.example.hardware

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DeviceInfoRegistrar.register(flutterEngine)
        TickerRegistrar.register(flutterEngine)
        NativeViewRegistrar.register(flutterEngine)
        HardwareProbeRegistrar.register(flutterEngine, applicationContext)
        LightSensorRegistrar.register(flutterEngine, applicationContext)
        ProximitySensorRegistrar.register(flutterEngine, applicationContext)
    }
}
