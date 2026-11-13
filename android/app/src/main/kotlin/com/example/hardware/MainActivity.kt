package com.example.hardware

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DeviceInfoRegistrar.register(flutterEngine)
        TickerRegistrar.register(flutterEngine)
        NativeViewRegistrar.register(flutterEngine)
    }
}
