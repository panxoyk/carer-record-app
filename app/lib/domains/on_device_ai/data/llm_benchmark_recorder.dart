import 'package:flutter/services.dart';

import '../domain/synthesis_provider.dart';
import 'llm_model_manifest.dart';

const bool llmBenchmarkRecordingEnabled = bool.fromEnvironment(
  'CRA_LLM_BENCHMARK',
  defaultValue: false,
);

/// Records benchmark metadata and device samples through Android's private
/// app-data directory. The feature is opt-in at build time and stores no text.
abstract interface class LlmBenchmarkRecorder {
  Future<String?> begin({
    required LlmModelManifest manifest,
    required SynthesisPurpose purpose,
    required String promptVersion,
    required int inputCharacters,
  });

  Future<String?> beginModelOperation({
    required LlmModelManifest manifest,
    required String operation,
  });

  Future<void> finish({
    required String? runId,
    required Map<String, Object?> metrics,
  });
}

class AndroidLlmBenchmarkRecorder implements LlmBenchmarkRecorder {
  AndroidLlmBenchmarkRecorder({
    this.enabled = llmBenchmarkRecordingEnabled,
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'io.carerrecord.app/llm_benchmark';

  final bool enabled;
  final MethodChannel _channel;

  @override
  Future<String?> begin({
    required LlmModelManifest manifest,
    required SynthesisPurpose purpose,
    required String promptVersion,
    required int inputCharacters,
  }) async {
    if (!enabled) return null;
    return _startRun({
      ..._modelMetadata(manifest),
      'purpose': purpose.name,
      'prompt_version': promptVersion,
      'input_characters': inputCharacters,
    });
  }

  @override
  Future<String?> beginModelOperation({
    required LlmModelManifest manifest,
    required String operation,
  }) async {
    if (!enabled) return null;
    return _startRun({
      ..._modelMetadata(manifest),
      'operation_type': operation,
    });
  }

  Map<String, Object?> _modelMetadata(LlmModelManifest manifest) => {
    'model_id': manifest.id,
    'model_file': manifest.file,
    'model_sha256': manifest.sha256,
    'runtime': manifest.runtime,
    'runtime_version': manifest.runtimeVersion,
    'context_size': manifest.contextSize,
    'threads': manifest.threads,
    'max_output_tokens': manifest.maxTokens,
  };

  Future<String?> _startRun(Map<String, Object?> metadata) async {
    try {
      final runId = await _channel.invokeMethod<String>('startRun', {
        'metadata': metadata,
      });
      if (runId == null || runId.isEmpty) {
        throw const SynthesisException(
          SynthesisErrorCode.internal,
          detail: 'benchmark_recording_start_failed',
        );
      }
      return runId;
    } on PlatformException {
      throw const SynthesisException(
        SynthesisErrorCode.internal,
        detail: 'benchmark_recording_start_failed',
      );
    } on MissingPluginException {
      throw const SynthesisException(
        SynthesisErrorCode.internal,
        detail: 'benchmark_recording_unavailable',
      );
    }
  }

  @override
  Future<void> finish({
    required String? runId,
    required Map<String, Object?> metrics,
  }) async {
    if (!enabled || runId == null) return;
    try {
      final saved = await _channel.invokeMethod<bool>('finishRun', {
        'run_id': runId,
        'metrics': metrics,
      });
      if (saved != true) {
        throw const SynthesisException(
          SynthesisErrorCode.internal,
          detail: 'benchmark_recording_finish_failed',
        );
      }
    } on PlatformException {
      throw const SynthesisException(
        SynthesisErrorCode.internal,
        detail: 'benchmark_recording_finish_failed',
      );
    } on MissingPluginException {
      throw const SynthesisException(
        SynthesisErrorCode.internal,
        detail: 'benchmark_recording_unavailable',
      );
    }
  }
}
