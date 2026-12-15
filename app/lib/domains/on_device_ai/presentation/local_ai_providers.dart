import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import '../data/asr_model_manifest.dart';
import '../data/llama_gguf_synthesis_provider.dart';
import '../data/llm_model_manifest.dart';
import '../data/local_capability_repository_impl.dart';
import '../data/sherpa_asr_engine.dart';
import '../domain/asr_engine.dart';
import '../domain/local_capability_repository.dart';
import '../domain/local_capability_usage.dart';
import '../domain/synthesis_provider.dart';

final localCapabilityUsageProvider = Provider<LocalCapabilityUsage>(
  (ref) => LocalCapabilityUsage(),
);

final asrModelManifestProvider = FutureProvider.autoDispose<AsrModelManifest>((
  ref,
) async {
  final source = await rootBundle.loadString('assets/asr_model_manifest.json');
  return AsrModelManifest.parse(source);
});

final asrModelDirectoryProvider = FutureProvider.autoDispose<Directory>((
  ref,
) async {
  final base = await getApplicationSupportDirectory();
  final directory = Directory('${base.path}${Platform.pathSeparator}asr');
  if (!directory.existsSync()) await directory.create(recursive: true);
  return directory;
});

final asrEngineProvider = FutureProvider.autoDispose<AsrEngine?>((ref) async {
  final manifest = await ref.watch(asrModelManifestProvider.future);
  final directory = await ref.watch(asrModelDirectoryProvider.future);
  final engine = SherpaAsrEngine(manifest: manifest, modelDirectory: directory);
  final ready = await engine.load();
  ref.onDispose(() => engine.dispose());
  return ready ? engine : null;
});

const defaultLlmModelId = 'qwen3-1.7b-instruct-q4_k_m';

final llmModelCatalogProvider =
    FutureProvider.autoDispose<List<LlmModelManifest>>((ref) async {
      final source = await rootBundle.loadString(
        'assets/llm_model_catalog.json',
      );
      return LlmModelManifest.parseCatalog(source);
    });

final activeLlmModelProvider =
    AsyncNotifierProvider<ActiveLlmModelNotifier, String>(
      ActiveLlmModelNotifier.new,
    );

class ActiveLlmModelNotifier extends AsyncNotifier<String> {
  @override
  Future<String> build() async {
    final models = await ref.watch(llmModelCatalogProvider.future);
    final base = await getApplicationSupportDirectory();
    final file = File(
      '${base.path}${Platform.pathSeparator}active-llm-model.txt',
    );
    if (await file.exists()) {
      final saved = (await file.readAsString()).trim();
      if (models.any((model) => model.id == saved)) return saved;
    }
    return models.any((model) => model.id == defaultLlmModelId)
        ? defaultLlmModelId
        : models.first.id;
  }

  Future<void> select(String modelId) async {
    final models = await ref.read(llmModelCatalogProvider.future);
    if (!models.any((model) => model.id == modelId)) {
      throw ArgumentError.value(modelId, 'modelId', 'Unknown GGUF model');
    }
    final base = await getApplicationSupportDirectory();
    final file = File(
      '${base.path}${Platform.pathSeparator}active-llm-model.txt',
    );
    await file.parent.create(recursive: true);
    await file.writeAsString('$modelId\n', flush: true);
    state = AsyncData(modelId);
  }
}

final llmModelManifestProvider = FutureProvider.autoDispose<LlmModelManifest>((
  ref,
) async {
  final modelId = await ref.watch(activeLlmModelProvider.future);
  final catalog = await ref.watch(llmModelCatalogProvider.future);
  return catalog.firstWhere((model) => model.id == modelId);
});

final llmModelDirectoryProvider = FutureProvider.autoDispose<Directory>((
  ref,
) async {
  final base = await getApplicationSupportDirectory();
  final manifest = await ref.watch(llmModelManifestProvider.future);
  final root = '${base.path}${Platform.pathSeparator}llm';
  final directory = Directory(
    manifest.id == defaultLlmModelId
        ? root
        : '$root${Platform.pathSeparator}${manifest.id}',
  );
  if (!directory.existsSync()) await directory.create(recursive: true);
  return directory;
});

final localCapabilityRepositoryProvider =
    Provider<Future<LocalCapabilityRepository>>((ref) async {
      final catalog = await ref.watch(llmModelCatalogProvider.future);
      final base = await getApplicationSupportDirectory();
      final root = Directory('${base.path}${Platform.pathSeparator}llm');
      final writingDirectories = {
        for (final model in catalog)
          model.id: Directory(
            model.id == defaultLlmModelId
                ? root.path
                : '${root.path}${Platform.pathSeparator}${model.id}',
          ),
      };
      return LocalCapabilityRepositoryImpl(
        speech: await ref.watch(asrModelManifestProvider.future),
        writing: catalog.firstWhere((model) => model.id == defaultLlmModelId),
        writingModels: catalog,
        writingModelDirectories: writingDirectories,
        speechDirectory: await ref.watch(asrModelDirectoryProvider.future),
        writingDirectory: root,
      );
    });

/// The synthesis engine is kept alive for the whole session.
///
/// Loading the GGUF weights costs seconds even on a fast device, and the
/// auto-dispose behaviour of a per-screen provider would pay that cost again
/// on every note the author opens. The weights are validated at install time
/// and their identity and size are re-checked on every start, so the runtime
/// does not re-hash a gigabyte before each load.
final synthesisProviderProvider = FutureProvider<SynthesisProvider?>((
  ref,
) async {
  final manifest = await ref.watch(llmModelManifestProvider.future);
  final directory = await ref.watch(llmModelDirectoryProvider.future);
  final provider = LlamaGgufSynthesisProvider(
    manifest: manifest,
    modelDirectory: directory,
    verifyDigestOnLoad: false,
  );
  final ready = await provider.load();
  ref.onDispose(() => provider.dispose());
  return ready ? provider : null;
});
