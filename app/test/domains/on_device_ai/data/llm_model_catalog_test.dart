import 'package:carer_record_app/domains/on_device_ai/data/llm_model_manifest.dart';
import 'package:carer_record_app/domains/on_device_ai/presentation/models/model_task.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'ships pinned, checksummed choices for the local writing models',
    () async {
      final source = await rootBundle.loadString(
        'assets/llm_model_catalog.json',
      );
      final models = LlmModelManifest.parseCatalog(source);
      final byId = {for (final model in models) model.id: model};

      // The four Q4_K_M production choices plus the exploratory Q2 variant.
      expect(models, hasLength(5));
      expect(
        byId.keys,
        containsAll([
          'qwen3-1.7b-instruct-q4_k_m',
          'nanbeige4.3-3b-q4_k_m',
          'lfm3-1.7b-q4_k_m',
          'llama-3.2-3b-instruct-q4_k_m',
          'qwen3-1.7b-ud-q2_k_xl',
        ]),
      );
      expect(byId.values.every((model) => model.isUsable), isTrue);
      // The production matrix stays Q4_K_M; the exploratory variant is Q2.
      final q4 = byId.values
          .where((model) => model.id != 'qwen3-1.7b-ud-q2_k_xl')
          .toList();
      expect(q4.every((model) => model.quantization == 'Q4_K_M'), isTrue);
      expect(byId['qwen3-1.7b-ud-q2_k_xl']!.quantization, 'UD-Q2_K_XL');

      expect(q4.every((model) => model.contextSize == 8192), isTrue);
      expect(q4.every((model) => model.maxTokens == 1024), isTrue);
      expect(q4.every((model) => model.threads == 4), isTrue);
      final qwen = byId['qwen3-1.7b-instruct-q4_k_m']!;
      final active = LlmModelManifest.parse(
        await rootBundle.loadString('assets/llm_model_manifest.json'),
      );
      expect(active.id, qwen.id);
      expect(active.contextSize, qwen.contextSize);
      expect(active.maxTokens, qwen.maxTokens);

      final lfm3 = byId['lfm3-1.7b-q4_k_m']!;
      expect(lfm3.file, 'LFM3-1.7B-Q4_K_M.gguf');
      expect(lfm3.bytes, 1099627808);
      expect(
        lfm3.sha256,
        '3793e1e6e2266919d6e015287221b41100175a98eddaba92e111aed3b05c93c4',
      );

      final llama32 = byId['llama-3.2-3b-instruct-q4_k_m']!;
      expect(llama32.file, 'Llama-3.2-3B-Instruct-Q4_K_M.gguf');
      expect(llama32.bytes, 2019377600);
      expect(
        llama32.sha256,
        '6c99cc00ae910f6a532a80022cb4bc1939094527a089c29294b841c0bd87f74d',
      );
      expect(LocalModel.lfm3.manifestId, lfm3.id);
      expect(LocalModel.llama32.manifestId, llama32.id);
      expect(LocalModel.qwenQ2.manifestId, byId['qwen3-1.7b-ud-q2_k_xl']!.id);
    },
  );
}
