# Preguntas abiertas

## Uso

Una pregunta abierta registra una decisión faltante, no una autorización provisional. Las marcadas **Bloqueante** impiden iniciar el corte o usar datos reales. “Momento de resolución” identifica el gate; no es una fecha comprometida.

## Decisiones ya cerradas

Las siguientes preguntas se resolvieron durante la fundación y no se mantienen como bloqueantes:

| Tema                    | Decisión                                                                                                                                                                                                 |
| ----------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Modelo de permisos      | Roles por organización sobre catálogo fijo; Personal clínico requiere permiso concreto y asignación asistencial vigente; Admin demo usa permiso reservado y RLS.                                         |
| Excepción Administrador | `clinical.organization.read` reservado solo para el rol seed protegido; RLS evalúa permiso, alcance y tenant, no nombre/ID; no es copiable ni delegable.                                                 |
| Episodios y traslados   | Alta conserva lectura histórica con asignación vigente; cancelación/invalidación deniega; corrección no hereda; traslado mantiene la asignación y la unidad no restringe Personal clínico en demo.       |
| Bootstrap y migración   | Bootstrap crea Administrador sintético; la operación autorizada mantiene al menos uno; cuentas `administrator`, `physician`, `nurse` y `technician` preeistentes tienen tratamiento de upgrade definido. |
| Versión y recursos FHIR | FHIR R4; ocho recursos de dominio y tres de infraestructura definidos en `06-fhir-integration.md`.                                                                                                       |
| Zona horaria            | Instantes UTC y presentación mediante timezone IANA de la organización; se conserva offset/precisión de origen cuando eista.                                                                             |
| Reversión NER           | No existe mapa reversible: nada sale del dispositivo; el mismo autor revisa y confirma el texto.                                                                                                         |
| Síntesis de nota        | La síntesis es local; el mismo autor revisa y confirma. ADR-017 define el contrato vigente.                                                                                                              |
| Outbox inicial          | La cola de publicación pendiente continúa siendo local; la implementación de outbox sigue pendiente. No se tokeniza ni se envía texto de contenido.                                                      |
| Turnos                  | Scheduling, RRHH y handoff formal quedan fuera; el resumen usa intervalos explícitos.                                                                                                                    |

## Privacidad, legal y gobernanza

| ID        | Pregunta                                                                                                   | Prioridad  | Responsable a confirmar | Momento de resolución                                                                     |
| --------- | ---------------------------------------------------------------------------------------------------------- | ---------- | ----------------------- | ----------------------------------------------------------------------------------------- |
| Q-PRIV-01 | ¿Qué marco jurídico, roles de tratamiento y base de licitud aplicarían a una eventual prueba con personas? | Bloqueante | Institución/legal       | Antes de cualquier dato real                                                              |
| Q-PRIV-02 | ¿Qué consentimiento o información debe mostrarse para capturar voz propia y de terceros?                   | Bloqueante | Legal/ética/UX          | Antes de V3 con participantes                                                             |
| Q-PRIV-03 | ¿Cuál es el TTL aprobado de audio, transcripción, mapa y resumen, y desde qué evento se cuenta?            | Bloqueante | Privacidad/producto     | Antes de aprobar una política de retención (el valor de 24 h del código no es aprobación) |
| Q-PRIV-04 | ¿Cómo se tratan backups, dispositivos perdidos, reinstalación y borrado remoto?                            | Alta       | Seguridad/móvil         | Antes de datos reales                                                                     |
| Q-PRIV-05 | ¿Qué eventos requieren auditoría y quién puede consultarlos?                                               | Alta       | Seguridad/institución   | Antes de V7                                                                               |
| Q-PRIV-06 | ¿Qué residencia, subprocesadores y no-retención eigiría un proveedor futuro?                               | Bloqueante | Legal/seguridad         | Antes de cambiar restricción sintética                                                    |

## Autorización y datos

| ID        | Pregunta                                                                                                                                                            | Prioridad          | Responsable a confirmar   | Momento de resolución                                                                                                                                                                                                                              |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------ | ------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Q-AUTH-02 | ¿Cómo se invalida una sesión/caché de autorización tras revocación?                                                                                                 | Alta               | Backend/seguridad         | Resuelta en 4.4: providers autoDispose, sin caché persistente, invalidación en entrada/resume/cambio de organización y reconsulta; revocación remota se refleja en la siguiente consulta, sin push. Gates 4.5/5.2 cerrados en demo.                |
| Q-DATA-01 | ¿Qué perfiles o Implementation Guides concretos restringen los recursos FHIR R4 seleccionados?                                                                      | Alta               | Interoperabilidad         | Inicio de V1                                                                                                                                                                                                                                       |
| Q-DATA-02 | ¿Qué sistema identifica pacientes y cómo se resuelven duplicados/conflictos?                                                                                        | Bloqueante         | Datos/clínica             | Diseño de mapping V1                                                                                                                                                                                                                               |
| Q-DATA-04 | ¿Qué pérdidas de mapping FHIR son aceptables y quién las aprueba?                                                                                                   | Alta               | Clínica/interoperabilidad | Criterio de salida V1                                                                                                                                                                                                                              |
| Q-AUTH-03 | ¿Cómo se autoriza la lectura de FHIR desde la app cuando el servidor no aplica RLS (proxy o Edge Function que valide el JWT de Supabase, SMART on FHIR u otra vía)? | Resuelta para demo | Backend/seguridad         | Edge `clinical-record` valida JWT y autorización de episodio (ADR-020, EV-INT-005); despliegue/exposición del HAPI legado sigue bloqueado: runtime escucha `0.0.0.0`, no usar datos reales ni exponer fuera de loopback. RK-031 permanece abierto. |
| Q-DATA-05 | ¿La lectura directa de ADR-019 convive con la ingesta de ADR-004 o la reemplaza, y qué fuente es la verdad de la ficha y de la bitácora?                            | Alta               | Arquitectura/producto     | Antes de V1                                                                                                                                                                                                                                        |
| Q-DATA-06 | ¿Qué estrategia de lectura de la ficha (`$everything` o consultas por tipo), qué tope de recursos y qué latencia son aceptables, y cómo se entrega al modelo local? | Media              | Móvil/investigación       | Con el corte de entrega de la ficha al modelo local                                                                                                                                                                                                |

## Audio, modelos y síntesis

Las preguntas de motor, modelo, procedencia y egreso están resueltas en el corte del 2026-10-12 (ADR-016 y ADR-017) y se detallan en "Preguntas resueltas" más abajo. Solo `Q-NER-01` sigue abierta: depende del spike SP-02 y de la taxonomía de identificadores.

| ID       | Pregunta                                                           | Prioridad  | Responsable a confirmar  | Momento de resolución |
| -------- | ------------------------------------------------------------------ | ---------- | ------------------------ | --------------------- |
| Q-NER-01 | ¿Qué taxonomía de identificadores y umbral por clase se requieren? | Bloqueante | Privacidad/investigación | SP-02                 |

## Preguntas resueltas en el corte ASR/síntesis local (2026-10-12)

La evidencia de código de este corte se documenta en `docs/foundation/appendices/evidence-index.md`; mientras tanto, la evidencia normativa es la ADR indicada.

| ID         | Decisión                                                                                                                                                                                                                                        | Responsable           | Fecha      | Evidencia                                                              |
| ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------- | ---------- | ---------------------------------------------------------------------- |
| Q-ASR-01   | Objetivo Android arm64 e iOS, español (Chile) sobre corpus sintético. Presupuesto: factor de tiempo real por debajo de 1,0 en el dispositivo de referencia, RAM de pico bajo 1,5 GB, batería y temperatura registradas sin umbral comprometido. | Móvil/investigación   | 2026-10-12 | ADR-016; `app/assets/asr_model_manifest.json`                          |
| Q-ASR-02   | Motor `sherpa_onnx` 1.13.8 (Apache-2.0) con modelo español de licencia verificada, distribuido con versión y checksum en manifiesto versionado; los pesos no se commitean.                                                                      | Investigación/legal   | 2026-10-12 | ADR-016; `app/lib/domains/on_device_ai/data/sherpa_asr_engine.dart`    |
| Q-NER-02   | Sin objeto: con ADR-017 no hay mapa token-valor que cifrar porque nada sale del dispositivo. Los artefactos de dictado usan el almacenamiento seguro de la plataforma y se purgan al confirmar, descartar o expirar.                            | Seguridad/móvil       | 2026-10-12 | ADR-017; `app/lib/domains/context_note/data/draft_vault.dart`          |
| Q-AI-01    | Salida estructurada cuando el modelo la soporte; límites por caso de uso (hito hasta 20000 caracteres, resumen de periodo por intervalo) y códigos de error estables en el puerto `SynthesisProvider`.                                          | Clínica/investigación | 2026-10-12 | ADR-017; `app/lib/domains/on_device_ai/domain/synthesis_provider.dart` |
| Q-AI-02    | Sin proveedor cloud. Runtime local `llamadart` (llama.cpp) con modelo GGUF de redacción, descarga explícita con progreso y timeout/cancelación controlados por el caso de uso.                                                                  | Investigación/backend | 2026-10-12 | ADR-017; `app/assets/llm_model_manifest.json`                          |
| Q-AI-03    | Deja de ser bloqueante: no hay egreso que verificar en runtime. La garantía es la ausencia de transmisión de texto, comprobable por inspección de red y por pruebas de privacidad.                                                              | Seguridad/backend     | 2026-10-12 | ADR-017; sin `supabase/functions/clinical-summary`                     |
| Q-AUDIO-01 | Sin objeto: no se persiste audio crudo, ni en bucket ni en columna. No hay retención remota que gobernar y RK-028 queda retirado. El audio local existe solo hasta confirmar, descartar o expirar.                                              | Privacidad/producto   | 2026-10-12 | ADR-016; `docs/foundation/appendices/risk-register.md`                 |

## Operación y alcance

| ID         | Pregunta                                                            | Prioridad | Responsable a confirmar | Momento de resolución                                                                                                       |
| ---------- | ------------------------------------------------------------------- | --------- | ----------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| Q-OPS-02   | ¿Qué política de retry, dead-letter y alerta aplica por operación?  | Alta      | Backend/operación       | Diseño de V7                                                                                                                |
| Q-OPS-03   | ¿Dónde se almacenan resultados de benchmarks y por cuánto tiempo?   | Resuelta  | Investigación           | ADR-025: diario privado Android; export JSONL a `memoria/evidencia/llm-benchmark/`; retención hasta borrado explícito local |
| Q-SCOPE-02 | ¿Qué evidencia eacta eige la evaluación académica y en qué formato? | Alta      | Sponsor/investigación   | Antes de V8                                                                                                                 |

El harness `integration:local` restaura baseline antes y en `finally` después, usando únicamente el Supabase local desechable; el reset elimina también su historia/auditoría sintética y no se borran filas manualmente. La prueba concurrente de último Administrador en dos sesiones sigue abierta: los tests pgTAP prueban el contrato sin forzar una carrera real. No se presenta la garantía como evidencia concurrente.

## Regla de cierre

Cerrar una pregunta eige registrar decisión, responsable, fecha y evidencia en una ADR eistente/nueva o en el capítulo correspondiente. Una respuesta informal no cambia el alcance. Si la respuesta contradice una ADR, se crea una ADR sustitutiva.
