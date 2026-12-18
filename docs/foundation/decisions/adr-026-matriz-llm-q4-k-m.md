# ADR-026: Cuantización común Q4_K_M en la matriz LLM

- Estado: Aceptada
- Fecha: 2026-12-15
- Alcance: variantes GGUF disponibles para la evaluación local en el Galaxy S24 FE
- Relación: complementa ADR-017 y ADR-025; concreta la matriz candidata descrita en `03-scope.md`

## Contexto

Durante una prueba manual, el usuario observó que Liquid LFM3-1.7B en BF16 iba muy lento con la configuración de inferencia elegida. La observación no proviene de una corrida controlada ni se registra como resultado experimental. El catálogo también mezclaba BF16, Q4_1 y Q4_K_M, por lo que la cuantización variaba entre opciones.

## Decisión

1. Las cuatro opciones instalables se fijan en formato `Q4_K_M`: Qwen3-1.7B, Nanbeige4.3-3B, Liquid LFM3-1.7B y Llama 3.2 3B Instruct.
2. Los archivos quedan fijados por revisión, tamaño y SHA-256:

   | Modelo                | Revisión del repositorio                   | Archivo                             |        Bytes | SHA-256                                                            |
   | --------------------- | ------------------------------------------ | ----------------------------------- | -----------: | ------------------------------------------------------------------ |
   | Qwen3-1.7B            | `d7f544eead698dbd1f15126ef60b45a1e1933222` | `Qwen3-1.7B-Q4_K_M.gguf`            | `1107409472` | `b139949c5bd74937ad8ed8c8cf3d9ffb1e99c866c823204dc42c0d91fa181897` |
   | Nanbeige4.3-3B        | `fe50591c889c2beeb957f0bc39a9bec23783846f` | `Nanbeige4.3-3B-Q4_K_M.gguf`        | `2793675360` | `13e6af49c47760a4f05cb438ca6d0828ff351f937e9f3fd78ae87a54b23c67d8` |
   | Liquid LFM3-1.7B      | `cd0c74c575b5c416f3011b5b4c298077f26ca8c2` | `LFM3-1.7B-Q4_K_M.gguf`             | `1099627808` | `3793e1e6e2266919d6e015287221b41100175a98eddaba92e111aed3b05c93c4` |
   | Llama 3.2 3B Instruct | `e7d0997e49c9cb00d88b4c1a6a16aa894b0bbc31` | `Llama-3.2-3B-Instruct-Q4_K_M.gguf` | `2019377600` | `6c99cc00ae910f6a532a80022cb4bc1939094527a089c29294b841c0bd87f74d` |

3. Las cuatro mantienen los parámetros de ADR-025: contexto 8192, máximo de salida 1024 y cuatro hilos. Las fuentes oficiales fijadas son [Qwen3](https://huggingface.co/unsloth/Qwen3-1.7B-GGUF/tree/d7f544eead698dbd1f15126ef60b45a1e1933222), [Nanbeige4.3](https://huggingface.co/Nanbeige/Nanbeige4.3-3B-GGUF/tree/fe50591c889c2beeb957f0bc39a9bec23783846f), [LFM3](https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF/tree/cd0c74c575b5c416f3011b5b4c298077f26ca8c2) y [Llama 3.2](https://huggingface.co/unsloth/Llama-3.2-3B-Instruct-GGUF/tree/e7d0997e49c9cb00d88b4c1a6a16aa894b0bbc31).
4. El mismo formato de cuantización controla una variable de la matriz, pero no hace equivalentes los modelos: difieren en arquitectura, parámetros, datos de entrenamiento, tokenizador, plantilla de chat y tamaño de pesos. Las comparaciones describirán configuraciones completas y no atribuirán causalmente toda diferencia de salida al nombre del modelo.
5. Qwen3 continúa como selección predeterminada, no como ganador. La selección de variantes para la matriz final y cualquier conclusión requieren pruebas sintéticas repetibles en el Galaxy S24 FE.
6. El identificador y archivo de Liquid pasan de BF16 a Q4_K_M; Llama pasa de Q4_1 a Q4_K_M. El identificador guardado de BF16 deja de coincidir con el catálogo y la selección activa vuelve al Qwen predeterminado hasta que se seleccione otra opción. La descarga BF16 ya presente en el teléfono no se interpreta como Q4 ni se borra automáticamente; la variante nueva se instala y verifica bajo su identificador y directorio propios.

## Consecuencias

- Liquid pasa de 3.466.626.336 a 1.099.627.808 bytes; Llama pasa de 2.093.351.360 a 2.019.377.600 bytes. La instalación Q4 nueva requiere su propia descarga y verificación SHA-256.
- La matriz mantiene tamaños y arquitecturas diferentes; compartir Q4_K_M reduce heterogeneidad de formato, pero no demuestra que la comparación sea justa en todas sus dimensiones.
- La lentitud reportada de BF16 explica el cambio, pero no es evidencia de rendimiento Q4 ni de calidad. Latencia, memoria, estabilidad y calidad permanecen pendientes de medición controlada.

## Evidencia de implementación

- `app/assets/llm_model_catalog.json` fija IDs, archivos, revisiones, tamaños y SHA-256 de las cuatro variantes.
- `app/lib/domains/on_device_ai/presentation/models/model_task.dart` enlaza las opciones Liquid y Llama con los nuevos IDs.
- `app/test/domains/on_device_ai/data/llm_model_catalog_test.dart` comprueba que las cuatro entradas son Q4_K_M y valida los metadatos de los archivos cambiados.
