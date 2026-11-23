package com.example.hardware

import android.os.Build
import io.flutter.embedding.engine.FlutterEngine

/** Implementación nativa de [DeviceInfoApi] (Pigeon). */
class DeviceInfoApiImpl : DeviceInfoApi {
    override fun getDeviceInfo(): DeviceInfoDto = DeviceInfoDto(
        model = Build.MODEL.orEmpty().ifEmpty { "unknown" },
        osVersion = "Android ${Build.VERSION.RELEASE.orEmpty()}".trim(),
        manufacturer = Build.MANUFACTURER.orEmpty().ifEmpty { "unknown" },
    )
}

object DeviceInfoRegistrar {
    fun register(engine: FlutterEngine) {
        DeviceInfoApi.setUp(engine.dartExecutor.binaryMessenger, DeviceInfoApiImpl())
    }
}
