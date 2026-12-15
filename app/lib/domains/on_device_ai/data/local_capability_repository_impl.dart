import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/local_capability_repository.dart';
import '../../on_device_ai/data/asr_model_installer.dart';
import '../../on_device_ai/data/asr_model_manifest.dart';
import 'llm_model_installer.dart';
import 'llm_model_manifest.dart';

/// Filesystem-backed inventory and lifecycle adapter for the shipped manifests.
/// Query intentionally checks identity and lengths only; [verify] is the
/// explicit, potentially expensive integrity pass.
class LocalCapabilityRepositoryImpl implements LocalCapabilityRepository {
  LocalCapabilityRepositoryImpl({
    required this.speech,
    required this.writing,
    required this.speechDirectory,
    required this.writingDirectory,
    List<LlmModelManifest>? writingModels,
    Map<String, Directory>? writingModelDirectories,
    AsrModelInstaller? speechInstaller,
    LlmModelInstaller? writingInstaller,
  }) : writingModels = writingModels ?? [writing],
       writingModelDirectories =
           writingModelDirectories ?? {writing.id: writingDirectory},
       speechInstaller = speechInstaller ?? const AsrModelInstaller(),
       writingInstaller = writingInstaller ?? const LlmModelInstaller();

  final AsrModelManifest speech;
  final LlmModelManifest writing;
  final Directory speechDirectory;

  /// Legacy root used by the original Qwen installation.
  final Directory writingDirectory;
  final List<LlmModelManifest> writingModels;
  final Map<String, Directory> writingModelDirectories;
  final AsrModelInstaller speechInstaller;
  final LlmModelInstaller writingInstaller;
  final Set<LocalCapability> _busy = {};

  @override
  Future<List<LocalCapabilitySnapshot>> query() async => [
    await _snapshot(LocalCapability.transcription),
    for (final model in writingModels)
      await _snapshot(LocalCapability.textAssistance, writing: model),
  ];

  Future<LocalCapabilitySnapshot> _snapshot(
    LocalCapability capability, {
    LlmModelManifest? writing,
  }) async {
    final manifest = capability == LocalCapability.textAssistance
        ? writing ?? this.writing
        : null;
    var ready = await _quickPresent(capability, manifest);
    if (!ready && await _filesPresent(capability, manifest)) {
      // Existing installations from before the sidecar are adopted exactly
      // once. Subsequent startup checks use only identity and file lengths.
      ready = await verify(capability, modelId: manifest?.id);
    }
    final model = capability == LocalCapability.transcription
        ? LocalModelIdentity(
            id: speech.id,
            version: speech.version,
            runtime: speech.engine,
            checksum: _speechChecksum,
          )
        : LocalModelIdentity(
            id: manifest!.id,
            version: manifest.file,
            runtime: manifest.runtime,
            checksum: manifest.sha256,
          );
    return LocalCapabilitySnapshot(
      capability: capability,
      model: model,
      status: ready
          ? LocalCapabilityStatus.ready
          : LocalCapabilityStatus.missing,
    );
  }

  String get _speechChecksum {
    final entries = speech.files.map((f) => '${f.name}:${f.sha256}').toList()
      ..sort();
    return entries.join('|');
  }

  Future<bool> _quickPresent(
    LocalCapability capability, [
    LlmModelManifest? writing,
  ]) async {
    final manifest = capability == LocalCapability.textAssistance
        ? writing ?? this.writing
        : null;
    final registration = _registrationFile(capability, manifest);
    final identity = _identity(capability, manifest);
    if (!await registration.exists()) return false;
    try {
      final saved = jsonDecode(await registration.readAsString());
      final savedIdentity = saved is Map ? saved['identity'] : null;
      if (savedIdentity is! Map ||
          savedIdentity.length != identity.length ||
          identity.entries.any(
            (entry) => savedIdentity[entry.key] != entry.value,
          )) {
        return false;
      }
    } on FormatException {
      return false;
    }
    return _filesPresent(capability, manifest);
  }

  Map<String, Object?> _identity(
    LocalCapability capability,
    LlmModelManifest? writing,
  ) => {
    'id': capability == LocalCapability.transcription ? speech.id : writing!.id,
    'version': capability == LocalCapability.transcription
        ? speech.version
        : writing!.fileName,
    'sha256': capability == LocalCapability.transcription
        ? _speechChecksum
        : writing!.sha256,
    'path': capability == LocalCapability.transcription
        ? speechDirectory.path
        : _writingDirectory(writing!).path,
  };

  Directory _directory(LocalCapability capability, LlmModelManifest? writing) =>
      capability == LocalCapability.transcription
      ? speechDirectory
      : _writingDirectory(writing!);

  Directory _writingDirectory(LlmModelManifest writing) =>
      writingModelDirectories[writing.id] ?? writingDirectory;

  File _registrationFile(
    LocalCapability capability, [
    LlmModelManifest? writing,
  ]) {
    final directory = _directory(capability, writing);
    return File(
      '${directory.path}${Platform.pathSeparator}.verified-model.json',
    );
  }

  Future<void> _saveRegistration(
    LocalCapability capability, [
    LlmModelManifest? writing,
  ]) async {
    final file = _registrationFile(capability, writing);
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(
      jsonEncode({'identity': _identity(capability, writing)}),
    );
    await temporary.rename(file.path);
  }

  Future<bool> _filesPresent(
    LocalCapability capability, [
    LlmModelManifest? writing,
  ]) async {
    if (capability == LocalCapability.transcription) {
      if (!speech.isUsable || speech.files.isEmpty) return false;
      for (final part in speech.files) {
        final file = File(
          '${speechDirectory.path}${Platform.pathSeparator}${part.name}',
        );
        if (!await file.exists() ||
            (part.bytes > 0 && await file.length() != part.bytes)) {
          return false;
        }
      }
      return true;
    }
    final manifest = writing ?? this.writing;
    if (!manifest.isUsable) return false;
    final file = File(
      '${_writingDirectory(manifest).path}${Platform.pathSeparator}${manifest.fileName}',
    );
    return await file.exists() &&
        (manifest.bytes <= 0 || await file.length() == manifest.bytes);
  }

  @override
  Future<bool> verify(LocalCapability capability, {String? modelId}) async {
    _claim(capability);
    try {
      return await _verify(capability, _writingFor(capability, modelId));
    } finally {
      _busy.remove(capability);
    }
  }

  Future<bool> _verify(
    LocalCapability capability,
    LlmModelManifest? writing,
  ) async {
    final valid = capability == LocalCapability.transcription
        ? await speechInstaller.isInstalled(speech, speechDirectory)
        : await writingInstaller.isInstalled(
            writing!,
            _writingDirectory(writing),
          );
    if (valid) {
      await _saveRegistration(capability, writing);
    } else {
      final registration = _registrationFile(capability, writing);
      if (await registration.exists()) await registration.delete();
    }
    return valid;
  }

  @override
  Stream<LocalModelProgress> install(
    LocalCapability capability, {
    String? modelId,
  }) {
    final writing = _writingFor(capability, modelId);
    return Stream<LocalModelProgress>.multi((controller) async {
      try {
        _claim(capability);
      } on StateError catch (error, stack) {
        controller.addError(error, stack);
        controller.close();
        return;
      }
      void emit(LocalModelProgress progress) => controller.addSync(progress);
      try {
        if (await _quickPresent(capability, writing)) {
          emit(
            LocalModelProgress(
              capability: capability,
              status: LocalCapabilityStatus.ready,
              stage: LocalModelProgressStage.verifying,
              fraction: 1,
            ),
          );
          return;
        }
        emit(
          LocalModelProgress(
            capability: capability,
            status: LocalCapabilityStatus.installing,
            stage: LocalModelProgressStage.preparing,
          ),
        );
        try {
          if (capability == LocalCapability.transcription) {
            await speechInstaller.install(
              speech,
              speechDirectory,
              onProgress: (p) => emit(
                LocalModelProgress(
                  capability: capability,
                  status: LocalCapabilityStatus.installing,
                  stage: _stage(p.stage),
                  fraction: p.fraction,
                  receivedBytes: p.received,
                  totalBytes: p.total > 0 ? p.total : null,
                ),
              ),
            );
          } else {
            await writingInstaller.install(
              writing!,
              _writingDirectory(writing),
              onProgress: (p) => emit(
                LocalModelProgress(
                  capability: capability,
                  status: LocalCapabilityStatus.installing,
                  stage: _stage(p.stage),
                  fraction: p.fraction,
                  receivedBytes: p.received,
                  totalBytes: p.total > 0 ? p.total : null,
                ),
              ),
            );
          }
          if (!await _verify(capability, writing)) {
            throw const FormatException(
              'La verificación del modelo instalado falló.',
            );
          }
          emit(
            LocalModelProgress(
              capability: capability,
              status: LocalCapabilityStatus.ready,
              stage: LocalModelProgressStage.installing,
              fraction: 1,
            ),
          );
        } catch (error, stack) {
          emit(
            LocalModelProgress(
              capability: capability,
              status: LocalCapabilityStatus.failed,
              stage: LocalModelProgressStage.installing,
            ),
          );
          controller.addError(error, stack);
        }
      } finally {
        _busy.remove(capability);
        controller.close();
      }
    });
  }

  LocalModelProgressStage _stage(String value) => switch (value) {
    'descargando' => LocalModelProgressStage.downloading,
    'verificando' => LocalModelProgressStage.verifying,
    'descomprimiendo' || 'extrayendo' => LocalModelProgressStage.extracting,
    _ => LocalModelProgressStage.installing,
  };

  @override
  Future<void> clean(LocalCapability capability, {String? modelId}) async {
    _claim(capability);
    try {
      final writing = _writingFor(capability, modelId);
      if (capability == LocalCapability.transcription) {
        for (final part in speech.files) {
          final file = File(
            '${speechDirectory.path}${Platform.pathSeparator}${part.name}',
          );
          if (await file.exists()) await file.delete();
        }
        await _deleteTemporary(
          File(
            '${speechDirectory.path}${Platform.pathSeparator}${speech.id}.tar.bz2',
          ),
        );
        await _deleteTemporary(
          File(
            '${speechDirectory.path}${Platform.pathSeparator}${speech.id}.tar.bz2.tar',
          ),
        );
      } else {
        await writingInstaller.remove(writing!, _writingDirectory(writing));
        await _deleteTemporary(
          File(
            '${_writingDirectory(writing).path}${Platform.pathSeparator}${writing.fileName}.part',
          ),
        );
      }
      final registration = _registrationFile(capability, writing);
      if (await registration.exists()) await registration.delete();
    } finally {
      _busy.remove(capability);
    }
  }

  LlmModelManifest? _writingFor(LocalCapability capability, String? modelId) {
    if (capability == LocalCapability.transcription) return null;
    if (modelId == null) return writing;
    return writingModels.where((model) => model.id == modelId).firstOrNull ??
        (writing.id == modelId ? writing : null) ??
        (throw ArgumentError.value(modelId, 'modelId', 'Unknown GGUF model'));
  }

  void _claim(LocalCapability capability) {
    if (!_busy.add(capability)) {
      throw StateError('Ya existe una operación para este modelo.');
    }
  }

  Future<void> _deleteTemporary(File file) async {
    if (await file.exists()) await file.delete();
  }
}
