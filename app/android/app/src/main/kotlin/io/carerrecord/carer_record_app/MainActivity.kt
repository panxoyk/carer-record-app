package io.carerrecord.carer_record_app

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// local_auth necesita una FragmentActivity para el diálogo biométrico.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val recorder = LlmBenchmarkRecorder(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LLM_BENCHMARK_CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "startRun" -> {
                            val metadata = call.argument<Map<*, *>>("metadata")
                            if (metadata == null) {
                                result.error("invalid_arguments", "metadata is required", null)
                            } else {
                                result.success(recorder.startRun(metadata))
                            }
                        }

                        "finishRun" -> {
                            val runId = call.argument<String>("run_id")
                            val metrics = call.argument<Map<*, *>>("metrics")
                            if (runId == null || metrics == null) {
                                result.error("invalid_arguments", "run_id and metrics are required", null)
                            } else {
                                result.success(recorder.finishRun(runId, metrics))
                            }
                        }

                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    result.error("benchmark_recording_failed", "Benchmark record unavailable", null)
                }
            }
    }

    companion object {
        private const val LLM_BENCHMARK_CHANNEL = "io.carerrecord.app/llm_benchmark"
    }
}
