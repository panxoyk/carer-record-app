# Revisión comparativa — resumen de período en Galaxy S24 FE

Fecha de la corrida: 2026-12-15/16. Dispositivo: Samsung Galaxy S24 FE (SM-S721B), Android 17/API 37, parche 2026-10-05, build `CP2A.260605.016.S721BXXUFEZJ6`. Runtime: `llamadart` 0.28.0 / llama.cpp 1.1.1, cuatro hilos, contexto 8192, salida máxima 1024 tokens, cuantización Q4_K_M (ADR-025/ADR-026). Build Android debug con logger opt-in `CRA_LLM_BENCHMARK=true`.

> Actualización 2026-12-17: se agregaron las corridas exploratorias **Qwen3 1.7B UD-Q2_K_XL con y sin razonamiento** (secciones propias al final) para aislar el impacto de la cuantización Q2 del overhead del monólogo interno. La matriz congelada Q4_K_M del PLAN queda intacta; ambas corridas son pilotos exploratorios con deadline extendido solo para benchmark. El corpus de resúmenes para anotación (`resumenes/resumenes-anotacion.md`) reúne 87 fichas: 52 de las variantes Q4_K_M (incluidas 3 filas de Qwen de pruebas manuales previas), 18 de Q2 con razonamiento y 17 de Q2 sin razonamiento.

## Alcance y condiciones

- Tarea: resumen de período (`periodSummary`) sobre 20 casos sintéticos (pacientes sintéticos del entorno local), mismo intervalo **11–22 de octubre de 2026** (`America/Santiago`) en todas las corridas.
- Plazo de inferencia de producción sin modificar: **3 minutos**. Los intentos que lo exceden se registran como `synthesis_timeout` y, con `-SkipFailures`, el caso queda `case_skipped` y el lote continúa. No se reintentó más allá del contrato.
- Reintentos automáticos (máx. 2) solo para fallos transitorios (`synthesis_incomplete_output`, timeouts), conservando el rango de fechas ya aplicado.
- El diario no contiene prompts, respuestas ni identificadores de pacientes (verificado en la exportación).
- Evidencia cruda: `runs.jsonl` (171 registros exportados con `pnpm llm:benchmark:export --device 192.168.100.140:34323`, con su lógica de plegado de eventos `run_start`/`sample`/`run_end`; 149 corresponden a `periodSummary`, de los cuales 90 terminaron en éxito).
- Persistencia verificada en Supabase (`public.period_summaries`): Qwen 20 filas, LFM3 20 filas, Llama 9 filas del intervalo 11–22/10 (las 3 filas extra de Qwen con ventanas de noviembre son de pruebas manuales previas, no de este lote).

## Resultados por modelo

| Modelo                       | Intentos | Éxitos | Fallos dominantes                                                       | tokens/s (min–max, media) | TTFT s (min–max, media) | Duración s (media) | Salida (tokens, media) | Energía mWh (media) |
| ---------------------------- | -------: | -----: | ----------------------------------------------------------------------- | ------------------------- | ----------------------- | -----------------: | ---------------------: | ------------------: |
| Qwen3 1.7B Q4_K_M            |       21 |  20/20 | 1 `synthesis_cancelled` (reintentado)                                   | 1,1–2,7 (1,8)             | 62–91 (79)              |                 99 |                    183 |           95 (n=17) |
| Liquid LFM3 1.7B Q4_K_M      |       26 |  20/20 | 5 `synthesis_incomplete_output`, 1 `synthesis_cancelled`                | 5,8–10,3 (7,7)            | 32–55 (45)              |                 98 |                    755 |                 155 |
| Llama 3.2 3B Instruct Q4_K_M |       54 |   9/20 | 42 `synthesis_timeout`, 2 `synthesis_cancelled`, 1 `process_terminated` | 1,7–2,5 (2,1)             | 90–122 (104)            |                155 |                    323 |           221 (n=8) |
| Nanbeige 4.3 3B Q4_K_M       |        2 |   0/20 | 1 `synthesis_timeout`, 1 `process_terminated`                           | —                         | —                       |                  — |                      — |                   — |

Notas:

- **Qwen3 1.7B**: completó los 20 casos dentro del plazo; un caso falló por cancelación y se recuperó con reintento automático. Es el baseline actual del manifiesto.
- **LFM3 1.7B**: completó los 20 casos; cinco intentos iniciales agotaron la salida máxima (1024 tokens) y se recuperaron con reintentos (`synthesis_incomplete_output`). Genera salidas más largas (~755 tokens de media) a mayor velocidad (7,7 t/s) y menor TTFT que Qwen.
- **Llama 3.2 3B**: solo 9 de 20 casos terminaron dentro del plazo de 3 min. TTFT típico 90–122 s y ~2,1 t/s: la mayoría de los casos excede el plazo y queda `case_skipped` documentado. Los éxitos persistieron (9 filas). Un intento terminó con `process_terminated` (Android mató el proceso durante la carga del modelo).
- **Nanbeige 4.3 3B**: no completó ningún intento; el primer intento agotó el plazo de 3 min y el segundo terminó con `process_terminated` durante la carga. La corrida se interrumpió tras dos intentos, sin evaluar los 20 casos; el resultado demuestra indisponibilidad en esa ejecución, no un rendimiento comparable de 0/20 frente a las demás configuraciones.

## Casos confirmados con Llama 3.2

Héctor Vega, Facundo Valdés, Joaquín Salinas, Lucía Paredes, Karina Pino, Nicolás Leiva, Leonardo Jara, Olivia Carrasco y Mariana Bustos (9 casos). Todos con persistencia verificada.

## Casos omitidos por timeout (Llama 3.2)

Catalina Sepúlveda, Amalia Riquelme, Camila Núñez, Gabriela Orellana, Diego Mardones, Javier López, Isidora Figueroa, Elisa Contreras, Hernán Cifuentes, Benjamín Arancibia y Mercedes Alvarado (11 casos; cada uno con al menos un intento `synthesis_timeout` registrado en el diario).

## Observaciones de operación

- El teléfono se bloqueó repetidamente durante las corridas por batería baja sin cargador (llegó a 22%); `stay_on_while_plugged_in` no aplica sin cable. Se elevó el timeout de pantalla a 2 h solo durante la corrida y se restauró a 10 min al terminar.
- El túnel ADB reverso hacia Supabase local (`tcp:54321`) cayó en dos ocasiones y provocó sesión inválida (“cuenta suspendida”); se restauró con `adb reverse tcp:54321`.
- Sensores GPU/NPU/SoC no disponibles en el dispositivo; la energía se estima por integración de corriente/voltaje cuando hay lectura útil.
- El manifiesto del repositorio sigue apuntando a Qwen; no se modificó código de producción. Llama 3.2 quedó como modelo activo en el dispositivo durante la corrida.

## Corrida exploratoria Q2 + razonamiento (Qwen3 1.7B UD-Q2_K_XL)

Fecha: 2026-12-16 (tarde). Modelo: `qwen3-1.7b-ud-q2_k_xl` (UD-Q2_K_XL, 797 866 560 bytes, SHA-256 `4a765429…f5f`), quinta entrada del catálogo; las cuatro entradas Q4_K_M de producción quedaron intactas. Build debug con `CRA_LLM_BENCHMARK=true`, `CRA_LLM_REASONING=true` y `CRA_LLM_BENCHMARK_TIMEOUT_MINUTES=10`: el deadline de 3 min de producción sigue vigente en código; el override de 10 min solo aplica en builds de benchmark (flag dedicado, con test de regresión del default).

Condiciones: mismos 20 casos sintéticos e intervalo 11–22/10/2026 (`America/Santiago`); `-SkipFailures`; reintentos automáticos (máx. 2) conservando el rango de fechas; teléfono cargando durante la corrida.

| Métrica                                 | Q2 + razonamiento (n=18) | Referencia Q4_K_M sin razonamiento (n=20) |
| --------------------------------------- | ------------------------ | ----------------------------------------- |
| Éxitos                                  | 18/20 (2 `case_skipped`) | 20/20                                     |
| TTFT s (min–max, media)                 | 229–286 (266)            | 62–91 (79)                                |
| Duración s (min–max, media)             | 260–321 (294)            | 80–123 (99)                               |
| Salida (tokens, min–max, media)         | 90–247 (180)             | 95–283 (183)                              |
| tokens/s (output/duración total, media) | 0,62                     | 1,85                                      |

Fallos:

- **2 `case_skipped`** (Javier López, Mercedes Alvarado): primer intento con `synthesis_cancelled` a ~316–323 s (la app canceló la generación en curso; sin error de Flutter en logcat), y el reintento no encontró el estado de error en UI ("Retryable error state was not visible"). El lote continuó según `-SkipFailures`.
- Los dos timeouts iniciales (`synthesis_timeout` a 180 s, build con deadline de 3 min) corresponden al diagnóstico previo a esta corrida y también quedaron exportados en `runs.jsonl`.

Hallazgos:

- **El TTFT creció ~190 s respecto del baseline Q4_K_M sin razonamiento** (266 s vs 79 s de media), con velocidad de decodificación y tamaño de respuesta comparables. En esta corrida la captura del texto del razonamiento **no se obtuvo** (`completion.thinking` llegó vacío pese a `enableThinking=true`); la atribución causal de ese incremento se resolvió después y se detalla en el punto siguiente y en la corrida sin razonamiento.
- **Diagnóstico completado (2026-12-16)**: build instrumentado con `CRA_LLM_DEBUG_LOGGING=true` confirma que el template de Qwen3 en el GGUF Q2_K_XL **no emite tags ``cuando `enable_thinking=true`**. El template solo renderiza un prefill`` cuando `enable_thinking=false` (para forzar "no pensar"). Con thinking habilitado, el prompt termina con `` sin prefill, y el modelo Q2_K_XL no externaliza su razonamiento en tags — el TTFT de 268 s es procesamiento interno, pero la salida son solo tokens de respuesta (160 tokens en el caso de prueba, `reasoningChars=0`). Esto es una limitación conocida de cuantizaciones agresivas: el modelo pierde la capacidad de seguir formatos de salida complejos como los tags de razonamiento.
- **Ningún caso cupo en el plazo de producción de 3 min**: la duración mínima fue 260 s (> 180 s). El deadline extendido de 10 min fue lo que permitió completar el lote.
- Persistencia verificada: **18 filas nuevas** en `public.period_summaries` (ventana de las últimas 3 h al exportar), una por caso exitoso.
- Exportación: `runs.jsonl` +24 registros Q2 (18 éxitos, 4 errores, 2 operaciones de carga); resúmenes incorporados al corpus de anotación (87 fichas totales en `resumenes/resumenes-anotacion.md`, incluidas las 17 de la corrida sin razonamiento).

## Corrida exploratoria Q2 sin razonamiento (Qwen3 1.7B UD-Q2_K_XL)

Fecha: 2026-12-17 (madrugada). Modelo: `qwen3-1.7b-ud-q2_k_xl` (UD-Q2_K_XL, 797 866 560 bytes, SHA-256 `4a765429…f5f`). Build debug con `CRA_LLM_BENCHMARK=true` y `CRA_LLM_BENCHMARK_TIMEOUT_MINUTES=10`, **sin** `CRA_LLM_REASONING` (default `false`): el objetivo es aislar el impacto de la cuantización Q2 del overhead del monólogo interno de razonamiento.

Condiciones: mismos 20 casos sintéticos e intervalo 11–22/10/2026 (`America/Santiago`); `-SkipFailures`; reintentos automáticos (máx. 2) conservando el rango de fechas; teléfono cargando durante la corrida.

| Métrica                                 | Q2 sin razonamiento (n=17) | Q2 + razonamiento (n=18) | Referencia Q4_K_M sin razonamiento (n=20) |
| --------------------------------------- | -------------------------- | ------------------------ | ----------------------------------------- |
| Éxitos                                  | 17/20 (3 no completados)   | 18/20 (2 `case_skipped`) | 20/20                                     |
| TTFT s (min–max, media)                 | 172–261 (236)              | 229–286 (266)            | 62–91 (79)                                |
| Duración s (min–max, media)             | 185–286 (259)              | 260–321 (294)            | 80–123 (99)                               |
| Salida (tokens, min–max, media)         | 90–281 (161)               | 90–247 (180)             | 95–283 (183)                              |
| tokens/s (output/duración total, media) | 0,63                       | 0,62                     | 1,85                                      |

Fallos:

- **3 casos no completados** (Benjamín Arancibia, Hernán Cifuentes y Mercedes Alvarado): el script falló repetidamente en la navegación de UI y el teléfono se bloqueó durante la corrida (batería baja sin cargador al inicio), lo que interrumpió la ejecución. Tras desbloquear el equipo y reiniciar la app, el lote se reanudó con la lista de procesados hasta completar 17 casos, con persistencia verificada en Supabase.

Hallazgos:

- **El TTFT alto es principalmente de la configuración Q2, no del razonamiento**: Q2 sin razonamiento tiene TTFT medio de 236 s frente a 266 s con razonamiento (diferencia de 30 s); ambos están ~3x por encima del baseline Q4_K_M (79 s). La mayor parte del incremento se mantiene sin monólogo interno, por lo que se atribuye a la configuración Q2_K_XL (~2.5 bits/peso) en este runtime, y no al razonamiento.
- **La duración total también es similar**: 259 s sin razonamiento vs 294 s con razonamiento (diferencia de 35 s). La velocidad de decodificación es comparable (0,63 t/s vs 0,62 t/s).
- **Ningún caso cupo en el plazo de producción de 3 min**: la duración mínima fue 185 s (> 180 s) y la media, 259 s. El deadline extendido de 10 min fue lo que permitió completar el lote.
- Persistencia verificada: **17 filas nuevas** en `public.period_summaries` (ventana de las últimas ~4 h al exportar), una por caso exitoso.
- Exportación: los 17 registros `periodSummary` de esta corrida se incorporaron a `runs.jsonl` con la lógica oficial de plegado de eventos; el diario total reúne 171 registros. Los 17 resúmenes se exportaron al corpus de anotación (87 fichas totales).

Comparación directa Q2 sin razonamiento vs Q4_K_M:

| Métrica        | Q2 sin razonamiento | Q4_K_M | Ratio (Q2/Q4)                          |
| -------------- | ------------------- | ------ | -------------------------------------- |
| TTFT medio     | 236 s               | 79 s   | **2,97x**                              |
| Duración media | 259 s               | 99 s   | **2,61x**                              |
| tokens/s medio | 0,63                | 1,85   | **0,34x** (Q4_K_M es 2,94x más rápido) |

Conclusión: la cuantización Q2_K_XL degrada el rendimiento en ~3x respecto a Q4_K_M, independientemente de que el razonamiento esté habilitado o no. El TTFT alto (236 s de media) se mantiene aun sin razonamiento, por lo que no se atribuye al monólogo interno en esta configuración. Para producción, Q4_K_M sigue siendo la opción recomendada; Q2_K_XL solo sería viable si se requiere reducir el tamaño del modelo a costa de un rendimiento significativamente menor.

## Síntesis

Tabla consolidada de las seis configuraciones ejecutadas (una generación por caso; las corridas Q2 usaron deadline de benchmark de 10 min):

| Configuración                          | Éxitos | TTFT s (media) | Duración s (media) | Salida (tokens, media) | tokens/s (media) |
| -------------------------------------- | -----: | -------------: | -----------------: | ---------------------: | ---------------: |
| Qwen3 1.7B Q4_K_M                      |  20/20 |             79 |                 99 |                    183 |             1,85 |
| Liquid LFM3 1.7B Q4_K_M                |  20/20 |             45 |                 98 |                    755 |             7,71 |
| Llama 3.2 3B Q4_K_M                    |   9/20 |            104 |                155 |                    323 |             2,09 |
| Nanbeige 4.3 3B Q4_K_M                 |   0/20 |              — |                  — |                      — |                — |
| Qwen3 1.7B UD-Q2_K_XL + razonamiento   |  18/20 |            266 |                294 |                    180 |             0,62 |
| Qwen3 1.7B UD-Q2_K_XL sin razonamiento |  17/20 |            236 |                259 |                    161 |             0,63 |

Conclusiones:

- **Dentro del plazo de producción de 3 min solo dos configuraciones completan la totalidad de los casos**: Qwen3 1.7B Q4_K_M y Liquid LFM3 1.7B Q4_K_M. Llama 3.2 3B excede el plazo por TTFT alto (90–122 s) en 11 de 20 casos y Nanbeige 4.3 3B no completó ningún caso bajo el contrato vigente. Los modelos 3B quedan descartados para el resumen de período con este plazo y runtime.
- **Qwen3 Q4_K_M se mantiene como baseline del manifiesto.** LFM3 es más rápido (menor TTFT y ~7,7 t/s) pero genera salidas ~4x más largas (755 tokens de media) y requirió cinco reintentos por `synthesis_incomplete_output`. La elección entre ambos queda pendiente de la evaluación de calidad con el corpus anotado; con la evidencia de rendimiento sola no se declara un ganador.
- **La cuantización Q2_K_XL no es viable bajo el plazo de producción en este dispositivo**: ningún caso cupo en 3 min en ninguna de las dos corridas Q2. Su TTFT medio (236–266 s) es ~3x el de Q4_K_M y se mantiene sin razonamiento, por lo que el costo dominante es de la configuración Q2 en este runtime y no del monólogo interno. Además, el GGUF Q2_K_XL no externaliza razonamiento en tags ``, por lo que el modo de razonamiento visible no aporta trazabilidad en esta cuantización.
- **El presupuesto de tokens de salida interactúa con el modelo**: LFM3 agota los 1024 tokens en una fracción de los intentos iniciales; Qwen3 y Q2 quedan muy por debajo. Cualquier cambio de `max_tokens` requiere reevaluar esa interacción por modelo.
- **Trabajo pendiente antes de afirmar calidad o selección de modelo**: anotación manual de las 87 fichas del corpus (cobertura de hechos, omisiones, afirmaciones sin respaldo, errores semánticos, orden temporal y rúbrica 0–2), repeticiones por caso con orden alternado y control de batería/temperatura según el protocolo formal, y las baterías de las otras dos tareas (mejora de redacción y NER).

## Límites

Estas corridas son un piloto técnico con instrumentación debug, entradas sintéticas y un único dispositivo; no constituyen resultados experimentales del protocolo formal (repeticiones, orden aleatorio, condiciones térmicas/batería controladas) ni validación clínica. Cada caso se ejecutó una sola vez por configuración, por lo que las medias describen esta muestra y no estiman variabilidad entre repeticiones. Las corridas Q2 quedaron incompletas (18/20 y 17/20) por fallos de navegación del script y bloqueos del teléfono; los casos ausentes no son una submuestra aleatoria. Las métricas de energía describen el dispositivo, no consumo atribuible solo al modelo. La comparación de calidad de las salidas (cobertura de hechos, rúbrica) queda pendiente de ejecutar con el corpus anotado. Las corridas Q2 son exploratorias: no alteran la matriz congelada Q4_K_M del PLAN ni el contrato de producción (deadline 3 min, `max_tokens=1024`).
