/// A separately managed on-device model.
enum LocalModel { speech, qwen, nanbeige, lfm3, llama32, qwenQ2 }

extension LocalModelDetails on LocalModel {
  bool get isSpeech => this == LocalModel.speech;

  String? get manifestId => switch (this) {
    LocalModel.speech => null,
    LocalModel.qwen => 'qwen3-1.7b-instruct-q4_k_m',
    LocalModel.nanbeige => 'nanbeige4.3-3b-q4_k_m',
    LocalModel.lfm3 => 'lfm3-1.7b-q4_k_m',
    LocalModel.llama32 => 'llama-3.2-3b-instruct-q4_k_m',
    LocalModel.qwenQ2 => 'qwen3-1.7b-ud-q2_k_xl',
  };
}

/// Where a model task stands right now.
enum ModelStatus { checking, ready, missing, installing, failed }

/// One weight set the app provisions on first run.
///
/// The weights themselves are never in the repository: the app ships manifests
/// that pin origin, licence, version and digests, and pulls the bytes onto the
/// device. Alternatives remain individually downloadable rather than expanding
/// every install to the size of the complete model catalog.
class ModelTask {
  const ModelTask({
    required this.model,
    required this.title,
    required this.purpose,
    required this.version,
    required this.license,
    required this.bytes,
    required this.status,
    this.isActive = false,
    this.fraction,
    this.receivedBytes,
    this.totalBytes,
    this.eta,
    this.stage,
    this.error,
  });

  final LocalModel model;
  final String title;

  /// Plain-language reason the device needs this weight, shown to the clinician.
  final String purpose;
  final String version;
  final String license;
  final int bytes;
  final ModelStatus status;
  final bool isActive;

  /// 0..1 while installing, null when the total size is not yet known.
  final double? fraction;
  final int? receivedBytes;
  final int? totalBytes;
  final Duration? eta;

  /// Coarse phase name reported by the installer, for the progress line.
  final String? stage;
  final String? error;

  ModelTask copyWith({
    ModelStatus? status,
    bool? isActive,
    double? fraction,
    int? receivedBytes,
    int? totalBytes,
    Duration? eta,
    bool clearProgress = false,
    String? stage,
    String? error,
    bool clearError = false,
  }) => ModelTask(
    model: model,
    title: title,
    purpose: purpose,
    version: version,
    license: license,
    bytes: bytes,
    status: status ?? this.status,
    isActive: isActive ?? this.isActive,
    fraction: fraction ?? this.fraction,
    receivedBytes: clearProgress ? null : (receivedBytes ?? this.receivedBytes),
    totalBytes: clearProgress ? null : (totalBytes ?? this.totalBytes),
    eta: clearProgress ? null : (eta ?? this.eta),
    stage: stage ?? (clearProgress ? null : this.stage),
    error: clearError ? null : (error ?? this.error),
  );

  /// Human-readable decimal download size, e.g. `207.6 MB`.
  String get sizeLabel {
    if (bytes >= 1000000000) {
      return '${(bytes / 1000000000).toStringAsFixed(2)} GB';
    }
    return '${(bytes / 1000000).toStringAsFixed(1)} MB';
  }

  String get stageLabel => switch (stage) {
    'descargando' => 'Descargando',
    'verificando' => 'Comprobando descarga',
    'descomprimiendo' => 'Descomprimiendo',
    'extrayendo' => 'Preparando modelos de IA',
    _ => 'Preparando',
  };
}

/// Provisions the on-device weights declared by the shipped manifests.
///
/// This is the only network work in the app: it moves model bytes, never
