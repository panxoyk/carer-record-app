import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:llamadart/llamadart.dart' as llama;

import '../domain/synthesis_provider.dart';
import 'llm_benchmark_recorder.dart';
import 'llm_model_installer.dart';
import 'llm_model_manifest.dart';
import 'period_summary_generation_policy.dart';
import 'synthesis_prompts.dart';

/// Opt-in build flag that asks hybrid reasoning models to emit their internal
/// monologue so it can be observed on screen during exploratory benchmarks.
///
/// It is disabled by default: production keeps `enableThinking` off because a
/// reasoning model can spend the whole token budget on the monologue and return
/// an empty answer (see [_synthesize]). The captured reasoning is a technical
/// observation; it is never persisted with the note nor treated as clinical
/// content.
const bool llmReasoningEnabled = bool.fromEnvironment(
  'CRA_LLM_REASONING',
  defaultValue: false,
);

/// Opt-in build flag that turns on the runtime's debug logging (template
/// result and parsed completion sizes) to diagnose why captured reasoning
/// arrives empty during exploratory benchmarks.
///
/// The logs contain prompt text, so this flag is only for diagnostic builds
/// with synthetic data; production never enables it.
const bool llmDebugLoggingEnabled = bool.fromEnvironment(
  'CRA_LLM_DEBUG_LOGGING',
  defaultValue: false,
);

/// Local text assistance backed by a GGUF model through `llamadart`.
///
/// This adapter is the only place that knows the runtime exists. The domain
/// depends on [SynthesisProvider], so swapping this class for
/// `FakeSynthesisProvider` changes nothing in the use cases or their tests.
///
/// Generation runs entirely on the device: the model file is read from
/// application support and no request ever leaves the phone (ADR-017).
class LlamaGgufSynthesisProvider implements SynthesisProvider {
  LlamaGgufSynthesisProvider({
    required this.manifest,
    required this.modelDirectory,
    this.verifyDigestOnLoad = true,
    LlmBenchmarkRecorder? benchmarkRecorder,
  }) : benchmarkRecorder = benchmarkRecorder ?? AndroidLlmBenchmarkRecorder();

  final LlmModelManifest manifest;
  final Directory modelDirectory;
  final LlmBenchmarkRecorder benchmarkRecorder;

  /// Whether the runtime re-hashes the weights before loading them.
  ///
  /// Hashing a 1 GB GGUF costs tens of seconds on a mid-range device, so the
  /// digest is only recomputed when the weights were not verified yet. The
  /// installer already verifies the download, and the capability repository
  /// records that verification next to the file.
  final bool verifyDigestOnLoad;

  llama.LlamaEngine? _engine;
  bool _loading = false;

  String get filePath =>
      '${modelDirectory.path}${Platform.pathSeparator}${manifest.fileName}';

  @override
  bool get isAvailable => _engine != null;

  @override
  String get modelVersion => manifest.id;

  /// Loads the GGUF weights. Returns false when the model is missing so the
  /// caller can publish without assistance; it never falls back to a service.
  Future<bool> load({Duration timeout = const Duration(minutes: 3)}) async {
    if (_engine != null) return true;
    if (_loading || !manifest.isUsable) return false;
    _loading = true;
    String? runId;
    final loadTimer = Stopwatch();
    var outcome = 'error';
    try {
      if (!File(filePath).existsSync()) return false;
      runId = await benchmarkRecorder.beginModelOperation(
        manifest: manifest,
        operation: 'load',
      );
      if (llmDebugLoggingEnabled) {
        // Diagnostic builds only: the runtime logs the rendered prompt and
        // parsed completion sizes, which is how the empty-reasoning pilot
        // finding gets traced. Production keeps logging off.
        await llama.LlamaLogging.configure(level: llama.LlamaLogLevel.debug);
      }
      loadTimer.start();
      final engine = llama.LlamaEngine(llama.LlamaBackend());
      await engine
          .setModel(
            llama.LlamaModel(llama.ModelSource.path(filePath)),
            params: llama.ModelParams(
              contextSize: manifest.contextSize,
              numberOfThreads: manifest.threads,
            ),
            // The weights were verified by the installer; repeating the digest
            // here keeps the runtime honest about the bytes it loads. The
            // digest is recomputed only when it was not verified before.
            download: verifyDigestOnLoad
                ? llama.ModelLoadOptions(sha256: manifest.sha256)
                : llama.ModelLoadOptions.defaults,
          )
          .timeout(timeout);
      loadTimer.stop();
      _engine = engine;
      outcome = 'success';
      return true;
    } catch (_) {
      if (loadTimer.isRunning) loadTimer.stop();
      _engine = null;
      return false;
    } finally {
      _loading = false;
      if (runId != null) {
        await benchmarkRecorder.finish(
          runId: runId,
          metrics: {
            'outcome': outcome,
            'load_duration_ms': loadTimer.elapsedMilliseconds,
          },
        );
      }
    }
  }

  /// Explicit download with progress, used on first run. The bytes are model
  /// weights only: no clinical content participates.
  Future<bool> install({
    void Function(LlmDownloadProgress)? onProgress,
    HttpClient? client,
  }) async {
    const installer = LlmModelInstaller();
    try {
      await installer.install(
        manifest,
        modelDirectory,
        onProgress: onProgress,
        client: client,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<SynthesisResult> synthesize(
    SynthesisRequest request, {
    bool Function()? isCancelled,
  }) async {
    final runId = await benchmarkRecorder.begin(
      manifest: manifest,
      purpose: request.purpose,
      promptVersion: request.promptVersion,
      inputCharacters: request.text.runes.length,
    );
    final stopwatch = Stopwatch()..start();
    var deadlineExpired = false;
    var outcome = 'error';
    String? errorCode;
    int? promptTokens;
    int? outputCharacters;
    var generationMetrics = <String, Object?>{};
    try {
      final result =
          await _synthesize(
            request,
            isCancelled: isCancelled,
            isDeadlineExpired: () => deadlineExpired,
            onPromptTokens: (value) => promptTokens = value,
            onGenerationMetrics: (value) {
              final runtimePromptTokens = value['prompt_tokens'];
              if (runtimePromptTokens is int) {
                promptTokens = runtimePromptTokens;
              }
              generationMetrics = {
                for (final entry in value.entries)
                  if (entry.key != 'prompt_tokens') entry.key: entry.value,
              };
            },
          ).timeout(
            request.timeout,
            onTimeout: () {
              deadlineExpired = true;
              throw TimeoutException('Synthesis deadline expired');
            },
          );
      outcome = 'success';
      outputCharacters = result.text.runes.length;
      return result;
    } on TimeoutException {
      errorCode = SynthesisErrorCode.timeout;
      throw const SynthesisException(SynthesisErrorCode.timeout);
    } on SynthesisException catch (error) {
      errorCode = error.code;
      rethrow;
    } catch (_) {
      errorCode = SynthesisErrorCode.internal;
      rethrow;
    } finally {
      stopwatch.stop();
      await benchmarkRecorder.finish(
        runId: runId,
        metrics: {
          'outcome': outcome,
          'error_code': errorCode,
          'duration_ms': stopwatch.elapsedMilliseconds,
          'prompt_tokens': promptTokens,
          'output_characters': outputCharacters,
          ...generationMetrics,
        },
      );
    }
  }

  Future<SynthesisResult> _synthesize(
    SynthesisRequest request, {
    bool Function()? isCancelled,
    required bool Function() isDeadlineExpired,
    required void Function(int?) onPromptTokens,
    required void Function(Map<String, Object?>) onGenerationMetrics,
  }) async {
    final engine = _engine;
    if (engine == null) {
      throw const SynthesisException(SynthesisErrorCode.unavailable);
    }
    final session = llama.ChatSession(engine)
      ..systemPrompt = synthesisSystemPrompt(request.purpose);
    try {
      void checkInterrupted() {
        if (isDeadlineExpired()) {
          throw const SynthesisException(SynthesisErrorCode.timeout);
        }
        if (isCancelled?.call() ?? false) {
          throw const SynthesisException(SynthesisErrorCode.cancelled);
        }
      }

      if (request.purpose == SynthesisPurpose.periodSummary) {
        checkInterrupted();
        final messages = <llama.LlamaChatMessage>[
          llama.LlamaChatMessage.fromText(
            role: llama.LlamaChatRole.system,
            text: synthesisSystemPrompt(request.purpose),
          ),
          llama.LlamaChatMessage.fromText(
            role: llama.LlamaChatRole.user,
            text: _userPrompt(request),
          ),
        ];
        final rendered = await engine.chatTemplate(
          messages,
          enableThinking: llmReasoningEnabled,
          responseFormat: _responseFormat(request.purpose),
          includeTokenCount: true,
        );
        checkInterrupted();
        if (rendered.tokenCount == null) {
          onPromptTokens(null);
          throw const SynthesisException(
            SynthesisErrorCode.measurementUnavailable,
          );
        }
        onPromptTokens(rendered.tokenCount);
        final engineContextSize = await engine.getContextSize();
        checkInterrupted();
        if (!PeriodSummaryGenerationPolicy.hasContextBudget(
          promptTokens: rendered.tokenCount,
          generationTokens: manifest.maxTokens,
          manifestContextSize: manifest.contextSize,
          engineContextSize: engineContextSize,
        )) {
          throw const SynthesisException(SynthesisErrorCode.inputOverBudget);
        }
      }
      if (request.purpose == SynthesisPurpose.periodSummary) {
        checkInterrupted();
      }
      final generationTimer = Stopwatch()..start();
      double? clientTtftMs;
      final completion = await session
          .create(
            [llama.LlamaTextContent(_userPrompt(request))],
            params: llama.GenerationParams(
              maxTokens: manifest.maxTokens,
              temp: 0.2,
            ),
            // Qwen3 is a hybrid reasoning model: with thinking enabled it
            // spends the whole token budget on an internal monologue and can
            // return an empty answer. These use cases want the rewritten text
            // itself, so reasoning is disabled by default. The opt-in build flag
            // [llmReasoningEnabled] turns it on only for exploratory runs that
            // want to observe the monologue; the captured text stays in
            // [SynthesisResult.reasoning] and is never persisted as a note.
            enableThinking: llmReasoningEnabled,
            responseFormat: _responseFormat(request.purpose),
          )
          .map((chunk) {
            if (clientTtftMs == null && chunk.text.isNotEmpty) {
              clientTtftMs = generationTimer.elapsedMicroseconds / 1000.0;
            }
            return chunk;
          })
          .collect();
      generationTimer.stop();
      onGenerationMetrics(
        llmGenerationMetrics(
          usage: completion.usage,
          clientDurationMs: generationTimer.elapsedMicroseconds / 1000.0,
          clientTtftMs: clientTtftMs,
        ),
      );
      checkInterrupted();
      if (request.purpose == SynthesisPurpose.periodSummary &&
          !PeriodSummaryGenerationPolicy.acceptsCompletion(
            requestFitContext: session.lastRequestFitContext,
            stoppedNormally:
                completion.finishReason == llama.LlamaFinishReason.stop,
            hasText: completion.text.trim().isNotEmpty,
            hasToolCalls: completion.toolCalls.isNotEmpty,
          )) {
        throw const SynthesisException(SynthesisErrorCode.incompleteOutput);
      }
      final text = completion.text.trim();
      if (text.length > request.maxOutputChars) {
        throw const SynthesisException(SynthesisErrorCode.tooLong);
      }
      final parsed = _parse(text, request.purpose);
      final reasoning = completion.thinking.trim();
      return SynthesisResult(
        text: parsed.text,
        modelVersion: manifest.id,
        promptVersion: request.promptVersion,
        entities: parsed.entities,
        structured: parsed.structured,
        reasoning: llmReasoningEnabled && reasoning.isNotEmpty
            ? reasoning
            : null,
      );
    } on TimeoutException {
      throw const SynthesisException(SynthesisErrorCode.timeout);
    } on SynthesisException {
      rethrow;
    } catch (error) {
      throw SynthesisException(
        SynthesisErrorCode.internal,
        detail: error.runtimeType.toString(),
      );
    }
  }

  @override
  Future<void> dispose() async {
    final engine = _engine;
    _engine = null;
    if (engine != null) await engine.dispose();
  }

  String _userPrompt(SynthesisRequest request) => switch (request.purpose) {
    SynthesisPurpose.improveNoteText => request.text,
    SynthesisPurpose.flagEntities => request.text,
    SynthesisPurpose.periodSummary => request.text,
  };

  /// Structured output is requested only when the use case needs it; otherwise
  /// the model answers with prose.
  Map<String, dynamic>? _responseFormat(SynthesisPurpose purpose) {
    if (purpose != SynthesisPurpose.flagEntities) return null;
    return <String, dynamic>{
      'type': 'json_object',
      'schema': <String, dynamic>{
        'type': 'object',
        'properties': <String, dynamic>{
          'entities': <String, dynamic>{
            'type': 'array',
            'items': <String, dynamic>{
              'type': 'object',
              'properties': <String, dynamic>{
                'value': <String, dynamic>{'type': 'string'},
                'type': <String, dynamic>{'type': 'string'},
                'start': <String, dynamic>{'type': 'integer'},
                'end': <String, dynamic>{'type': 'integer'},
                'confidence': <String, dynamic>{'type': 'number'},
              },
              'required': <String>['value', 'type'],
            },
          },
        },
        'required': <String>['entities'],
      },
    };
  }

  _ParsedOutput _parse(String raw, SynthesisPurpose purpose) {
    if (purpose != SynthesisPurpose.flagEntities) {
      return _ParsedOutput(raw, const <DetectedEntity>[], false);
    }
    // Models sometimes wrap JSON in a code fence; strip it before decoding.
    var payload = raw;
    final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
    final match = fence.firstMatch(raw);
    if (match != null) payload = match.group(1) ?? raw;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map<Object?, Object?>) {
        return _ParsedOutput('', const <DetectedEntity>[], false);
      }
      final items = decoded['entities'];
      if (items is! List) {
        return _ParsedOutput('', const <DetectedEntity>[], false);
      }
      final entities = items
          .whereType<Map<Object?, Object?>>()
          .map(
            (item) => DetectedEntity.fromJson(Map<String, Object?>.from(item)),
          )
          .take(50)
          .toList(growable: false);
      return _ParsedOutput('', entities, true);
    } on FormatException {
      throw const SynthesisException(SynthesisErrorCode.malformed);
    }
  }
}

class _ParsedOutput {
  const _ParsedOutput(this.text, this.entities, this.structured);

  final String text;
  final List<DetectedEntity> entities;
  final bool structured;
}

Map<String, Object?> llmGenerationMetrics({
  required llama.LlamaGenerationUsage? usage,
  required double clientDurationMs,
  required double? clientTtftMs,
}) {
  final runtimeDurationMs = usage?.duration == null
      ? null
      : usage!.duration!.inMicroseconds / 1000.0;
  final runtimeTtftMs = usage?.timeToFirstToken == null
      ? null
      : usage!.timeToFirstToken!.inMicroseconds / 1000.0;
  final generationDurationMs =
      runtimeDurationMs != null && runtimeDurationMs > 0
      ? runtimeDurationMs
      : clientDurationMs;
  final ttftMs = runtimeTtftMs ?? clientTtftMs;
  final outputTokens = usage?.completionTokens;
  return {
    'prompt_tokens': usage?.promptTokens,
    'output_tokens': outputTokens,
    'ttft_ms': ttftMs,
    'ttft_source': runtimeTtftMs != null
        ? 'runtime'
        : clientTtftMs != null
        ? 'client_observed'
        : 'unavailable',
    'generation_duration_ms': generationDurationMs,
    'generation_duration_source':
        runtimeDurationMs != null && runtimeDurationMs > 0
        ? 'runtime'
        : 'client_observed',
    'tokens_per_second': outputTokens == null || generationDurationMs <= 0
        ? null
        : outputTokens / (generationDurationMs / 1000.0),
  };
}
