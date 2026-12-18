# Alcance

## Estado vigente (2026-10-23)

ADR-020 entrega el corte mínimo FHIR estructural y de lectura autorizada: sync de vínculos y ficha/timeline en vivo por pasarela; no es ingesta clínica completa.
Las afirmaciones históricas posteriores sobre lectura directa desde Flutter no describen el estado vigente; ver ADR-019 sustituida y ADR-020.
El detalle contractual y la evidencia se mantienen en ADR-020 y el índice de evidencia, no se duplican aquí.

## Regla de interpretación

Este documento distingue la fotografía del baseline, el alcance decidido para el prototipo y la visión de largo plazo. Una capacidad mencionada como futura no se presume implementada; el código y las pruebas deben verificarse directamente.

| Estado               | Uso en este documento                                                     |
| -------------------- | ------------------------------------------------------------------------- |
| **Confirmado**       | Disponible en el repositorio y respaldado por evidencia.                  |
| **Decidido**         | Límite adoptado para orientar el trabajo.                                 |
| **Propuesto**        | Candidato a un incremento futuro, aún no comprometido.                    |
| **Pendiente**        | Necesita implementación, diseño o validación.                             |
| **Fuera de alcance** | No se realizará en el incremento actual o en la etapa académica indicada. |

## Orientación académica vigente

**Decidido para la línea de investigación individual iniciada en la rama `llm-test`.** El trabajo se centra en probar distintos modelos de lenguaje ejecutados localmente en el dispositivo móvil donde se despliegue la aplicación. Se recopilará evidencia de las pruebas para construir gradualmente un escrito académico de aproximadamente 50 páginas, revisando sus secciones de forma continua y contrastando las afirmaciones con resultados reproducibles obtenidos en un dispositivo móvil. El escrito es un trabajo individual nuevo; el Informe de Hito 4 se usa como antecedente documental y conceptual, no como el nuevo escrito ni como validación del prototipo. La autoría grupal del Hito 4 se conserva y se cita como tal. El producto escrito se elabora en LaTeX con la estructura de memoria de titulación UTFSM; la fuente versionada está en [`memoria/main.tex`](../../memoria/main.tex) y el plan de páginas en [`memoria/PLAN.md`](../../memoria/PLAN.md).

La aplicación CRA existente constituye el contexto y el soporte de experimentación; esta orientación no convierte las capacidades previamente propuestas en capacidades implementadas ni afirma de antemano la calidad, utilidad o viabilidad de ningún modelo. El dispositivo principal de la investigación queda decidido como un Samsung Galaxy S24 FE (8 GB de RAM, 128 GB de almacenamiento); la comparación se limitará a configuraciones de modelos en ese equipo y no incluirá otros dispositivos. La batería de tareas queda definida: mejora de redacción de notas, señalización de entidades y resumen de período, todas con entradas sintéticas. Las dos últimas se evaluarán como benchmarks del adaptador local, no como funciones completas disponibles en la UI de CRA. La matriz de modelos candidata usa Qwen3-1.7B, Nanbeige4.3-3B, Liquid LFM3-1.7B y Llama-3.2-3B, todos con cuantización Q4_K_M según ADR-026; esto controla el formato de cuantización, pero no iguala arquitectura, cantidad de parámetros ni tamaño de pesos, y no constituye un resultado de comparación. La aplicación usa `llamadart` 0.28.0 sobre llama.cpp 1.1.1 para habilitar esas arquitecturas. Las cuatro variantes quedan configuradas con 8192 tokens de contexto, 1024 de salida y cuatro hilos conforme a ADR-025; la instrumentación opt-in de benchmark Android debug registra métricas por inferencia y puede exportarlas sin texto de entrada/salida. La inferencia, estabilidad, rendimiento y calidad de cada variante en el teléfono siguen **Pendientes**; el corpus anotado, la rúbrica y el protocolo experimental completo también siguen **Pendientes** y se registran en [`CONTEXTO/CONTEXT.MD`](../../CONTEXTO/CONTEXT.MD). Los documentos aportados para la investigación se guardan en `CONTEXTO/`; se excluyen del control de versiones, excepto el contexto maestro.

## Baseline histórico de CRA

**Confirmado en el baseline.** La fotografía inicial registra una aplicación móvil de acceso controlado, administración de practitioners y consulta clínica de solo lectura sobre Supabase local con datos sintéticos (`baseline/carer-record-app.md:9-13`). Esta sección no se mantiene como inventario del estado posterior.

### Incluido

| Área             | Capacidad incluida                                                              | Evidencia                                                                                                                      |
| ---------------- | ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| Entorno          | Flutter móvil con configuración Supabase inyectada mediante `--dart-define`.    | `app/lib/main.dart:8`, `scripts/run-app.sh:1`                                                                                  |
| Identidad        | Acceso y cierre de sesión con email y contraseña.                               | `app/lib/domains/auth/data/auth_repository.dart:11`                                                                            |
| Recuperación     | Solicitud y actualización de contraseña con deep link local.                    | `app/lib/domains/auth/data/auth_repository.dart:20`, `supabase/config.toml:18`                                                 |
| Estado de cuenta | Estados `active` y `suspended`; una cuenta suspendida solo puede cerrar sesión. | `supabase/migrations/20260910000000_initial_clinical_schema.sql:8`, `app/lib/core/router/app_router.dart:28`                   |
| Roles            | `administrator`, `physician`, `nurse` y `technician`.                           | `supabase/migrations/20260910000000_initial_clinical_schema.sql:4`                                                             |
| Administración   | Listar, crear, cambiar rol y activar/suspender practitioners.                   | `app/lib/domains/users/presentation/users_screen.dart:18`, `app/lib/domains/users/presentation/users_screen.dart:87`           |
| Pacientes        | Listar, buscar por nombre o RUT, filtrar por unidad y consultar ficha.          | `app/lib/domains/patient/presentation/patient_screens.dart:63`, `app/lib/domains/patient/domain/entities/patient.dart:24`      |
| Timeline         | Consultar eventos por paciente y filtrar categorías en la interfaz.             | `app/lib/domains/patient/presentation/patient_screens.dart:465`                                                                |
| Perfil           | Consultar nombre, rol, estado, correo y cerrar sesión.                          | `app/lib/domains/patient/presentation/patient_screens.dart:954`                                                                |
| Autorización     | RLS para perfil propio, administración y lectura clínica según rol/estado.      | `supabase/migrations/20260910010000_auth_administration.sql:23`, `supabase/migrations/20260910110000_clinical_timeline.sql:53` |
| Datos            | Migraciones versionadas y seed exclusivamente sintético.                        | `README.md:41`, `README.md:100`                                                                                                |
| Calidad          | Checks de Flutter, documentación, Deno, pipeline y pruebas dirigidas.           | `package.json:15-33`, `.github/workflows/verify.yml:19-35`                                                                     |

### Permisos incluidos

**Confirmado en el baseline.** La matriz capturada es:

| Rol o estado                | Practitioners                                     | Pacientes           | Eventos clínicos    |
| --------------------------- | ------------------------------------------------- | ------------------- | ------------------- |
| `administrator` activo      | Listar, crear y actualizar.                       | Sin acceso.         | Sin acceso.         |
| `physician` activo          | Leer perfil propio.                               | Listar y consultar. | Consultar timeline. |
| `nurse` activo              | Leer perfil propio.                               | Listar y consultar. | Consultar timeline. |
| `technician` activo         | Leer perfil propio.                               | Listar y consultar. | Consultar timeline. |
| Cualquier rol suspendido    | Sin privilegios adicionales; puede cerrar sesión. | Sin acceso.         | Sin acceso.         |
| Anónimo o sesión sin perfil | Sin acceso.                                       | Sin acceso.         | Sin acceso.         |

La tabla deriva de las pruebas RLS (`supabase/tests/patients_rls.test.sql:29-169`). No sustituye el contrato objetivo de [`05-access-control.md`](05-access-control.md).

## Excluido del baseline

### Escritura clínica

**Fuera del baseline.** Las políticas capturadas no permiten crear, editar ni eliminar pacientes o eventos (`supabase/tests/patients_rls.test.sql:133-169`). La escritura objetivo solo puede incorporarse con permisos y pruebas explícitos.

Esto excluía en el baseline:

- notas clínicas o de contexto;
- registro manual de eventos;
- grabación, carga, reproducción o transcripción de audio;
- confirmación de contenido generado;
- altas, cierres de caso o cambios de turno;
- asignación de pacientes a profesionales;
- edición de ubicación o antecedentes.

### Integración e IA

**Fuera del baseline.** No se incluían ingesta FHIR, HL7v2, archivos hospitalarios, IA generativa, NER ni clasificación clínica. El pipeline FHIR solo validaba que su scaffold estaba reservado (`scripts/data_pipeline/main.py:9`) y `clinical-summary` solo autenticaba antes de responder que no estaba implementado (`supabase/functions/clinical-summary/index.ts:3`).

### Producción y distribución

**Fuera del prototipo académico.** No se incluyen despliegue productivo, cumplimiento, uso de datos reales ni requisitos de distribución. Los límites normativos se definen en ADR-002 y [`10-security-privacy.md`](10-security-privacy.md).

### Escala

**Fuera del baseline.** No se implementaban paginación, búsqueda remota ni estrategia para grandes volúmenes. La configuración capturada limita las respuestas API a 1000 filas (`supabase/config.toml:3`), y el repositorio observado carga listas completas (`app/lib/domains/patient/data/patient_repository.dart:12`).

## Brechas observadas en el baseline

| Pendiente                                      | Motivo                                                                                                  | Evidencia                                                                                      |
| ---------------------------------------------- | ------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| Validar recuperación con app abierta y cerrada | La fotografía no contiene evidencia reproducible del recorrido completo.                                | `baseline/carer-record-app.md:61-65`                                                           |
| Sustituir textos no respaldados                | “bajo tu atención”, “Ficha activa”, “Hospitalización activa” y “HOY” no derivaban de datos suficientes. | `app/lib/domains/patient/presentation/patient_screens.dart:57`                                 |
| Implementar zona horaria                       | Los eventos se formateaban directamente desde `DateTime`; foundation ya decidió UTC + zona IANA.        | `app/lib/domains/patient/presentation/patient_screens.dart:1100`, `07-domain-model.md:528-534` |
| Completar error y retry                        | Creación/actualización, recuperación y consultas no tenían estados uniformes.                           | `baseline/carer-record-app.md:95-99`                                                           |
| Ampliar evidencia de UI/Auth                   | La fotografía no contiene pruebas HTTP, widget ni integración automatizada para esos flujos.            | `baseline/carer-record-app.md:185-189`                                                         |

## Próximo corte de autorización clínica

**Subtarea DB 3.2, consulta Flutter 4.4 y revisión integrada 4.5 completadas; gate final 5.2 cerrado para demo sintética/local.** La migración aditiva `20261011280000_harden_clinical_runtime_writes_and_views.sql` corrige DML runtime de tablas clínicas y completa los contratos mínimos del censo y timeline. Las vistas se consumen con modelos y repositorios por hospitalización; la integración local verifica censo, demografía específica, timeline, UUID manipulado y revocación.

Este corte no incluye ingesta FHIR completa, escritura clínica, solicitudes de acceso, acceso de emergencia, rol `technician` nuevo ni identificadores completos de paciente. La gestión delegable de asignaciones se rige por [ADR-014](decisions/adr-014-delegacion-gestion-asignaciones.md): exige permiso efectivo y no concede acceso clínico. El upgrade migra cuentas sintéticas de forma aditiva según [ADR-013](decisions/adr-013-acceso-clinico-por-asignacion.md). Fases 3 y 4 forman un único corte desplegable y se integraron únicamente para demo sintética/local; no se afirma concurrencia de dos sesiones, producción ni datos reales.

## Futuro propuesto

**Propuesto.** El orden siguiente reduce el riesgo y evita trasladar capacidades del repositorio hermano sin sus controles faltantes.

### Incremento A: cerrar la consulta de solo lectura

- resolver los textos no sustentados por datos;
- implementar la política de zona horaria decidida;
- completar estados de error y retry;
- registrar evidencia manual del deep link y de los recorridos por rol.

### Incremento B: ingesta sintética reproducible

- definir un contrato FHIR mínimo y una fuente sintética;
- agregar procedencia y claves idempotentes antes de persistir;
- demostrar primera carga, repetición sin duplicados y rechazo controlado;
- conservar la lectura clínica como única exposición móvil.

**Decidido.** La fundación selecciona FHIR R4 y ocho recursos de dominio para la primera integración; el contrato, procedencia y criterios de aceptación están en [`06-fhir-integration.md`](06-fhir-integration.md).

**Demo de lectura directa (2026-10-21, [ADR-019](decisions/adr-019-lectura-fhir-directa-desde-la-app.md)).** Por delante de este incremento y solo en la demo sintética/local, la app lee un servidor FHIR directamente para listar pacientes y mostrar su ficha, y un script de desarrollo enlaza cada paciente con una hospitalización de Supabase para conservar la bitácora. No cumple este incremento: no hay procedencia, identidad compuesta, idempotencia por recurso ni cuarentena, y la lectura no tiene autorización de servidor. La viñeta anterior sobre la lectura clínica como única exposición móvil queda exceptuada por esa ADR.

### Incremento C: captura contextual

- definir qué constituye un evento propio de Carer Record;
- diseñar permisos de creación, lectura, corrección e inmutabilidad;
- derivar paciente y autor desde recursos autorizados, no desde campos confiados al cliente;
- implementar primero el contrato textual y reutilizar sus invariantes de autoría, publicación e idempotencia en audio.

**Confirmado.** El corte de hitos de bitácora implementa `context_notes` confirmadas e inmutables, con `context.note.read/create/confirm`, RLS por episodio, pgTAP y recorrido móvil, según [ADR-015](decisions/adr-015-hitos-bitora-audio.md). [ADR-016](decisions/adr-016-asr-local-transcripcion-confirmada.md) sustituyó el audio almacenado por transcripción local: el hito de audio ahora persiste el texto confirmado y su procedencia técnica. La corrección de notas y el resto de eventos de contexto propios siguen **Propuestos**.

### Incremento D: audio, ASR, NER y síntesis

- mantener audio y transcripción en el dispositivo y definir su retención temporal;
- medir ASR con vocabulario sintético y dispositivos objetivo;
- señalar entidades localmente sin sustituir texto ni construir un mapa;
- presentar transcripción y síntesis como borradores editables para confirmación del mismo autor;
- exigir trazabilidad entre la procedencia técnica y la versión del modelo;
- ejecutar el modelo de síntesis en el dispositivo detrás de una interfaz abstracta.

**Confirmado en alcance local.** [ADR-016](decisions/adr-016-asr-local-transcripcion-confirmada.md) implementa la captura, la transcripción con `sherpa_onnx`, la confirmación del autor y la purga; [ADR-017](decisions/adr-017-sintesis-local.md) implementa `SynthesisProvider` con adaptador GGUF y fake determinista. No queda proveedor cloud, Edge Function de síntesis ni tokenización reversible. ADR-025 implementa la captura opt-in de duración, RAM, CPU, temperatura de batería y estado térmico por inferencia en Android debug; las mediciones reales sobre corpus sintético, la comparación de variantes y la validación nativa del resumen siguen **Pendientes**. El MVP funcional local/sintético tiene código y pruebas automatizadas. La calidad clínica del reconocimiento no se afirma en ningún caso.

**Confirmado.** [ADR-018](decisions/adr-018-modulo-ia-local-compartido.md) organiza las capacidades locales existentes en un módulo compartido; no cambia arquitectura de producto, privacidad, permisos ni requisitos pendientes.

### Incremento E: resumen temporal

- permitir seleccionar solo fechas: días pasados completos hasta hoy (capturado al generar) o un día único, sin selector de fuentes, filtros ni hora;
- resumir todas las fuentes internas autorizadas disponibles en el intervalo;
- ejecutar el resumen con el modelo local y su versión declarados, sin egreso;
- conservar snapshots históricos inmutables, no una nota ni un evento clínico;
- presentar el resumen como narrativa médica continua en una tarjeta de solo lectura; no se muestra preview y existe una única acción para generar.

**MVP implementado; validación nativa pendiente.** Gestión de turnos, scheduling, handoff y RRHH quedan fuera del prototipo. Los periodos de resumen no crean una entidad de turno ni permisos dependientes de horario, según [ADR-012](decisions/adr-012-turnos-fuera-de-alcance.md). El MVP usa `SynthesisProvider` local y snapshots inmutables bajo RLS conforme a [ADR-021](decisions/adr-021-resumen-periodo-persistido.md); las opciones temporales y la salida factual vigentes siguen [ADR-023](decisions/adr-023-resumen-factual-y-mejora-nota.md), que sustituye parcialmente ADR-022. No usa caché invalidable. Código, migraciones y pruebas automatizadas respaldan el corte; la calidad semántica, benchmark y revisión en dispositivo siguen pendientes.

## Fuera del alcance académico

**Fuera de alcance.** Salvo una nueva decisión explícita, no forman parte del prototipo académico:

- conexión, certificación o despliegue dentro de un hospital real;
- uso de datos clínicos reales;
- exponer fuera del equipo el servidor FHIR de la demo, o usar la lectura directa con datos reales, mientras carezca de autorización de servidor (ADR-019);
- reemplazo o escritura de vuelta en una FCE/SIH;
- diagnóstico, prescripción, alertas autónomas o priorización clínica automatizada;
- comunicación directa con familiares;
- Master Patient Index entre instituciones;
- operación productiva con SLA, soporte y continuidad asistencial;
- afirmaciones de eficacia clínica o cumplimiento normativo.

La visión original limita el producto al contexto hospitalario interno y excluye reemplazar sistemas oficiales o automatizar decisiones (`../carer-record/carer-record.md:193`). El plan heredado también excluye escritura de vuelta y un MPI en su migración inicial (`../carer-record/infra/MIGRATION_TO_SUPABASE.md:64`).

## Regla para ampliar alcance

**Decidido.** Una capacidad pasa de futura a incluida solo cuando:

1. se documenta su objetivo y criterio de aceptación;
2. se define la matriz de permisos;
3. se implementan primero persistencia, RLS y pruebas de autorización;
4. se completa el recorrido móvil;
5. se valida con datos sintéticos;
6. se actualizan roadmap de entrega, ADR, flujo, riesgos, trazabilidad y evidencia de esta fundación.

La presencia de código experimental en `carer-record` no cambia por sí sola el alcance de CRA.
