import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/model_task.dart';
import '../data/asr_model_manifest.dart';
import '../data/llm_model_manifest.dart';
import '../domain/local_capability_repository.dart';
import '../presentation/local_ai_providers.dart';

final modelSetupClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// A skip is valid only for this process. It is deliberately not persisted.
final modelSetupSkippedProvider = StateProvider<bool>((ref) => false);

/// True only while first-run setup is waiting for the user to continue after
/// starting an installation in this process.
final setupAwaitingContinueProvider = StateProvider<bool>((ref) => false);
final modelSetupRefreshErrorProvider = StateProvider<bool>((ref) => false);
final modelCleanBlockedProvider = StateProvider<bool>((ref) => false);

/// One device-local readiness snapshot per ProviderContainer/process. It only
/// reads installed capability metadata; it never provisions model files.
final modelReadinessProvider = FutureProvider<bool>((ref) async {
  final repository = await ref.watch(localCapabilityRepositoryProvider);
  final activeModelId = await ref.watch(activeLlmModelProvider.future);
  final snapshots = await repository.query();
  return snapshots.any(
        (snapshot) =>
            snapshot.capability == LocalCapability.transcription &&
            snapshot.status == LocalCapabilityStatus.ready,
      ) &&
      snapshots.any(
        (snapshot) =>
            snapshot.capability == LocalCapability.textAssistance &&
            snapshot.model?.id == activeModelId &&
            snapshot.status == LocalCapabilityStatus.ready,
      );
});

/// Drives the first-run download of the on-device weights.
///
/// A fresh clone ships manifests, not blobs, so this is what turns `flutter run`
/// on a clean device into a working app. Nothing here blocks sign-in: a failed
/// or skipped download only leaves the dictated milestone and the text
/// assistance unavailable, exactly as ADR-016 and ADR-017 require.
class ModelSetupController extends Notifier<List<ModelTask>> {
  @override
  List<ModelTask> build() => const [];

  bool _operationInProgress = false;
  String _activeModelId = defaultLlmModelId;
  bool get isBusy =>
      _operationInProgress ||
      state.any(
        (task) =>
            task.status == ModelStatus.installing ||
            task.status == ModelStatus.checking,
      );
  final Map<LocalModel, _DownloadEstimate> _estimates = {};

  bool get allReady =>
      state.any(
        (task) =>
            task.model == LocalModel.speech && task.status == ModelStatus.ready,
      ) &&
      state.any(
        (task) =>
            task.model.manifestId == _activeModelId &&
            task.status == ModelStatus.ready,
      );

  List<ModelTask> get pending => state
      .where(
        (task) =>
            (task.model == LocalModel.speech ||
                task.model.manifestId == _activeModelId) &&
            task.status != ModelStatus.ready,
      )
      .toList();

  int get pendingBytes => pending.fold(0, (sum, task) => sum + task.bytes);

  /// Reads both manifests and reports what is already on the device.
  Future<void> refresh() async {
    try {
      final speech = await ref.read(asrModelManifestProvider.future);
      final writing = await ref.read(llmModelCatalogProvider.future);
      _activeModelId = await ref.read(activeLlmModelProvider.future);
      final repo = await ref.read(localCapabilityRepositoryProvider);
      final snapshots = await repo.query();
      state = _tasks(snapshots, speech, writing, _activeModelId);
      // The router may have queried readiness before this on-disk inventory
      // finished. Refresh the cached gate from the same snapshot shown here.
      ref.invalidate(modelReadinessProvider);
    } catch (_) {
      // A failed query/manifest load is not evidence that models are absent.
      ref.read(modelSetupRefreshErrorProvider.notifier).state = true;
      return;
    }
    if (state.isNotEmpty) {
      ref.read(modelSetupRefreshErrorProvider.notifier).state = false;
    }
  }

  /// Installs dictation and the selected writing model, sequentially.
  ///
  /// Other writing candidates remain opt-in and are downloaded individually.
  /// Sequential downloads keep progress legible and avoid competing for phone
  /// bandwidth/storage I/O.
  Future<void> installAll() async {
    if (ref.read(modelSetupRefreshErrorProvider) ||
        _operationInProgress ||
        state.isEmpty ||
        isBusy) {
      return;
    }
    _operationInProgress = true;
    try {
      final repo = await ref.read(localCapabilityRepositoryProvider);
      for (final task in pending) {
        _patch(
          task.model,
          (t) => t.copyWith(
            status: ModelStatus.installing,
            fraction: 0,
            stage: 'descargando',
            clearError: true,
            clearProgress: true,
          ),
        );
        _estimates.remove(task.model);
        try {
          await for (final progress in repo.install(
            _capability(task.model),
            modelId: task.model.manifestId,
          )) {
            final eta = _estimate(task.model, progress);
            _patch(
              task.model,
              (t) => t.copyWith(
                status: _status(progress.status),
                fraction: progress.fraction,
                stage: _stage(progress.stage),
                receivedBytes:
                    progress.stage == LocalModelProgressStage.downloading
                    ? progress.receivedBytes
                    : null,
                totalBytes:
                    progress.stage == LocalModelProgressStage.downloading
                    ? progress.totalBytes
                    : null,
                eta: eta,
                clearProgress:
                    progress.stage != LocalModelProgressStage.downloading,
              ),
            );
          }
        } catch (error) {
          // Kept as a retryable task instead of rethrown: the clinician can still
          // write milestones by hand, so the screen stays usable either way.
          _patch(
            task.model,
            (t) => t.copyWith(
              status: ModelStatus.failed,
              error: 'No se pudo descargar el modelo. Comprueba tu conexión e inténtalo de nuevo.',
            ),
          );
        }
      }
      _invalidateEngines();
      ref.invalidate(modelReadinessProvider);
    } finally {
      _operationInProgress = false;
    }
  }

  Future<void> install(LocalModel model) async {
    if (ref.read(modelSetupRefreshErrorProvider) ||
        _operationInProgress ||
        isBusy) {
      return;
    }
    final task = state.where((task) => task.model == model).firstOrNull;
    if (task == null) return;
    _operationInProgress = true;
    _patch(
      model,
      (t) => t.copyWith(
        status: ModelStatus.installing,
        fraction: 0,
        stage: 'descargando',
        clearError: true,
        clearProgress: true,
      ),
    );
    _estimates.remove(model);
    try {
      final repo = await ref.read(localCapabilityRepositoryProvider);
      await for (final progress in repo.install(
        _capability(model),
        modelId: model.manifestId,
      )) {
        final eta = _estimate(model, progress);
        _patch(
          model,
          (t) => t.copyWith(
            status: _status(progress.status),
            fraction: progress.fraction,
            stage: _stage(progress.stage),
            receivedBytes: progress.stage == LocalModelProgressStage.downloading
                ? progress.receivedBytes
                : null,
            totalBytes: progress.stage == LocalModelProgressStage.downloading
                ? progress.totalBytes
                : null,
            eta: eta,
            clearProgress:
                progress.stage != LocalModelProgressStage.downloading,
          ),
        );
      }
      _invalidateEngines();
      ref.invalidate(modelReadinessProvider);
    } catch (error) {
      _patch(
        model,
        (t) => t.copyWith(
          status: ModelStatus.failed,
          error: 'No se pudo descargar el modelo. Comprueba tu conexión e inténtalo de nuevo.',
        ),
      );
    } finally {
      _operationInProgress = false;
    }
  }

  Future<void> verify(LocalModel model) async {
    if (ref.read(modelSetupRefreshErrorProvider) ||
        _operationInProgress ||
        isBusy) {
      return;
    }
    _operationInProgress = true;
    _patch(model, (t) => t.copyWith(status: ModelStatus.checking));
    try {
      final ready = await (await ref.read(localCapabilityRepositoryProvider))
          .verify(_capability(model), modelId: model.manifestId);
      ref.invalidate(modelReadinessProvider);
      _patch(
        model,
        (t) =>
            t.copyWith(status: ready ? ModelStatus.ready : ModelStatus.missing),
      );
    } catch (error) {
      _patch(
        model,
        (t) => t.copyWith(
          status: ModelStatus.failed,
          error: 'No se pudo comprobar la descarga. Inténtalo de nuevo.',
        ),
      );
    } finally {
      _operationInProgress = false;
    }
  }

  Future<void> clean(LocalModel model) async {
    if (ref.read(localCapabilityUsageProvider).isInUse(_capability(model))) {
      ref.read(modelCleanBlockedProvider.notifier).state = true;
      return;
    }
    if (ref.read(modelSetupRefreshErrorProvider) ||
        _operationInProgress ||
        isBusy) {
      return;
    }
    _operationInProgress = true;
    _patch(
      model,
      (t) => t.copyWith(status: ModelStatus.installing, stage: 'limpiando'),
    );
    try {
      _invalidateEngines();
      await (await ref.read(localCapabilityRepositoryProvider))
          .clean(_capability(model), modelId: model.manifestId);
      ref.invalidate(modelReadinessProvider);
      _patch(
        model,
        (t) => t.copyWith(
          status: ModelStatus.missing,
          fraction: null,
          stage: null,
        ),
      );
    } catch (error) {
      _patch(
        model,
        (t) => t.copyWith(
          status: ModelStatus.failed,
          error: 'No se pudo limpiar el modelo. Inténtalo de nuevo.',
        ),
      );
    } finally {
      _operationInProgress = false;
    }
  }

  Future<void> installAndActivate(LocalModel model) async {
    if (model.isSpeech) return;
    await install(model);
    final task = state.where((task) => task.model == model).firstOrNull;
    if (task?.status == ModelStatus.ready) await activate(model);
  }

  Future<void> activate(LocalModel model) async {
    if (model.isSpeech || isBusy) return;
    final task = state.where((task) => task.model == model).firstOrNull;
    if (task == null || task.status != ModelStatus.ready) return;
    final modelId = model.manifestId!;
    _operationInProgress = true;
    try {
      await ref.read(activeLlmModelProvider.notifier).select(modelId);
      _activeModelId = modelId;
      state = [
        for (final item in state)
          item.copyWith(isActive: item.model.manifestId == modelId),
      ];
      _invalidateEngines();
      ref.invalidate(modelReadinessProvider);
    } catch (_) {
      _patch(
        model,
        (item) => item.copyWith(
          status: ModelStatus.failed,
          error: 'No se pudo activar el modelo. Inténtalo de nuevo.',
        ),
      );
    } finally {
      _operationInProgress = false;
    }
  }

  List<ModelTask> _tasks(
    List<LocalCapabilitySnapshot> snapshots,
    AsrModelManifest speech,
    List<LlmModelManifest> writing,
    String activeModelId,
  ) {
    final result = <ModelTask>[];
    for (final model in LocalModel.values) {
      final capability = _capability(model);
      final manifest = model.isSpeech
          ? null
          : writing.firstWhere((item) => item.id == model.manifestId);
      final snapshot = snapshots
          .where(
            (s) =>
                s.capability == capability &&
                (model.isSpeech || s.model?.id == manifest!.id),
          )
          .firstOrNull;
      result.add(
        ModelTask(
          model: model,
          title: model.isSpeech ? 'Dictado de hitos' : manifest!.displayName,
          purpose: model.isSpeech
              ? 'Transcribe la voz en el dispositivo. El audio nunca sale del teléfono.'
              : manifest!.purpose,
          version: model.isSpeech ? speech.version : manifest!.quantization,
          license: model.isSpeech ? speech.license : manifest!.license,
          bytes: model.isSpeech ? speech.archiveBytes : manifest!.bytes,
          isActive: model.manifestId == activeModelId,
          status: snapshot == null
              ? ModelStatus.missing
              : _status(snapshot.status),
        ),
      );
    }
    return result;
  }

  LocalCapability _capability(LocalModel model) => model.isSpeech
      ? LocalCapability.transcription
      : LocalCapability.textAssistance;
  ModelStatus _status(LocalCapabilityStatus status) => switch (status) {
    LocalCapabilityStatus.ready => ModelStatus.ready,
    LocalCapabilityStatus.installing ||
    LocalCapabilityStatus.checking => ModelStatus.installing,
    LocalCapabilityStatus.failed => ModelStatus.failed,
    _ => ModelStatus.missing,
  };
  String _stage(LocalModelProgressStage stage) => switch (stage) {
    LocalModelProgressStage.downloading => 'descargando',
    LocalModelProgressStage.verifying => 'verificando',
    LocalModelProgressStage.extracting => 'descomprimiendo',
    LocalModelProgressStage.cleaning => 'limpiando',
    _ => 'preparando',
  };

  void _patch(LocalModel model, ModelTask Function(ModelTask) change) {
    state = [
      for (final task in state)
        if (task.model == model) change(task) else task,
    ];
  }

  Duration? _estimate(LocalModel model, LocalModelProgress progress) {
    if (progress.stage != LocalModelProgressStage.downloading ||
        progress.receivedBytes == null ||
        progress.totalBytes == null) {
      _estimates.remove(model);
      return null;
    }
    final now = ref.read(modelSetupClockProvider)();
    final previous = _estimates[model];
    if (previous != null) {
      final seconds = now.difference(previous.at).inMicroseconds / 1000000;
      final bytes = progress.receivedBytes! - previous.bytes;
      if (seconds > 0 && bytes > 0) {
        final rate = bytes / seconds;
        previous.rate = previous.rate == null
            ? rate
            : previous.rate! * .5 + rate * .5;
        previous.samples++;
      }
    }
    _estimates[model] = _DownloadEstimate(
      at: now,
      bytes: progress.receivedBytes!,
      rate: previous?.rate,
      samples: previous?.samples ?? 1,
    );
    if (previous == null || previous.samples < 2 || previous.rate == null) {
      return null;
    }
    final remaining = progress.totalBytes! - progress.receivedBytes!;
    if (remaining < 0) return null;
    return Duration(seconds: (remaining / previous.rate!).ceil());
  }

  /// Drops the cached engines so the next reader picks up the new weights.
  void _invalidateEngines() {
    ref.invalidate(asrEngineProvider);
    ref.invalidate(synthesisProviderProvider);
  }
}

class _DownloadEstimate {
  _DownloadEstimate({
    required this.at,
    required this.bytes,
    this.rate,
    this.samples = 1,
  });
  final DateTime at;
  final int bytes;
  double? rate;
  int samples;
}

final modelSetupControllerProvider =
    NotifierProvider<ModelSetupController, List<ModelTask>>(
      ModelSetupController.new,
    );
