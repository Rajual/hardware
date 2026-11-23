package com.example.hardware

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

/** Canal de eventos `hardware/light` respaldado por [Sensor.TYPE_LIGHT] (Req. 7.6). */
class LightSensorStreamHandler(context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private val lightSensor: Sensor? = sensorManager?.getDefaultSensor(Sensor.TYPE_LIGHT)
    private var sink: EventChannel.EventSink? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        val eventSink = events ?: return
        val manager = sensorManager
        val sensor = lightSensor
        if (manager == null || sensor == null) {
            eventSink.error(
                "NO_HARDWARE",
                "Este dispositivo no cuenta con sensor de luz ambiental.",
                null,
            )
            return
        }
        sink = eventSink
        val registered = manager.registerListener(
            this,
            sensor,
            SensorManager.SENSOR_DELAY_UI,
        )
        if (!registered) {
            sink = null
            eventSink.error(
                "SENSOR_UNAVAILABLE",
                "No se pudo activar el sensor de luz ambiental.",
                null,
            )
        }
    }

    override fun onCancel(arguments: Any?) {
        sensorManager?.unregisterListener(this)
        sink = null
    }

    override fun onSensorChanged(event: SensorEvent?) {
        val values = event?.values ?: return
        if (values.isNotEmpty()) {
            sink?.success(values[0].toDouble())
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
}

object LightSensorRegistrar {
    const val CHANNEL = "hardware/light"

    fun register(engine: FlutterEngine, context: Context) {
        EventChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setStreamHandler(LightSensorStreamHandler(context.applicationContext))
    }
}
