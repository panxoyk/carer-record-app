import 'dart:convert';

import 'package:carer_record_app/domains/on_device_ai/data/llm_benchmark_recorder.dart';
import 'package:carer_record_app/domains/on_device_ai/data/llm_model_manifest.dart';
import 'package:carer_record_app/domains/on_device_ai/domain/synthesis_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('cra.test/llm_benchmark');
  final manifest = LlmModelManifest.parse(
    jsonEncode(<String, Object?>{
      'id': 'synthetic-model',
      'runtime': 'llamadart',
      'runtime_version': '0.28.0',
      'language': 'es',
      'license': 'test',
      'source_url': 'https://example.test',
      'file': 'model.gguf',
      'file_name': 'model.gguf',
      'sha256': 'abc',
      'bytes': 1,
      'parameters': <String, Object?>{
        'context_size': 8192,
        'threads': 4,
        'max_tokens': 1024,
      },
    }),
  );

  tearDown(() {
    TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'stores only run metadata and completion metrics through the channel',
    () async {
      final calls = <MethodCall>[];
      TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return call.method == 'startRun' ? 'run-1' : true;
          });
      final recorder = AndroidLlmBenchmarkRecorder(
        enabled: true,
        channel: channel,
      );

      final runId = await recorder.begin(
        manifest: manifest,
        purpose: SynthesisPurpose.periodSummary,
        promptVersion: 'period-summary-v4',
        inputCharacters: 1234,
      );
      await recorder.finish(
        runId: runId,
        metrics: const {
          'outcome': 'success',
          'duration_ms': 4567,
          'prompt_tokens': 6000,
          'output_characters': 420,
          'output_tokens': 120,
          'ttft_ms': 350.5,
          'generation_duration_ms': 3000.0,
          'tokens_per_second': 40.0,
        },
      );

      expect(runId, 'run-1');
      expect(calls.map((call) => call.method), ['startRun', 'finishRun']);
      final metadata = (calls.first.arguments as Map)['metadata'] as Map;
      expect(metadata['model_id'], 'synthetic-model');
      expect(metadata['context_size'], 8192);
      expect(metadata['max_output_tokens'], 1024);
      expect(metadata['input_characters'], 1234);
      final serializedCalls = calls
          .map((call) => '${call.method}:${call.arguments}')
          .join();
      expect(serializedCalls, isNot(contains('contenido clínico')));
      expect((calls.last.arguments as Map)['run_id'], 'run-1');
      final metrics = (calls.last.arguments as Map)['metrics'] as Map;
      expect(metrics['output_tokens'], 120);
      expect(metrics['ttft_ms'], 350.5);
      expect(metrics['tokens_per_second'], 40.0);
    },
  );

  test('records a model operation without synthesis text metadata', () async {
    final calls = <MethodCall>[];
    TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return call.method == 'startRun' ? 'operation-1' : true;
        });
    final recorder = AndroidLlmBenchmarkRecorder(
      enabled: true,
      channel: channel,
    );

    final runId = await recorder.beginModelOperation(
      manifest: manifest,
      operation: 'download',
    );
    await recorder.finish(
      runId: runId,
      metrics: const {'outcome': 'success', 'download_duration_ms': 1234},
    );

    final metadata = (calls.first.arguments as Map)['metadata'] as Map;
    expect(metadata['operation_type'], 'download');
    expect(metadata['model_id'], 'synthetic-model');
    expect(metadata.containsKey('purpose'), isFalse);
    expect(metadata.containsKey('prompt_version'), isFalse);
    final metrics = (calls.last.arguments as Map)['metrics'] as Map;
    expect(metrics['download_duration_ms'], 1234);
  });

  test(
    'does not call native recording when benchmark mode is disabled',
    () async {
      final calls = <MethodCall>[];
      TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return null;
          });
      final recorder = AndroidLlmBenchmarkRecorder(
        enabled: false,
        channel: channel,
      );

      final runId = await recorder.begin(
        manifest: manifest,
        purpose: SynthesisPurpose.improveNoteText,
        promptVersion: 'note-improve.v2',
        inputCharacters: 40,
      );
      await recorder.finish(runId: runId, metrics: const {});

      expect(runId, isNull);
      expect(calls, isEmpty);
    },
  );
}
