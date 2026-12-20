package com.example.pamg_lab

import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val handler = Handler(Looper.getMainLooper())
    private lateinit var manager: SensorManager
    private var listener: SensorEventListener? = null
    private var pending: MethodChannel.Result? = null
    private var timeout: Runnable? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        manager = getSystemService(SENSOR_SERVICE) as SensorManager

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "geograv/gravity"
        ).setMethodCallHandler { call, result ->
            if (call.method == "sample") {
                readSample(result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun readSample(result: MethodChannel.Result) {

        if (pending != null) {
            result.error("BUSY", "Trwa odczyt czujnika", null)
            return
        }

        val sensor = manager.getDefaultSensor(Sensor.TYPE_GRAVITY)
            ?: manager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

        if (sensor == null) {
            result.error("NO_SENSOR", "Brak czujnika", null)
            return
        }

        pending = result

        val source = if (sensor.type == Sensor.TYPE_GRAVITY)
            "gravity" else "accelerometer_stationary"

        val sensorListener = object : SensorEventListener {

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

            override fun onSensorChanged(event: SensorEvent) {
                if (listener !== this) return

                val reply = pending ?: return

                val data = mapOf(
                    "x" to event.values[0].toDouble(),
                    "y" to event.values[1].toDouble(),
                    "z" to event.values[2].toDouble(),
                    "source" to source
                )

                clearSample()
                reply.success(data)
            }
        }

        listener = sensorListener

        if (!manager.registerListener(
                sensorListener,
                sensor,
                SensorManager.SENSOR_DELAY_GAME,
                handler
            )) {
            clearSample()
            result.error("REGISTER", "Błąd uruchomienia czujnika", null)
            return
        }

        val job = Runnable {
            val reply = pending
            clearSample()
            reply?.error("TIMEOUT", "Brak odczytu czujnika", null)
        }

        timeout = job
        handler.postDelayed(job, 3000)
    }

    private fun clearSample() {
        listener?.let { manager.unregisterListener(it) }
        timeout?.let { handler.removeCallbacks(it) }

        listener = null
        pending = null
        timeout = null
    }

    override fun onPause() {
        val reply = pending

        if (reply != null) {
            clearSample()
            reply.error("PAUSED", "Aplikację wstrzymano", null)
        }

        super.onPause()
    }
}