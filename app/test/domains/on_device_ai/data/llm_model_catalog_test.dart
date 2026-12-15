import 'package:carer_record_app/domains/on_device_ai/data/llm_model_manifest.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'ships pinned, checksummed choices for the four local writing models',
    () async {
      final source = await rootBundle.loadString(
        'assets/llm_model_catalog.json',
      );
      final models = LlmModelManifest.parseCatalog(source);
      final byId = {for (final model in models) model.id: model};

      expect(models, hasLength(4));
      expect(
        byId.keys,
        containsAll([
          'qwen3-1.7b-instruct-q4_k_m',
          'nanbeige4.3-3b-q4_k_m',
          'lfm3-1.7b-bf16',
          'llama-3.2-3b-instruct-q4_1',
        ]),
      );
      expect(byId.values.every((model) => model.isUsable), isTrue);

      final lfm3 = byId['lfm3-1.7b-bf16']!;
      expect(lfm3.file, 'LFM3-1.7B-BF16.gguf');
      expect(lfm3.bytes, 3466626336);

      final llama32 = byId['llama-3.2-3b-instruct-q4_1']!;
      expect(llama32.file, 'Llama-3.2-3B-Instruct-Q4_1.gguf');
      expect(llama32.bytes, 2093351360);
      expect(llama32.quantization, contains('más grande'));
    },
  );
}
