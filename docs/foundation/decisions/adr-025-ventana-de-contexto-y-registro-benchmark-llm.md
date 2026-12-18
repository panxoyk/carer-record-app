# ADR-025: Ventana de contexto y registro de benchmark LLM en Android

- Estado: Aceptada
- Fecha: 2026-12-15
- Alcance: parámetros del catálogo GGUF y captura local de métricas de inferencia y ciclo de modelo en el Galaxy S24 FE
- Relación: complementa ADR-017/018/021 y la estrategia de evaluación de `llm-test`

## Contexto

El baseline Qwen3 estaba configurado con 2.048 tokens de contexto y 512 tokens de salida. El resumen de periodo reserva además 32 tokens y mide el prompt de chat completo; por tanto, solo podía admitir hasta 1.504 tokens de entrada. El S24 FE es el único dispositivo de prueba y todavía se necesita un registro repetible de recursos y resultado para cada inferencia, sin conservar contenido de las entradas.

## Decisión

1. Las cuatro variantes del catálogo (Qwen3-1.7B, Nanbeige4.3-3B, LFM3-1.7B y Llama-3.2-3B) y el manifiesto activo usan `context_size: 8192`, `max_tokens: 1024` y cuatro hilos. La configuración común facilita comparar los modelos con el mismo presupuesto de contexto/salida; no implica que todos puedan sostener ese contexto en el dispositivo. El formato de cuantización compartido de la matriz se decide por separado en [ADR-026](adr-026-matriz-llm-q4-k-m.md). La política del resumen sigue exigiendo `prompt_tokens + max_tokens + 32 <= min(manifest_context, engine_context)`. Si el motor aplica los 8.192 tokens, el límite teórico del prompt renderizado es 7.136 tokens. Esto amplía el presupuesto, pero no garantiza que toda hospitalización quepa ni autoriza recortar fuentes.
2. El registro es opt-in mediante `--dart-define=CRA_LLM_BENCHMARK=true`; registra cada intento de inferencia, incluidos fallos y rechazos por presupuesto, y operaciones explícitas de descarga y carga inicial de modelos. Solo funciona en builds Android debug y en un Galaxy S24 FE identificado como `SM-S721`.
3. Android conserva un diario JSONL privado en `files/llm-benchmark/events.jsonl`. Para cada operación se escriben eventos de inicio, muestras cada segundo y cierre. Se registran modelo/runtime/configuración, tarea y versión de prompt, cantidad de caracteres, tokens de entrada y salida cuando el runtime los expone, TTFT, duración de generación y tokens/s, resultado/código, longitud de salida, versión del dispositivo/SO, PSS del proceso, RAM total/disponible, tiempo y porcentaje de CPU del proceso, temperatura de batería, nivel/carga, estado térmico y energía de batería cuando puede medirse. También se muestrean temperaturas directas de CPU/SoC, GPU y NPU, y utilización GPU/NPU, cada una con estado de disponibilidad y fuente. Las muestras incrementales conservan evidencia de una operación interrumpida por cierre u OOM.
4. El diario no contiene prompts, respuestas, UUID de paciente/hospitalización, identificadores de sesión ni texto clínico; permanece en el sandbox y no se sincroniza. `pnpm llm:benchmark:export` exporta desde el Galaxy S24 FE y agrega o actualiza registros por `run_id` en `memoria/evidencia/llm-benchmark/runs.jsonl`. La evidencia exportada se conserva hasta borrado explícito del archivo o de los datos locales de la app; no hay rotación automática.
5. `output_tokens` y `ttft_ms` usan `LlamaGenerationUsage` cuando el backend lo informa; si TTFT no está ahí, se conserva el tiempo observado por el cliente hasta el primer fragmento visible y se etiqueta su fuente. `generation_duration_ms` usa la duración del runtime o, si falta, el tiempo de pared de la generación. `tokens_per_second` es `output_tokens / generation_duration_ms`, por lo que incluye TTFT. Si falta el conteo real de tokens, estas métricas se dejan nulas.
6. `energy_consumed_mwh` corresponde al consumo neto de batería del dispositivo durante la operación, no a energía atribuible solo al proceso CRA. Se obtiene de la diferencia de `BATTERY_PROPERTY_ENERGY_COUNTER` o, si no está disponible, de una integración estimada de corriente de descarga y voltaje. Si ninguno permite un delta positivo, se registra como no disponible; el nivel porcentual no se convierte en energía.
7. Las temperaturas directas se buscan en zonas térmicas sysfs identificadas como CPU/SoC/AP, GPU o NPU. Utilización de aceleradores se obtiene de contadores devfreq accesibles y, para GPU, de `gpu_busy_percentage` cuando existe. Android/vendor puede restringir estas lecturas; cada campo incluye estado disponible/no disponible y no se sustituye por una estimación. La temperatura de batería y `thermal_status` se conservan como medidas distintas.
8. `download_duration_ms` mide la transferencia completa del archivo y escritura local; verificación SHA-256 y duración total de instalación se informan aparte. `load_duration_ms` mide la carga nativa (`LlamaEngine.setModel`), incluida la verificación que realice el runtime.
9. El registro de debug sirve para el piloto técnico y hace mediciones ligeras durante la inferencia; sus resultados deben etiquetarse con variante de build e instrumentación. No constituyen resultados experimentales hasta ejecutar el protocolo, ni validación clínica. Solo se usan entradas sintéticas.

## Consecuencias

- Todas las variantes pueden admitir prompts considerablemente mayores, con consumo potencial de memoria y latencia distintos que deben medirse por modelo en el S24 FE antes de fijar conclusiones. ADR-026 sustituye BF16 y Q4_1 por Q4_K_M para todas las opciones; el formato común no iguala arquitecturas, cantidad de parámetros ni tamaño de pesos.
- Cada intento de inferencia y operación de modelo queda asociado a una traza local exportable, incluso si el proceso termina antes del cierre normal.
- Las métricas de energía y aceleradores son de dispositivo/sistema y no aíslan el consumo o actividad atribuible al modelo. Los sensores térmicos y contadores pueden no estar expuestos por Android/vendor.
- La exportación manual permite preservar evidencia fuera del sandbox y evita duplicados al repetir el comando.
- Siguen pendientes las corridas nativas, la comparación de modelos, las condiciones/repeticiones definitivas y el análisis estadístico.

## Evidencia de implementación

- `app/assets/llm_model_manifest.json` y `app/assets/llm_model_catalog.json` fijan los parámetros del baseline.
- `app/lib/domains/on_device_ai/data/llm_benchmark_recorder.dart`, `app/lib/domains/on_device_ai/data/llama_gguf_synthesis_provider.dart`, `app/lib/domains/on_device_ai/data/llm_model_installer.dart` y `app/android/app/src/main/kotlin/io/carerrecord/carer_record_app/LlmBenchmarkRecorder.kt` implementan la instrumentación opt-in.
- `scripts/llm-benchmark.mjs` exporta y agrupa el diario; sus pruebas cubren deduplicación, validación de dispositivo y corridas interrumpidas.
- `docs/foundation/11-testing-validation.md` describe los comandos y el significado de las mediciones.
