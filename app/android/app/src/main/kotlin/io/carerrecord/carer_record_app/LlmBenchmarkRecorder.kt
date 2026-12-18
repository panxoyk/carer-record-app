package io.carerrecord.carer_record_app

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ApplicationInfo
import android.os.BatteryManager
import android.os.Build
import android.os.Debug
import android.os.PowerManager
import android.os.Process
import android.os.SystemClock
import org.json.JSONObject
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.UUID
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors
import java.util.concurrent.ScheduledFuture
import java.util.concurrent.TimeUnit

/** Samples Android process/device metrics during one local model operation. */
class LlmBenchmarkRecorder(context: Context) {
    private val appContext = context.applicationContext
    private val sessions = ConcurrentHashMap<String, RunSession>()
    private val sampler = Executors.newSingleThreadScheduledExecutor { task ->
        Thread(task, "llm-benchmark-sampler").apply { isDaemon = true }
    }
    private val fileLock = Any()

    fun startRun(rawMetadata: Map<*, *>): String {
        if ((appContext.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) == 0) {
            throw IllegalStateException("Benchmark logging is limited to debug builds")
        }
        if (!Build.MODEL.matches(Regex("SM[-_]S721[A-Z0-9]*"))) {
            throw IllegalStateException("Benchmark logging requires a Galaxy S24 FE")
        }
        val runId = UUID.randomUUID().toString()
        val session = RunSession(
            id = runId,
            startedAt = utcNow(),
            startedElapsedMs = SystemClock.elapsedRealtime(),
            metadata = filteredObject(rawMetadata, METADATA_KEYS),
        )
        sessions[runId] = session
        try {
            appendEvent(
                JSONObject()
                    .put("schema_version", 1)
                    .put("event", "run_start")
                    .put("run_id", runId)
                    .put("started_at_utc", session.startedAt)
                    .put("device", deviceInfo())
                    .put("metadata", session.metadata),
            )
            sample(session)
            session.sampling = sampler.scheduleAtFixedRate(
                {
                    synchronized(session) {
                        try {
                            sample(session)
                        } catch (_: Exception) {
                            session.sampleErrors += 1
                        }
                    }
                },
                SAMPLE_INTERVAL_MS,
                SAMPLE_INTERVAL_MS,
                TimeUnit.MILLISECONDS,
            )
        } catch (error: Exception) {
            sessions.remove(runId)
            throw error
        }
        return runId
    }

    fun finishRun(runId: String, rawMetrics: Map<*, *>): Boolean {
        val session = sessions.remove(runId) ?: return false
        session.sampling?.cancel(false)
        synchronized(session) {
            try {
                sample(session)
            } catch (_: Exception) {
                session.sampleErrors += 1
            }
            val energy = energyMeasurement(session)
            val metrics = filteredObject(rawMetrics, METRIC_KEYS)
                .put("energy_consumed_mwh", nullableDouble(energy.valueMwh))
                .put("energy_measurement", energy.source)
            appendEvent(
                JSONObject()
                    .put("schema_version", 1)
                    .put("event", "run_end")
                    .put("run_id", session.id)
                    .put("ended_at_utc", utcNow())
                    .put("metrics", metrics)
                    .put("samples_written", session.samplesWritten)
                    .put("sample_errors", session.sampleErrors),
            )
        }
        return true
    }

    private fun sample(session: RunSession) {
        val elapsedMs = SystemClock.elapsedRealtime()
        val cpuTimeMs = Process.getElapsedCpuTime()
        val previousElapsed = session.previousElapsedMs
        val previousCpu = session.previousCpuMs
        val wallDelta = previousElapsed?.let { elapsedMs - it }
        val cpuDelta = previousCpu?.let { cpuTimeMs - it }
        val cpuPercent = if (wallDelta != null && wallDelta > 0 && cpuDelta != null) {
            cpuDelta.toDouble() / wallDelta.toDouble() * 100.0
        } else {
            null
        }
        session.previousElapsedMs = elapsedMs
        session.previousCpuMs = cpuTimeMs

        val memoryInfo = ActivityManager.MemoryInfo()
        val activityManager = appContext.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
        activityManager?.getMemoryInfo(memoryInfo)
        val battery = batterySnapshot()
        updateBatteryEnergy(session, elapsedMs, battery)
        val temperatures = thermalZoneTemperatures()
        val socTemperature = temperaturesFor(temperatures, "soc_cpu")
        val gpuTemperature = temperaturesFor(temperatures, "gpu")
        val npuTemperature = temperaturesFor(temperatures, "npu")
        val gpuUtilization = acceleratorUtilization(session, "gpu")
        val npuUtilization = acceleratorUtilization(session, "npu")
        val energyCounterDeltaNwh = if (
            session.firstEnergyCounterNwh != null && session.lastEnergyCounterNwh != null
        ) {
            (session.firstEnergyCounterNwh!! - session.lastEnergyCounterNwh!!)
                .takeIf { it > 0L }
        } else {
            null
        }
        val sample = JSONObject()
            .put("elapsed_ms", elapsedMs - session.startedElapsedMs)
            .put("process_pss_kb", Debug.getPss())
            .put("device_available_ram_kb", nullableLong(activityManager?.let { memoryInfo.availMem / 1024L }))
            .put("device_total_ram_kb", nullableLong(activityManager?.let { memoryInfo.totalMem / 1024L }))
            .put("process_cpu_time_ms", cpuTimeMs)
            .put("process_cpu_percent_one_core", nullableDouble(cpuPercent))
            .put("battery_temperature_c", nullableDouble(battery.temperatureC))
            .put("battery_current_ua", nullableLong(battery.currentUa))
            .put("battery_voltage_v", nullableDouble(battery.voltageV))
            .put("battery_energy_counter_nwh", nullableLong(battery.energyCounterNwh))
            .put("battery_energy_counter_delta_nwh", nullableLong(energyCounterDeltaNwh))
            .put("battery_current_integration_mwh", session.integratedBatteryEnergyMwh)
            .put("battery_level_percent", battery.levelPercent ?: JSONObject.NULL)
            .put("charging", battery.charging ?: JSONObject.NULL)
            .put("soc_cpu_temperature_c", nullableDouble(socTemperature?.temperatureC))
            .put("soc_cpu_temperature_sensor", socTemperature?.sensor ?: JSONObject.NULL)
            .put("soc_cpu_temperature_status", availability(socTemperature))
            .put("gpu_utilization_percent", nullableDouble(gpuUtilization?.percent))
            .put("gpu_utilization_source", gpuUtilization?.source ?: JSONObject.NULL)
            .put("gpu_utilization_status", availability(gpuUtilization))
            .put("gpu_temperature_c", nullableDouble(gpuTemperature?.temperatureC))
            .put("gpu_temperature_sensor", gpuTemperature?.sensor ?: JSONObject.NULL)
            .put("gpu_temperature_status", availability(gpuTemperature))
            .put("npu_utilization_percent", nullableDouble(npuUtilization?.percent))
            .put("npu_utilization_source", npuUtilization?.source ?: JSONObject.NULL)
            .put("npu_utilization_status", availability(npuUtilization))
            .put("npu_temperature_c", nullableDouble(npuTemperature?.temperatureC))
            .put("npu_temperature_sensor", npuTemperature?.sensor ?: JSONObject.NULL)
            .put("npu_temperature_status", availability(npuTemperature))
            .put("thermal_status", thermalStatus())
        appendEvent(
            JSONObject()
                .put("schema_version", 1)
                .put("event", "sample")
                .put("run_id", session.id)
                .put("sample", sample),
        )
        session.samplesWritten += 1
    }

    private fun appendEvent(event: JSONObject) {
        synchronized(fileLock) {
            val directory = File(appContext.filesDir, "llm-benchmark")
            if (!directory.exists() && !directory.mkdirs()) {
                throw IllegalStateException("Benchmark directory unavailable")
            }
            File(directory, "events.jsonl").appendText("$event\n", Charsets.UTF_8)
        }
    }

    @Suppress("DEPRECATION")
    private fun batterySnapshot(): BatterySnapshot {
        val intent: Intent? = appContext.registerReceiver(
            null,
            IntentFilter(Intent.ACTION_BATTERY_CHANGED),
        )
        if (intent == null) return BatterySnapshot(null, null, null, null, null, null)
        val temperature = intent.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
        val level = intent.getIntExtra(BatteryManager.EXTRA_LEVEL, Int.MIN_VALUE)
        val scale = intent.getIntExtra(BatteryManager.EXTRA_SCALE, Int.MIN_VALUE)
        val status = intent.getIntExtra(BatteryManager.EXTRA_STATUS, Int.MIN_VALUE)
        val voltage = intent.getIntExtra(BatteryManager.EXTRA_VOLTAGE, Int.MIN_VALUE)
        return BatterySnapshot(
            temperatureC = if (temperature == Int.MIN_VALUE) null else temperature / 10.0,
            levelPercent = if (level < 0 || scale <= 0) null else level * 100 / scale,
            charging = when (status) {
                BatteryManager.BATTERY_STATUS_CHARGING,
                BatteryManager.BATTERY_STATUS_FULL -> true
                BatteryManager.BATTERY_STATUS_DISCHARGING,
                BatteryManager.BATTERY_STATUS_NOT_CHARGING -> false
                else -> null
            },
            currentUa = batteryProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW),
            voltageV = if (voltage <= 0) null else voltage / 1000.0,
            energyCounterNwh = batteryProperty(BatteryManager.BATTERY_PROPERTY_ENERGY_COUNTER)
                ?.takeIf { it >= 0L },
        )
    }

    private fun batteryProperty(property: Int): Long? = try {
        val value = (appContext.getSystemService(Context.BATTERY_SERVICE) as? BatteryManager)
            ?.getLongProperty(property)
        value?.takeUnless { it == Long.MIN_VALUE }
    } catch (_: Exception) {
        null
    }

    private fun updateBatteryEnergy(session: RunSession, elapsedMs: Long, battery: BatterySnapshot) {
        val current = battery.currentUa
        val voltage = battery.voltageV
        val previousCurrent = session.previousBatteryCurrentUa
        val previousVoltage = session.previousBatteryVoltageV
        val previousElapsed = session.previousBatteryElapsedMs
        if (current != null && current < 0L && voltage != null &&
            previousCurrent != null && previousCurrent < 0L && previousVoltage != null &&
            previousElapsed != null && elapsedMs > previousElapsed
        ) {
            // Android reports negative battery current while discharging. This is
            // an estimate of whole-device battery draw, not app-only energy.
            val averageCurrentA = (kotlin.math.abs(current).toDouble() +
                kotlin.math.abs(previousCurrent).toDouble()) / 2_000_000.0
            val averageVoltageV = (voltage + previousVoltage) / 2.0
            val powerW = averageCurrentA * averageVoltageV
            session.integratedBatteryEnergyMwh += powerW * (elapsedMs - previousElapsed) / 3600.0
        }
        session.previousBatteryCurrentUa = current
        session.previousBatteryVoltageV = voltage
        session.previousBatteryElapsedMs = elapsedMs
        if (session.firstEnergyCounterNwh == null && battery.energyCounterNwh != null) {
            session.firstEnergyCounterNwh = battery.energyCounterNwh
        }
        session.lastEnergyCounterNwh = battery.energyCounterNwh
    }

    private fun energyMeasurement(session: RunSession): EnergyMeasurement {
        val start = session.firstEnergyCounterNwh
        val end = session.lastEnergyCounterNwh
        if (start != null && end != null && start > end) {
            return EnergyMeasurement(
                valueMwh = (start - end).toDouble() / 1_000_000.0,
                source = "battery_energy_counter",
            )
        }
        if (session.integratedBatteryEnergyMwh > 0.0) {
            return EnergyMeasurement(
                valueMwh = session.integratedBatteryEnergyMwh,
                source = "battery_current_integration_estimate",
            )
        }
        return EnergyMeasurement(valueMwh = null, source = "unavailable")
    }

    private fun thermalZoneTemperatures(): List<ThermalReading> {
        val zones = try {
            File("/sys/class/thermal").listFiles().orEmpty()
        } catch (_: Exception) {
            return emptyList()
        }
        return zones.asSequence()
            .filter { it.name.startsWith("thermal_zone") }
            .mapNotNull { zone ->
                try {
                    val sensor = File(zone, "type").readText().trim()
                    val raw = File(zone, "temp").readText().trim().toDoubleOrNull()
                        ?: return@mapNotNull null
                    val temperatureC = if (kotlin.math.abs(raw) > 1000.0) raw / 1000.0 else raw
                    if (sensor.isEmpty() || temperatureC !in -40.0..150.0) null
                    else ThermalReading(sensor, temperatureC)
                } catch (_: Exception) {
                    null
                }
            }
            .toList()
    }

    private fun temperaturesFor(readings: List<ThermalReading>, category: String): ThermalReading? =
        readings.filter { reading ->
            val sensor = reading.sensor.lowercase(Locale.US)
            when (category) {
                "soc_cpu" -> sensor == "ap" || sensor.startsWith("ap-") ||
                    sensor.startsWith("ap_") || sensor.startsWith("ap ") ||
                    sensor.contains("cpu") || sensor.contains("soc") ||
                    sensor.contains("exynos")
                "gpu" -> sensor.contains("gpu") || sensor.contains("mali")
                "npu" -> sensor.contains("npu") || sensor.contains("neural")
                else -> false
            }
        }.maxByOrNull { it.temperatureC }

    private fun acceleratorUtilization(session: RunSession, category: String): AcceleratorReading? {
        if (category == "gpu") {
            val direct = readLong(File("/sys/class/kgsl/kgsl-3d0/gpu_busy_percentage"))
            if (direct != null && direct in 0L..100L) {
                return AcceleratorReading(direct.toDouble(), "kgsl_gpu_busy_percentage")
            }
        }
        val counters = devfreqCounters(category) ?: return null
        val previous = session.previousAcceleratorCounters.put(category, counters)
            ?: return null
        val busyDelta = counters.busyTime - previous.busyTime
        val totalDelta = counters.totalTime - previous.totalTime
        if (busyDelta < 0L || totalDelta <= 0L) return null
        return AcceleratorReading(
            percent = (busyDelta.toDouble() / totalDelta * 100.0).coerceIn(0.0, 100.0),
            source = "devfreq_busy_time/${counters.name}",
        )
    }

    private fun devfreqCounters(category: String): DevfreqCounters? {
        val devices = try {
            File("/sys/class/devfreq").listFiles().orEmpty()
        } catch (_: Exception) {
            return null
        }
        val device = devices.firstOrNull { candidate ->
            val names = listOfNotNull(
                candidate.name,
                readText(File(candidate, "name")),
                readText(File(candidate, "device/name")),
            ).joinToString(" ").lowercase(Locale.US)
            when (category) {
                "gpu" -> names.contains("gpu") || names.contains("mali")
                "npu" -> names.contains("npu") || names.contains("neural")
                else -> false
            }
        } ?: return null
        val busy = readLong(File(device, "busy_time")) ?: return null
        val total = readLong(File(device, "total_time")) ?: return null
        return DevfreqCounters(device.name, busy, total)
    }

    private fun readText(file: File): String? = try {
        file.readText().trim().takeIf { it.isNotEmpty() }
    } catch (_: Exception) {
        null
    }

    private fun readLong(file: File): Long? = readText(file)?.toLongOrNull()

    private fun availability(value: Any?): String =
        if (value == null) "unavailable" else "available"

    private fun thermalStatus(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return "unsupported"
        val powerManager = appContext.getSystemService(Context.POWER_SERVICE) as? PowerManager
            ?: return "unavailable"
        return when (powerManager.currentThermalStatus) {
            PowerManager.THERMAL_STATUS_NONE -> "none"
            PowerManager.THERMAL_STATUS_LIGHT -> "light"
            PowerManager.THERMAL_STATUS_MODERATE -> "moderate"
            PowerManager.THERMAL_STATUS_SEVERE -> "severe"
            PowerManager.THERMAL_STATUS_CRITICAL -> "critical"
            PowerManager.THERMAL_STATUS_EMERGENCY -> "emergency"
            PowerManager.THERMAL_STATUS_SHUTDOWN -> "shutdown"
            else -> "unknown"
        }
    }

    @Suppress("DEPRECATION")
    private fun deviceInfo(): JSONObject {
        val packageInfo = appContext.packageManager.getPackageInfo(appContext.packageName, 0)
        val versionCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageInfo.longVersionCode
        } else {
            packageInfo.versionCode.toLong()
        }
        return JSONObject()
            .put("manufacturer", Build.MANUFACTURER)
            .put("model", Build.MODEL)
            .put("device", Build.DEVICE)
            .put("android_release", Build.VERSION.RELEASE)
            .put("android_security_patch", Build.VERSION.SECURITY_PATCH)
            .put("build_display", Build.DISPLAY)
            .put("api_level", Build.VERSION.SDK_INT)
            .put("app_version", packageInfo.versionName ?: "unknown")
            .put("app_version_code", versionCode)
            .put(
                "app_debuggable",
                (appContext.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0,
            )
    }

    private fun filteredObject(values: Map<*, *>, allowedKeys: Set<String>): JSONObject {
        val result = JSONObject()
        values.forEach { (key, value) ->
            if (key is String && key in allowedKeys && isJsonPrimitive(value)) {
                result.put(key, value ?: JSONObject.NULL)
            }
        }
        return result
    }

    private fun isJsonPrimitive(value: Any?) =
        value == null || value is String || value is Number || value is Boolean

    private fun nullableLong(value: Long?) = value ?: JSONObject.NULL

    private fun nullableDouble(value: Double?) = value ?: JSONObject.NULL

    private fun utcNow(): String = SimpleDateFormat(
        "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'",
        Locale.US,
    ).apply { timeZone = TimeZone.getTimeZone("UTC") }.format(Date())

    private data class BatterySnapshot(
        val temperatureC: Double?,
        val levelPercent: Int?,
        val charging: Boolean?,
        val currentUa: Long?,
        val voltageV: Double?,
        val energyCounterNwh: Long?,
    )

    private data class ThermalReading(val sensor: String, val temperatureC: Double)

    private data class AcceleratorReading(val percent: Double, val source: String)

    private data class DevfreqCounters(val name: String, val busyTime: Long, val totalTime: Long)

    private data class EnergyMeasurement(val valueMwh: Double?, val source: String)

    private class RunSession(
        val id: String,
        val startedAt: String,
        val startedElapsedMs: Long,
        val metadata: JSONObject,
        @Volatile var samplesWritten: Int = 0,
        @Volatile var sampleErrors: Int = 0,
        @Volatile var previousElapsedMs: Long? = null,
        @Volatile var previousCpuMs: Long? = null,
        @Volatile var previousBatteryCurrentUa: Long? = null,
        @Volatile var previousBatteryVoltageV: Double? = null,
        @Volatile var previousBatteryElapsedMs: Long? = null,
        @Volatile var firstEnergyCounterNwh: Long? = null,
        @Volatile var lastEnergyCounterNwh: Long? = null,
        @Volatile var integratedBatteryEnergyMwh: Double = 0.0,
        @Volatile var sampling: ScheduledFuture<*>? = null,
    ) {
        val previousAcceleratorCounters = mutableMapOf<String, DevfreqCounters>()
    }

    companion object {
        private const val SAMPLE_INTERVAL_MS = 1_000L
        private val METADATA_KEYS = setOf(
            "model_id",
            "model_file",
            "model_sha256",
            "runtime",
            "runtime_version",
            "context_size",
            "threads",
            "max_output_tokens",
            "operation_type",
            "purpose",
            "prompt_version",
            "input_characters",
        )
        private val METRIC_KEYS = setOf(
            "outcome",
            "error_code",
            "duration_ms",
            "prompt_tokens",
            "output_characters",
            "output_tokens",
            "ttft_ms",
            "ttft_source",
            "generation_duration_ms",
            "generation_duration_source",
            "tokens_per_second",
            "download_duration_ms",
            "verification_duration_ms",
            "install_duration_ms",
            "download_bytes",
            "load_duration_ms",
        )
    }
}
