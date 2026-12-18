# Carer Record

Prototipo Flutter de contexto clínico e integración para hospitalización. Usa solo datos sintéticos; nunca ingreses datos clínicos reales. La [fundación](docs/foundation/README.md) define alcance y dirección.

## Requisitos

- Node.js 22.9+, pnpm 12.18.0 y Deno 2.9.6.
- Docker Desktop iniciado.
- FVM y Flutter 3.47.7 (`app/.fvmrc`).
- Android Studio/emulador o, en macOS, Xcode, iOS Simulator y CocoaPods.

## Primera instalación

Ejecuta desde la raíz:

```sh
pnpm install --frozen-lockfile
cd app && fvm install && cd ..
cp .env.example .env
pnpm exec supabase start
```

En la salida de Supabase, copia la clave anon/publishable a `SUPABASE_PUBLISHABLE_KEY`; nunca uses la Service Role Key. `SUPABASE_LOCAL_URL` usa `http://127.0.0.1:54321`.

| Dispositivo      | `SUPABASE_URL`           |
| ---------------- | ------------------------ |
| Android Emulator | `http://10.0.2.2:54321`  |
| iOS Simulator    | `http://127.0.0.1:54321` |

Solo en la primera instalación o para descartar la base local: `pnpm db:reset` (borra y recrea sus datos).

## Ejecutar (Docker Desktop y emulador/simulador abiertos)

```sh
pnpm env:up
```

Deja este comando ejecutándose en una terminal: inicia/reutiliza Supabase y HAPI, aplica el bootstrap/sync sintético y sirve `clinical-record`. En otra terminal:

```sh
pnpm app:run
```

## Modelos en el dispositivo

El dictado de hitos y la mejora de redacción se ejecutan dentro del teléfono, así que los pesos **no están en el repositorio**. El primer arranque ofrece `sherpa-onnx-whisper-base` (int8, Apache/MIT) y deja seleccionado Qwen3-1.7B-Q4_K_M (~1,11 GB). Hay tres alternativas de redacción con descarga individual: Nanbeige4.3-3B-Q4_K_M (~2,79 GB), Liquid LFM3-1.7B-Q4_K_M (~1,10 GB) y Llama-3.2-3B-Instruct-Q4_K_M (~2,02 GB). Las cuatro opciones usan el mismo formato de cuantización para controlar esa variable; arquitectura y tamaño del modelo siguen siendo distintos (ADR-026). Solo se ejecuta un modelo de redacción a la vez; el modelo activo se conserva entre sesiones.

Lo que sí está versionado son los manifiestos `app/assets/asr_model_manifest.json`, `app/assets/llm_model_manifest.json` y el catálogo `app/assets/llm_model_catalog.json`. Cada opción fija su repositorio/revisión, licencia, runtime, tamaño y SHA-256. La app usa `llamadart` 0.28.0 con llama.cpp 1.1.1 para las arquitecturas declaradas.

Qué hace la app con ellos:

- En el **primer arranque** se abre la pantalla «Preparar el dispositivo» y descarga dictado y el modelo de redacción activo (Qwen3 por defecto); las otras opciones se descargan una por una desde esa pantalla o desde Ajustes.
- Cada descarga se verifica por `sha256` antes de usarse; si no coincide, el instalador borra lo descargado y reintenta.
- Los pesos quedan en el directorio privado de soporte de la app (`files/asr` y `files/llm` en Android; cada alternativa tiene su propio directorio), fuera del APK.
- En los arranques siguientes solo se comprueba el tamaño de los archivos: hashear 1,3 GB en cada inicio costaría más que la propia descarga.
- La pantalla se puede saltar. Sin modelos, la bitácora sigue funcionando: solo desaparecen el hito dictado y la ayuda a redactar (ADR-016 y ADR-017).

Necesitas ~1,3 GB libres para el conjunto inicial; las alternativas requieren espacio adicional según sus tamaños. Las cuatro variantes quedan configuradas con ventana de contexto de 8192 tokens y máximo de salida de 1024. La carga de memoria y el rendimiento deben medirse en el S24 FE para cada modelo. La descarga e inferencia local no envían texto clínico. La publicación confirmada requiere conexión.

### Medir corridas LLM en el Galaxy S24 FE

Para el piloto, el logger por inferencia se activa solo en Android debug y únicamente en el Galaxy S24 FE. Lista el serial con `adb devices -l`, inicia la app con `--dart-define=CRA_LLM_BENCHMARK=true` y usa una tarea sintética de la aplicación:

```sh
pnpm app:run -- -d <serial-del-S24-FE> --dart-define=CRA_LLM_BENCHMARK=true
pnpm llm:benchmark:export -- --device <serial-del-S24-FE>
```

El exportador agrega inferencias y operaciones de descarga/carga a `memoria/evidencia/llm-benchmark/runs.jsonl`. El diario local conserva configuración y métricas (PSS/RAM, CPU, tokens de salida, TTFT, tokens/s, energía de batería y sensores térmicos/GPU/NPU cuando están disponibles), nunca prompts, respuestas ni IDs clínicos. Energía y aceleradores son métricas de dispositivo, no atribuibles solo al modelo; las lecturas restringidas quedan marcadas no disponibles. Protocolo y límites: [ADR-025](docs/foundation/decisions/adr-025-ventana-de-contexto-y-registro-benchmark-llm.md) y [estrategia de validación](docs/foundation/11-testing-validation.md#instrumentación-de-benchmark-llm-en-android).

## HAPI FHIR de demostración

HAPI es un servidor REST FHIR separado del backend clínico de CRA. En un build **debug** de la app puedes abrir **Ajustes → Diagnóstico local (debug) → HAPI FHIR · datos sintéticos**: CRA consulta `CapabilityStatement` y un `Bundle` de `Patient` y muestra los fixtures conocidos. Esta vista es de solo lectura, está limitada a loopback y a los IDs sintéticos del fixture; no importa, guarda ni asocia esos recursos con pacientes de Supabase. En el equipo anfitrión, abre [`http://127.0.0.1:8080/fhir/metadata`](http://127.0.0.1:8080/fhir/metadata) o [`http://127.0.0.1:8080/fhir/Patient?_count=5`](http://127.0.0.1:8080/fhir/Patient?_count=5) para inspeccionar la API directamente. La base es `http://127.0.0.1:8080/fhir`.

Para consultar esos endpoints desde el teléfono con ADB (USB o Wi-Fi), crea el puente y abre la misma URL en el navegador del teléfono:

```bash
adb reverse tcp:8080 tcp:8080
```

El visor debug es independiente de la ficha clínica autorizada. Esta última usa el gateway `clinical-record`, que valida el acceso al episodio antes de consultar los recursos FHIR; `pnpm env:up` carga el fixture sintético y sincroniza los vínculos. El visor de diagnóstico solo presenta `metadata` y pacientes, y no importa ni persiste recursos.

## Ejecutar en simulador o emulador

### iOS Simulator

Abre el simulador desde Xcode (`Xcode > Open Developer Tool > Simulator`) o:

```bash
xcrun simctl list devices available
open -a Simulator
```

Selecciona un dispositivo iniciado y usa su UDID para lanzar la app:

```bash
pnpm app:run -- -d <SIMULATOR_UDID>
```

Para iOS Simulator, conserva `SUPABASE_URL=http://127.0.0.1:54321`: el simulador puede acceder al servidor local del Mac mediante loopback.

### Emulador Android

Inicia un emulador desde Android Studio y ejecuta:

```bash
pnpm app:run
```

`app:run` solo inicia Flutter y acepta sus argumentos habituales, por ejemplo `pnpm app:run -- --release`. Al terminar Flutter, los servicios siguen activos. `Ctrl+C` en la terminal de `env:up` detiene únicamente el gateway; los contenedores permanecen activos. Para detener servicios desde otra terminal usa `pnpm env:stop`; conserva los volúmenes. El HAPI legado sin el volumen H2 esperado se rechaza sin detenerlo. `pnpm db:stop` y `pnpm fhir:down` siguen disponibles para operaciones individuales.

## Demo

- Administrador: `admin@example.test` / `ChangeMe123!`.
- Otras cuentas sintéticas: [Supabase, seed y cuentas](supabase/README.md).

## Dónde encontrar cada cosa

| Ruta                                                | Contenido                                             |
| --------------------------------------------------- | ----------------------------------------------------- |
| [`app/`](app/README.md)                             | Flutter, plataformas y modelos locales                |
| [`supabase/`](supabase/README.md)                   | Configuración, migraciones, seed y RLS                |
| [`scripts/`](scripts/README.md)                     | Utilidades, comandos y pruebas por capa               |
| [`scripts/fhir-sync/`](scripts/fhir-sync/README.md) | Sincronización estructural FHIR                       |
| [`docker/hapi-fhir/`](docker/hapi-fhir/README.md)   | HAPI FHIR de demostración                             |
| [`docs/`](docs/README.md)                           | Índice de guías y documentación                       |
| [`docs/foundation/`](docs/foundation/README.md)     | Fuente canónica de alcance, arquitectura y decisiones |
