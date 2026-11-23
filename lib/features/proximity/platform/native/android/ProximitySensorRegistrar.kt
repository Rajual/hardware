package com.example.hardware

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/**
 * Canal de eventos `hardware/proximity` respaldado por [Sensor.TYPE_PROXIMITY]
 * y enriquecido con fusión en tiempo real de oclusión óptica ([Sensor.TYPE_LIGHT])
 * e inclinación hacia la oreja ([Sensor.TYPE_ACCELEROMETER]).
 *
 * En dispositivos con sensor de proximidad virtual como Samsung ProToS
 * (`Ear Hover Proximity Sensor`), el driver de proximidad solo conmuta al
 * detectar simultáneamente el gesto de llamada (inclinación vertical) y
 * cobertura superior. La fusión con la caída brusca de iluminancia (`TYPE_LIGHT`)
 * permite detectar el acercamiento de la mano de forma continua (0% a 100%)
 * incluso cuando el teléfono está horizontal sobre una mesa.
 */
class ProximitySensorStreamHandler(context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private val proximitySensor: Sensor? = sensorManager?.getDefaultSensor(Sensor.TYPE_PROXIMITY)
    private val lightSensor: Sensor? = sensorManager?.getDefaultSensor(Sensor.TYPE_LIGHT)
    private val accelerometerSensor: Sensor? = sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

    private var sink: EventChannel.EventSink? = null

    private var rawDistanceCm: Double = 5.0
    private var maxRangeCm: Double = 5.0
    private var rawNear: Boolean = false

    private var currentLux: Double? = null
    private var baselineLux: Double? = null
    private var occlusionFraction: Double = 0.0
    private var opticalNear: Boolean = false

    private var tiltDegrees: Double? = null
    private var lastAccelEmitMs: Long = 0L

    private val isVirtualSensor: Boolean by lazy {
        val name = proximitySensor?.name.orEmpty()
        name.contains("ProToS", ignoreCase = true) ||
            name.contains("Hover", ignoreCase = true) ||
            name.contains("Virtual", ignoreCase = true)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        val eventSink = events ?: return
        val manager = sensorManager
        val prox = proximitySensor
        if (manager == null || prox == null) {
            eventSink.error(
                "NO_HARDWARE",
                "Este dispositivo no cuenta con sensor de proximidad.",
                null,
            )
            return
        }

        maxRangeCm = if (prox.maximumRange > 0f) prox.maximumRange.toDouble() else 5.0
        rawDistanceCm = maxRangeCm
        rawNear = false
        currentLux = null
        baselineLux = null
        occlusionFraction = 0.0
        opticalNear = false
        tiltDegrees = null
        lastAccelEmitMs = 0L
        sink = eventSink

        val registered = manager.registerListener(
            this,
            prox,
            SensorManager.SENSOR_DELAY_UI,
        )
        if (!registered) {
            sink = null
            eventSink.error(
                "SENSOR_UNAVAILABLE",
                "No se pudo activar el sensor de proximidad.",
                null,
            )
            return
        }

        lightSensor?.let {
            manager.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
        }
        accelerometerSensor?.let {
            manager.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
        }

        // Emite el estado inicial inmediatamente para no dejar la vista esperando.
        emitSnapshot()
    }

    override fun onCancel(arguments: Any?) {
        sensorManager?.unregisterListener(this)
        sink = null
    }

    override fun onSensorChanged(event: SensorEvent?) {
        val ev = event ?: return
        val values = ev.values ?: return
        if (values.isEmpty()) return

        when (ev.sensor.type) {
            Sensor.TYPE_PROXIMITY -> {
                rawDistanceCm = values[0].toDouble().coerceIn(0.0, maxRangeCm)
                rawNear = rawDistanceCm < maxRangeCm
                emitSnapshot()
            }
            Sensor.TYPE_LIGHT -> {
                val lux = max(0.0, values[0].toDouble())
                currentLux = lux
                val base = baselineLux
                if (base == null || lux > base) {
                    baselineLux = max(lux, 10.0)
                } else if (!opticalNear && lux > 15.0) {
                    // Ajuste suave a cambios lentos de iluminación en la habitación.
                    baselineLux = (base * 0.96) + (lux * 0.04)
                }
                recomputeOpticalOcclusion()
                emitSnapshot()
            }
            Sensor.TYPE_ACCELEROMETER -> {
                if (values.size >= 3) {
                    val ax = values[0].toDouble()
                    val ay = values[1].toDouble()
                    val az = values[2].toDouble()
                    val planar = sqrt(ax * ax + ay * ay)
                    val angle = Math.toDegrees(atan2(planar, abs(az))).coerceIn(0.0, 90.0)
                    tiltDegrees = angle
                    val now = System.currentTimeMillis()
                    if (now - lastAccelEmitMs >= 100L) {
                        lastAccelEmitMs = now
                        emitSnapshot()
                    }
                }
            }
        }
    }

    private fun recomputeOpticalOcclusion() {
        val lux = currentLux ?: return
        val base = baselineLux ?: return
        if (base < 5.0) {
            occlusionFraction = if (lux < 1.0) 0.7 else 0.0
            opticalNear = lux < 1.0
            return
        }
        val drop = ((base - lux) / base).coerceIn(0.0, 1.0)
        occlusionFraction = drop
        // Histéresis para evitar parpadeos en el umbral:
        // entra en Cerca con >= 62% de sombra (o <= 5 lx si la base era >= 15 lx),
        // sale de Cerca cuando la sombra baja de 48%.
        opticalNear = if (opticalNear) {
            drop >= 0.48 || (base >= 15.0 && lux <= 8.0)
        } else {
            drop >= 0.62 || (base >= 15.0 && lux <= 5.0)
        }
    }

    private fun emitSnapshot() {
        val currentSink = sink ?: return
        val near = rawNear || opticalNear
        val proximityFraction = when {
            rawNear -> 1.0
            opticalNear -> max(0.75, occlusionFraction)
            else -> min(0.95, occlusionFraction)
        }
        val effectiveDistance = if (rawNear) {
            0.0
        } else {
            (maxRangeCm * (1.0 - proximityFraction)).coerceIn(0.0, maxRangeCm)
        }

        currentSink.success(
            mapOf(
                "near" to near,
                "rawNear" to rawNear,
                "opticalNear" to opticalNear,
                "distanceCm" to effectiveDistance,
                "maxRangeCm" to maxRangeCm,
                "proximityFraction" to proximityFraction,
                "lux" to currentLux,
                "baselineLux" to baselineLux,
                "occlusionFraction" to occlusionFraction,
                "tiltDegrees" to tiltDegrees,
                "isVirtual" to isVirtualSensor,
                "sensorName" to (proximitySensor?.name ?: "Sensor de proximidad"),
            ),
        )
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
}

object ProximitySensorRegistrar {
    const val CHANNEL = "hardware/proximity"

    fun register(engine: FlutterEngine, context: Context) {
        EventChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setStreamHandler(ProximitySensorStreamHandler(context.applicationContext))
    }
}
