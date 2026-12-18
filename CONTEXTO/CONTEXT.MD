# Contexto de proyecto e investigación

> Registro de trabajo para mantener el contexto actual del repositorio y de la investigación individual. Las capacidades verificadas se distinguen de las decisiones, los antecedentes documentales y las preguntas todavía abiertas. Las fuentes depositadas en `CONTEXTO/` son insumos de trabajo; el código, las migraciones y las pruebas del repositorio siguen siendo la autoridad sobre lo implementado.

## Estado actual

- **Fecha de actualización:** 2026-12-16.
- **Rama de trabajo:** `llm-test`.
- **Proyecto base:** Carer Record App (CRA), aplicación Flutter con backend Supabase.
- **Orientación vigente:** investigación individual sobre ejecución y evaluación de diferentes modelos de lenguaje en el dispositivo móvil donde se despliegue CRA.
- **Producto escrito esperado:** memoria individual de aproximadamente 50 páginas en LaTeX, con formato de titulación UTFSM, elaborada gradualmente y revisada de forma continua junto con la evidencia experimental.
- **Parámetros vigentes de modelos LLM:** las cuatro variantes disponibles —Qwen3, Nanbeige4.3, LFM3 y Llama 3.2— usan cuantización Q4_K_M, `context_size=8192`, `max_tokens=1024` y cuatro hilos. El formato común controla una variable, pero no iguala arquitecturas, número de parámetros ni tamaños. La configuración aún debe medirse por variante en el S24 FE; no hay resultados de inferencia comparativa.
- **Estado de investigación:** la Introducción, el Estado del Arte y un borrador inicial de la Propuesta de Solución están integrados en `memoria/main.tex`. La bibliografía reúne treinta obras académicas distintas y el Informe de Hito 4 como antecedente adicional; la auditoría de procedencia, acceso y MJL está en [`memoria/AUDITORIA-BIBLIOGRAFICA.md`](../memoria/AUDITORIA-BIBLIOGRAFICA.md). Se seleccionó el Samsung Galaxy S24 FE (8 GB de RAM, 128 GB) como único dispositivo de pruebas y se definió una batería formal de mejora de notas, señalización de entidades y resumen de período con datos sintéticos. CRA ofrece como matriz candidata Qwen3-1.7B-Q4_K_M, Nanbeige4.3-3B-Q4_K_M, Liquid LFM3-1.7B-Q4_K_M y Llama-3.2-3B-Instruct-Q4_K_M; el formato Q4_K_M controla la cuantización, pero no iguala arquitectura ni tamaño. Qwen sigue siendo el baseline predeterminado, configurado con contexto 8192, salida máxima 1024 y cuatro hilos. Los manifiestos están fijados con revisión y SHA-256, y el runtime configurado es `llamadart` 0.28.0/llama.cpp 1.1.1. El HAPI existente del repositorio hermano `E:\Carer Record` responde en el puerto local 8080 y conserva en el volumen `carer-record-hapi-data` la FCE simulada sintética. El flujo clínico incorporado consulta recursos mediante la Edge Function autorizada `clinical-record` y mantiene vínculos estructurales en Supabase; la ingesta clínica FHIR completa sigue pendiente. El visor debug es una herramienta separada que consulta solo metadata y `Patient`, sin importar ni persistir recursos. El 2026-12-15 se abrió en el S24 FE la FCE autorizada de un episodio sintético y se mostraron sus secciones clínicas; es una comprobación técnica puntual, no una validación clínica ni un resultado experimental. Se implementa un logger opt-in para registrar por inferencia métricas locales en Android debug y exportarlas a la memoria sin almacenar prompts, respuestas ni IDs clínicos. El 2026-12-16 se ejecutó el piloto de resumen de período sobre los 20 casos sintéticos (intervalo 11–22/10/2026) para las cuatro variantes: Qwen3 y LFM3 completaron 20/20, Llama 3.2 completó 9/20 (el resto excedió el plazo de 3 min) y Nanbeige 4.3 no completó ningún caso; la evidencia está en memoria/evidencia/llm-benchmark/ (runs.jsonl y RESUMEN-COMPARATIVO.md). Son mediciones de un piloto técnico con instrumentación debug, no resultados del protocolo formal ni validación clínica. Siguen pendientes las corridas nativas/comparativas formales, la validación del logger en el dispositivo, el corpus anotado y la rúbrica completa de las tres tareas, y la decodificación ASR real.
- **Aclaración de alcance:** el Informe de Hito 4 es un antecedente grupal del proyecto. El escrito de aproximadamente 50 páginas es un trabajo individual nuevo que lo usa como antecedente; no es el Hito 4 ni una validación de sus capacidades. El nuevo escrito debe declarar explícitamente qué retoma del Hito 4, qué verifica de nuevo y qué no puede afirmar.

- **Instrumentación benchmark actualizada (2026-12-15):** el logger opt-in registra por inferencia tokens de salida, TTFT, duración de generación y tokens/s, más energía neta de batería y métricas CPU/SoC/GPU/NPU solo cuando el sistema expone lecturas accesibles. También instrumenta transferencia, verificación/instalación y carga nativa del modelo. El registro no guarda prompts/respuestas ni atribuye energía o actividad de aceleradores exclusivamente al proceso. La disponibilidad de sensores y las mediciones reales siguen por verificar en el S24 FE; no hay resultados experimentales.

## Equipamiento disponible

- **PC Windows:** 16 GB de RAM y GPU NVIDIA GTX 1080 (8 GB de VRAM).
- **Teléfono Android seleccionado para las pruebas:** Samsung Galaxy S24 FE, 8 GB de RAM y 128 GB de almacenamiento; Android 17/API 37 y parche de seguridad 2026-10-05. Depuración ADB por Wi-Fi comprobada; al 2026-12-15 se restauraron y verificaron los puentes `adb reverse` a Supabase local (54321) y HAPI (8080). Estos puentes pueden desaparecer al reconectar el dispositivo. Las condiciones de batería y térmicas deben registrarse al iniciar el piloto.
- **Otros equipos disponibles, fuera de la matriz actual:** iPhone 16 Pro e iPad Pro de 12,9 pulgadas con chip M1 y 128 GB de almacenamiento (configuración de 8 GB de memoria unificada).
- **Herramientas iOS:** no hay acceso actual a un Mac con Xcode; solo será necesario resolverlo si se incorporan iPhone o iPad a la matriz experimental.
- **Mac en evaluación:** MacBook Air M1 con 256 GB; todavía no comprado ni seleccionado.

## Documentos fuente incorporados

| Documento                                     | Identificación                                                                                                                                                                          | Naturaleza                                                                                                                                                                                                                  | Uso en esta línea                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| --------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `CONTEXTO/carer-record.md`                    | 211 líneas; archivo con fecha 2026-09-23; sin versión declarada en el contenido. SHA-256 `492455AAC45327B90CEA6869B394F7A132B47AE8598E2F5E93C54955BDEBE1E8`.                            | Visión de producto: descripción, problema, propuesta de valor, usuarios, principios, diferenciación con la FCE, alcance y posicionamiento.                                                                                  | Fuente conceptual para el marco del nuevo escrito. No es evidencia de implementación ni de validación.                                                                                                                                                                                                                                                                                                                                              |
| `CONTEXTO/Informe de Hito 4 - Desafío 10.pdf` | Informe de Hito 4: Prototipo funcional, versión 4.0, 27 de octubre de 2026; 35 páginas; generado con LaTeX. SHA-256 `8C3F804D6AA36B025C8E1764B16D8CF6686F71631422C9252FD15498493D6B13`. | Informe académico grupal del prototipo. Incluye problema, perfil de diseño, requisitos, arquitectura, revisión del prototipo, planificación, riesgos y estrategia de verificación.                                          | Antecedente directo del nuevo trabajo individual; no es el nuevo escrito ni una validación del prototipo. Sus afirmaciones de implementación y validación deben contrastarse con el repositorio.                                                                                                                                                                                                                                                    |
| `CONTEXTO/Memoria_USM_Ignacio_Muñoz.zip`      | Archivo ZIP; SHA-256 `ED4FD59961E532D2D043566FD552AA7A98D71176FCB47B7F78744F96AE977B70`; contiene `main.tex`, `references.bib`, `glosario.tex` y `utfsm.jpg`.                           | Plantilla/esqueleto de memoria UTFSM. Incluye texto de ejemplo no relacionado con CRA (emú/GPS, cita sobre rugby y `\lipsum`), marcadores de portada y capítulos.                                                           | Insumo de formato y procedencia de la plantilla; no contiene avances de investigación ni evidencia experimental. Se contrastó con `memoria/`, que conserva la versión adaptada vigente para este trabajo.                                                                                                                                                                                                                                           |
| `E:\\cra-tmp\\opencode\\cra-ieee-papers\\`    | Diez papers en PDF y extracciones `.txt`, descargados el 2026-12-07 desde IEEE Xplore según los encabezados visibles en los archivos.                                                   | Ocho artículos de revista y dos de conferencia: dos surveys de edge/compresión; inferencia móvil (m²LLM, YODA, H2O, CALSI), seguridad (SecureLLaMa), resumen clínico (GoT-HCS, MedESM) y SLM/HAR con evaluación energética. | Fuentes de trabajo externas al repositorio; no se versionan ni se copian al proyecto. Los diez textos completos ya fueron revisados. Inventario, DOI/claves BibTeX y checksums: [`memoria/REGISTRO-PAPERS-IEEE.md`](../memoria/REGISTRO-PAPERS-IEEE.md). Síntesis crítica: [`memoria/resumen-papers-encontrados.html`](../memoria/resumen-papers-encontrados.html). Las referencias están en [`memoria/references.bib`](../memoria/references.bib). |

Los archivos originales depositados en `CONTEXTO/` no se versionan; este `CONTEXT.MD` es el registro maestro de continuidad. El escrito y sus registros de fuentes se mantienen en `memoria/`; para retomar la revisión bibliográfica en otra sesión, seguir las rutas de lectura de `memoria/REGISTRO-PAPERS-IEEE.md`. Los PDF del corpus IEEE continúan fuera del repositorio; el manifiesto documenta sus nombres y hashes para verificación o recuperación.

## Revisión bibliográfica y estrategia de citas

**Estado a 2026-12-11, posterior a la auditoría de procedencia.** La selección cerrada para este borrador contiene treinta obras académicas distintas y el Hito 4 como antecedente adicional. Se revisaron a texto completo diez artículos recuperados desde IEEE Xplore, dos artículos de Springer Nature y dieciocho artículos disponibles en PubMed Central. El catálogo A-Z de Biblioteca USM, al filtrar PubMed, muestra PMC PubMed Central como repositorio de texto completo abierto y PubMed como base referencial de NCBI/NLM/NIH. Los registros de PubMed se contrastaron con título, autoría, DOI y localizador PMC; los artículos Springer se contrastaron con Crossref y el editor. La tabla completa de procedencia, cobertura MJL y límites de afirmación está en [`memoria/AUDITORIA-BIBLIOGRAFICA.md`](../memoria/AUDITORIA-BIBLIOGRAFICA.md).

- **Evidencia directa en teléfonos:** m²LLM (Realme GT5 Pro); YODA (siete teléfonos Android/iOS); y el estudio de SLM para HAR (tres teléfonos Android). Sus medidas no son comparables directamente porque cambian modelo, runtime, carga, métrica y método de energía.
- **Evidencia complementaria de sistema móvil/borde:** H2O incluye Pixel 7 Pro, Raspberry Pi y laptop, pero mide memoria y latencia con entradas aleatorias, no calidad ni energía; CALSI mide calidad y latencia en Jetson Orin AGX/NX; SecureLLaMa mide seguridad y sobrecoste en Jetson Orin NX con TrustZone/OP-TEE.
- **Síntesis de campo:** el survey de Mobile Edge Intelligence y el survey de compresión consciente del despliegue sirven para organizar conceptos, técnicas y vacíos; no son experimentos nuevos de CRA.
- **Contexto de la tarea clínica:** GoT-HCS y MedESM estudian resumen clínico, pero sus pruebas de inferencia se realizan con GPU de servidor; no se usan como evidencia de rendimiento local en teléfono ni de seguridad clínica.

**Decisión de trabajo bibliográfico.** “30 citas” significa treinta obras académicas distintas. Las fuentes se obtuvieron desde IEEE Xplore o desde las bases disponibles en el catálogo de Biblioteca USM; MJL se usa para verificar la cobertura de revistas, no como proveedor de texto completo. La selección conserva las diez obras IEEE iniciales (ocho artículos de revista y dos conferencias), incorpora dos artículos de _Artificial Intelligence Review_ y dieciocho obras con texto completo en PMC, y no conserva las referencias provisionales de arXiv ni ACM FAccT. SCIE, SSCI y ESCI se registran por separado. En la búsqueda MJL del 2026-12-11 no se localizó una coincidencia exacta para _IEEE Transactions on Artificial Intelligence_; se mantiene esa obra por su procedencia IEEE Xplore, pero su indexación queda no confirmada.

- La matriz resumida de afirmación → fuente → evidencia → limitación se mantiene en `memoria/AUDITORIA-BIBLIOGRAFICA.md`; se amplía cuando se redacten nuevas secciones.
- Mantener las afirmaciones pendientes de evidencia marcadas como tales; no presentar resultados de artículos como resultados propios.
- Incorporar a `memoria/references.bib` solo fuentes cuya procedencia y texto completo se hayan verificado en recursos autorizados; distinguir la base consultada del editor y del índice bibliométrico.
- Tratar por separado prototipos académicos, tareas y corpus sintéticos, estudios con registros reales y validación clínica; no asumir que una categoría demuestra otra.

## Contexto del proyecto existente

CRA es un prototipo funcional académico de contexto clínico para hospitalizaciones. Complementa la FCE, no la reemplaza, y utiliza datos sintéticos. La implementación canónica usa Flutter, Supabase Auth, PostgreSQL, PostgREST, Edge Functions, RLS y migraciones versionadas. La lista clínica consulta Supabase; la sincronización estructural vincula identidades Patient/Encounter/Location y la ficha clínica se consulta en vivo a través de `clinical-record`, después de validar la autorización del episodio. La ingesta clínica FHIR completa sigue pendiente. El HAPI local existente responde como FHIR R4 v4.0.1 y conserva los datos sintéticos en el volumen Docker `carer-record-hapi-data`; no se creó un HAPI alternativo. El visor de diagnóstico exclusivo de debug sigue aislado: consulta loopback y solo presenta metadata y los recursos `Patient` conocidos, sin importar ni persistir recursos.

La fundación en `docs/foundation/` describe la dirección del producto y separa explícitamente lo confirmado, decidido, propuesto y pendiente. La implementación se verifica en código, migraciones y pruebas. Están implementadas la consulta clínica autorizada por hospitalización, sus permisos/RLS, la sincronización estructural mínima, los flujos de resumen por período y los hitos de contexto. Existen rutas de ASR y síntesis local con evidencia parcial (carga, fallo cerrado y pruebas dirigidas), pero la decodificación ASR real y la inferencia nativa de síntesis siguen pendientes de verificación en dispositivo. La ingesta clínica FHIR completa, la evaluación formal del resumen temporal y varias mediciones de los componentes de IA también permanecen pendientes; revisar la fundación y el código antes de afirmar cualquier estado más específico.

## Síntesis de la visión de producto (`carer-record.md`)

- **Definición:** Carer Record es una capa de contexto clínico e integración para la hospitalización. Reúne información dispersa y la presenta de forma clara, ordenada y útil para el trabajo asistencial; complementa la FCE y no la reemplaza.
- **Problema:** la información del paciente está repartida entre módulos y sistemas, mientras el contexto cotidiano —acuerdos, observaciones, eventos recientes— suele quedar en canales informales. En los cambios de turno, el equipo entrante debe reconstruir el caso con información fragmentada y poco trazable.
- **Propuesta de valor:** transformar información fragmentada en contexto útil. La vista única, cronológica y priorizada debe reducir el tiempo de búsqueda y la carga cognitiva, y responder rápidamente qué le ocurre al paciente, qué cambió, qué es crítico y qué queda pendiente.
- **Usuarios:** el personal clínico (médicos, enfermería, TENS y otros profesionales autorizados) es usuario directo; la institución es quien adopta, financia y habilita la solución; el paciente es beneficiario indirecto.
- **Información objetivo:** identificación y ubicación, antecedentes, diagnósticos y condiciones activas, alergias y alertas, medicamentos y procedimientos, resultados e informes, eventos y notas recientes, datos de hospitalización y contexto registrado por el equipo. La prioridad es la utilidad, no la acumulación.
- **Rol de la IA:** resumir, organizar la línea temporal, destacar cambios, clasificar y estructurar notas, transcribir dictados y generar borradores revisables. No debe diagnosticar, prescribir, inventar información ni decidir de forma autónoma; todo contenido asistido requiere revisión humana y trazabilidad hacia sus fuentes.
- **Principios:** complementar sin reemplazar; contexto antes que acumulación; IA con revisión humana; trazabilidad y confianza; baja carga cognitiva; implementación gradual, empezando por integración de solo lectura en un servicio acotado.
- **Límites:** se orienta al contexto de hospitalización y a la coordinación interna del equipo; no es una FCE, un sistema de mensajería ni una IA que toma decisiones clínicas. No contempla comunicación directa con familiares ni automatización de decisiones médicas.
- **Relación con el Hito 4:** esta visión es el antecedente conceptual que el informe traduce en requisitos, arquitectura y recorridos. No es evidencia de implementación ni de validación; el repositorio sigue siendo la autoridad técnica.

## Relación entre la fundación, el repositorio y el Informe de Hito 4

### Coincidencias de dirección

- CRA se presenta como una capa complementaria a la FCE y no como un reemplazo ni como un sistema de escritura clínica oficial.
- La arquitectura de referencia es Flutter con Supabase Auth, PostgreSQL con RLS, PostgREST, RPC y Edge Functions.
- La consulta de fuentes hospitalarias se realiza mediante una pasarela autorizada; la app móvil no consulta directamente la fuente.
- Las notas propias requieren autoría, revisión y confirmación; solo el texto confirmado se persiste en el backend.
- El ASR, la asistencia de redacción y el resumen se plantean como procesamiento local en el dispositivo, sin proveedor cloud de IA.
- El resumen de un período es una vista revisable y no se publica como nota ni se escribe en la FCE.
- La demostración académica usa datos sintéticos y una fuente FHIR R4 simulada; no representa una conexión hospitalaria real.
- Los turnos, las altas, el cierre de hospitalización, la operación offline completa y la escritura en la FCE quedan fuera del prototipo.

### Precisiones y riesgos de interpretación

- **El informe describe un objetivo V4 más amplio que la evidencia actual del repositorio.** La existencia de requisitos, diagramas y capturas de interfaz no demuestra por sí sola que la ingesta FHIR, el resumen de período o el ciclo completo de borrado estén implementados y verificados. El repositorio y `docs/foundation/` deben consultarse antes de afirmar cada capacidad.
- **La fuente FHIR de demostración no es una integración autenticada.** El informe describe HAPI FHIR R4 en Docker, en loopback y sin autenticación, limitado a datos sintéticos. Tampoco debe confundirse “procesamiento local de IA” con ausencia total de intercambio: la nota confirmada se persiste en el backend.
- **Las capturas de interfaz no son evidencia de autorización, calidad de modelos, usabilidad ni rendimiento.** El propio informe lo declara: documentan pantallas, no prueban operación local efectiva, facilidad de uso, eficacia, seguridad, latencia o aceptación.
- **El informe no reporta participantes, resultados SUS, mediciones de rendimiento ni validación clínica.** La estrategia de verificación es una matriz de criterios y métodos propuestos; no debe presentarse como resultados ejecutados.
- **El ciclo de borrado de audio y transcripciones queda pendiente de verificación** según el propio informe. La fundación del repositorio también distingue pruebas básicas de borrado de una verificación integral del ciclo de vida.
- **La fecha del informe es anterior a la orientación de investigación actual.** El informe se cerró el 27 de octubre de 2026 y fija la entrega del Hito 4 para el 13 de noviembre de 2026. La línea `llm-test` se inicia en diciembre de 2026; el nuevo escrito debe fechar sus propias afirmaciones y no heredar automáticamente el estado regulatorio o técnico del informe.
- **El marco legal merece verificación actualizada.** El informe indica que, a su fecha de corte, regían la Ley 19.628 y la Ley 20.584, y que las modificaciones de la Ley 21.719 entraban en vigencia el 1 de diciembre de 2026. Cualquier escrito posterior debe verificar el estado vigente y no limitarse a repetir esa fotografía.

## Síntesis del Informe de Hito 4

### Identificación y autoría

- **Título:** “Carer-Record: Plataforma de trazabilidad asistencial basada en inteligencia artificial para la optimización del traspaso clínico”.
- **Autores:** Francisco Castillo Hernández, Carlos López Silva e Ignacio Muñoz Martínez (Ingeniería Civil Telemática); Sebastián Saavedra Erazo (Ingeniería en Diseño de Productos).
- **Profesores guía:** Nicolás Torres, Mauricio Araya, Astrid Lozada y Juan Carlos Briede.
- **Entrega:** Hito 4: Prototipo funcional; 27 de octubre de 2026; versión 4.0.
- **Extensión:** 35 páginas, incluyendo portada, índice, nueve secciones y referencias.

### Problema y propuesta

El problema se formula como la pérdida y desestructuración del contexto clínico durante la hospitalización, especialmente en los cambios de turno. La FCE conserva el registro oficial y transaccional, pero no captura necesariamente el contexto cotidiano: acuerdos de cuidado, observaciones de turno, eventos menores o detalles de seguimiento. Esa brecha produce un “vacío de contexto” que obliga al equipo entrante a reconstruir el caso con información fragmentada o con canales informales.

Carer-Record se propone como una capa de metadatos y trazabilidad asistencial que complementa la FCE. Debe permitir consultar información autorizada de la fuente, registrar notas propias revisadas por su autor, dictar y transcribir localmente, recibir asistencia local de redacción y revisar resúmenes de eventos y notas de un período seleccionado. No reemplaza la FCE, no escribe en ella y no publica resúmenes automáticamente.

### Requisitos funcionales comprometidos

- **RF-01 Integración con fuentes hospitalarias:** obtener pacientes y hospitalizaciones desde fuentes autorizadas y vincularlos con el contexto de Carer-Record.
- **RF-02 Consulta del contexto clínico:** localizar pacientes y consultar antecedentes, eventos y contexto autorizado de las hospitalizaciones accesibles.
- **RF-03 Bitácora asistencial:** presentar cronológicamente eventos y notas, distinguiendo información externa de la registrada en Carer-Record.
- **RF-04 Registro de notas:** redactar por texto o dictado, revisar y confirmar; la nota queda asociada a su autor y a una hospitalización autorizada.
- **RF-05 Transcripción de dictados:** convertir el dictado en texto editable para revisión y corrección antes de confirmar.
- **RF-06 Asistencia de redacción:** mejorar la redacción sin cambiar el significado; la persona autora acepta, edita o descarta la propuesta.
- **RF-07 Resúmenes asistidos:** resumir eventos y notas de un período usando fuentes autorizadas; el resultado se revisa y no se publica como nota ni se escribe en la FCE.

### Requisitos no funcionales relevantes

- **RNF-01:** acceso limitado por atribuciones, institución y asignación asistencial cuando corresponda.
- **RNF-02:** confidencialidad y ausencia de envío de contenido clínico a proveedores externos de IA.
- **RNF-03:** integridad, procedencia, prevención de duplicados y rechazo de cambios no autorizados.
- **RNF-04:** trazabilidad de procedencia, autoría, tiempos y operaciones.
- **RNF-05:** contenido asistido sujeto a revisión humana, sin diagnósticos ni antecedentes ajenos a las fuentes.
- **RNF-06:** usabilidad y baja carga cognitiva.
- **RNF-07:** rendimiento compatible con las tareas, medido de forma reproducible en dispositivos representativos y reportado con sus condiciones.
- **RNF-08:** contratos explícitos de interoperabilidad.
- **RNF-09:** manejo de fallos sin omisiones de autorización ni revisión.
- **RNF-10:** retención mínima y eliminación de artefactos temporales, incluidos residuos de interrupciones.

### Arquitectura descrita

- **Aplicación móvil:** Flutter.
- **Identidad y persistencia:** Supabase Auth, PostgreSQL con RLS, PostgREST, RPC y Edge Functions.
- **Integración hospitalaria:** pasarela autorizada; la app no consulta directamente la FCE. La demostración usa una FCE simulada HAPI FHIR R4 en Docker con datos sintéticos.
- **Procesamiento local:** ASR y asistencia de redacción y resumen en el dispositivo; audio y transcripción no confirmada permanecen allí, mientras que la nota confirmada se persiste en el backend.
- **Módulos lógicos:** M1 integración hospitalaria; M2 consulta y bitácora; M3 captura y transcripción; M4 asistencia y resúmenes; M5 identidad y autorización; M6 trazabilidad y ciclo de vida.

### Estado de implementación y límites declarados

El informe presenta capturas de la interfaz implementada para autenticación y hospitalizaciones, ficha clínica, revisión de una nota dictada, bitácora, permisos clínicos y modelos locales. Sin embargo, declara que:

- no se han realizado pruebas con participantes ni en producción;
- no hay resultados SUS, tiempos de tarea, errores observados ni evaluación clínica;
- no se reportan mediciones de latencia, memoria, energía, calidad de transcripción o rendimiento;
- la demostración es solo con datos sintéticos y no acredita aptitud para datos reales;
- el ciclo de borrado de artefactos locales sigue pendiente de verificación;
- la escritura de resúmenes revisados en la FCE y el registro de entradas clínicas oficiales desde la app son trabajo futuro.

### Verificación, planificación y riesgos

- El informe define una matriz de verificación para RF-01 a RF-07 y RNF-01 a RNF-10, pero la presenta como criterios y métodos propuestos, no como resultados.
- La planificación conserva actividades del libro de seguimiento y fija la meta de Hito 4 al 13 de noviembre de 2026; los porcentajes son metas declaradas, no avance observado.
- Los riesgos prioritarios incluyen transcripción incorrecta, acceso clínico no autorizado, discrepancia entre controles de interfaz y autorización efectiva, exposición de audio o transcripción no confirmada, interrupciones de consulta o persistencia, indisponibilidad de servicios, propuestas o resúmenes incorrectos, vinculación errónea de información externa y baja comprensión de los recorridos.
- Las referencias del informe incluyen lineamientos de interoperabilidad del MINSAL, normativa chilena de salud y protección de datos, literatura sobre simplificación y revisión humana de IA, Doble Diamante, SUS y patrones arquitectónicos para sistemas de información en salud.

## Uso del Informe de Hito 4 en el nuevo escrito

**Decisión vigente (2026-12-08).** El escrito de aproximadamente 50 páginas es un trabajo individual nuevo. El Hito 4 se usa como antecedente documental y conceptual; no es el nuevo escrito, no se presenta como una validación del prototipo y conserva su autoría grupal. El nuevo trabajo debe declarar explícitamente qué retoma del Hito 4 y qué aporta como evidencia propia.

El Hito 4 puede aportar:

- la formulación del problema y del “vacío de contexto”;
- el marco de usuarios y perfiles asistenciales;
- el catálogo RF-01 a RF-07 y RNF-01 a RNF-10 como punto de partida, no como resultados;
- la arquitectura de referencia y la separación entre procesamiento local, backend y fuente hospitalaria;
- las referencias normativas y académicas iniciales;
- los vacíos declarados que el nuevo trabajo puede estudiar, en particular RNF-07 (rendimiento medido en dispositivos representativos), la calidad de ASR, la asistencia de redacción y el comportamiento de modelos locales.

El nuevo escrito no debe:

- presentar el Hito 4 como si fuera el nuevo documento;
- afirmar que sus requisitos están implementados o validados sin verificarlos en el repositorio;
- reutilizar participantes, mediciones o resultados inexistentes;
- confundir las capturas de interfaz con evidencia de rendimiento o usabilidad;
- ignorar la autoría grupal del informe y la naturaleza individual de esta nueva línea.

## Formato y estructura del escrito

**Decidido (2026-12-08).** El nuevo trabajo individual se redacta en LaTeX con la plantilla de memoria de titulación UTFSM proporcionada como referencia. La fuente versionada está en `memoria/main.tex`; el plan de páginas y el estado de avance, en `memoria/PLAN.md`.

- **Clase y formato:** `article`, papel carta, 12 pt, una cara, interlineado 1.5, márgenes superior e inferior de 3 cm, izquierdo de 4 cm y derecho de 3 cm.
- **Idioma y citas:** español con babel, citas APA mediante `biblatex` y `memoria/references.bib`.
- **Materia preliminar:** portada, agradecimientos, dedicatoria, resumen y palabras clave, abstract y keywords, glosario/acrónimos, tabla de contenido, índice de figuras e índice de tablas.
- **Cuerpo:** Introducción (con objetivos general y específicos), Estado del Arte, Propuesta de Solución, Requisitos del Sistema, Diseño de Arquitectura del Sistema, Metodología, Resultados y Conclusiones.
- **Cierre:** referencias y anexos.
- **Extensión:** aproximadamente 50 páginas de cuerpo con numeración arábiga, sin contar portada, materia preliminar, referencias ni anexos. La distribución tentativa suma 50 páginas de cuerpo; si la coordinación cuenta el total, se ajustará.
- **Portada:** la profesora guía confirmada es Astrid Lozada Vergara. Quedan como marcadores el título, el nombre del autor, el correferente, el mes y el año. El logo UTFSM se gestiona en Overleaf; la copia local mantiene un recuadro de reserva si falta `memoria/figuras/utfsm.jpg`.
- **Compilación:** `latexmk -pdf main.tex` con TeX Live, `biber` y `biblatex-apa`. El glosario usa el modo `noidx`, por lo que no requiere `makeglossaries`.
- **Estado:** Introducción y Estado del Arte tienen un borrador extenso; Propuesta de Solución tiene un primer borrador; Requisitos, Arquitectura y secciones posteriores siguen pendientes. Se validó anteriormente la estructura y el formato con una compilación TeX/PDF de una copia sin la etapa de bibliografía usando Tectonic. La compilación completa de `main.tex` con TeX Live, `biber` y `biblatex-apa` y la extensión final de las secciones siguen pendientes.
- **Regla de formato:** este es el formato de referencia del nuevo escrito. No se mantiene una versión paralela en Markdown o Word salvo solicitud explícita. El Hito 4 conserva su propio formato y se cita como antecedente.
- **Flujo de redacción:** el contenido se integra progresivamente en `memoria/main.tex` y se revisa en el propio documento o en Overleaf; no se mantiene una versión paralela.

## Enfoque de la investigación

1. Probar diferentes modelos de lenguaje en ejecución local, en el dispositivo móvil objetivo de despliegue de la aplicación.
2. Realizar numerosas pruebas prácticas en el dispositivo móvil y conservar evidencia que permita revisar y reproducir los resultados.
3. Construir progresivamente el escrito de investigación individual, de unas 50 páginas, usando el Hito 4 como antecedente, revisar periódicamente el contenido y ajustar sus afirmaciones a la evidencia obtenida.
4. Mantener separadas las capacidades existentes de CRA, el diseño experimental propuesto, los antecedentes del Hito 4 y los resultados medidos.
5. Registrar las decisiones de enfoque y sus fechas para que el contexto evolucione con el trabajo.

## Decisiones y límites actuales

- El carácter es de investigación individual.
- El escrito de aproximadamente 50 páginas es un trabajo individual nuevo. El Informe de Hito 4 es un antecedente grupal, no el nuevo escrito ni una validación del prototipo; su autoría se conserva y se cita.
- El objeto principal de comparación son diferentes modelos de lenguaje ejecutados en el dispositivo, no servicios cloud.
- La evaluación se realizará únicamente en el Samsung Galaxy S24 FE (8 GB de RAM, 128 GB). Los resultados describirán este equipo y no se generalizarán ni se compararán con teléfonos o tabletas no evaluados.
- El nuevo documento académico se desarrolla por etapas y se revisa de forma continua; la estructura y el formato LaTeX están definidos en `memoria/main.tex`, con borradores iniciales de Introducción, Estado del Arte y Propuesta de Solución.
- No hay resultados experimentales todavía y no se presupone que un modelo sea mejor, adecuado o viable.
- CRA mantiene sus límites de prototipo académico y de uso de datos sintéticos. La investigación no implica aptitud clínica, producción hospitalaria ni autorización para usar datos reales.
- Las afirmaciones sobre leyes, interoperabilidad o cumplimiento deben verificarse a la fecha de redacción del nuevo escrito.

## Propuesta metodológica inicial (por confirmar)

- Usar el PC Windows para preparar modelos, validar prompts y conjuntos de prueba y hacer una preselección funcional; no presentar sus tiempos como rendimiento móvil.
- Usar exclusivamente el Samsung Galaxy S24 FE (8 GB de RAM, 128 GB). La unidad comparada será la configuración de modelo/runtime/parámetros; no se añadirá una comparación entre dispositivos.
- Empezar con la ruta ya existente en CRA: GGUF mediante `llamadart`, con Qwen3-1.7B-Q4_K_M (1,107,409,472 bytes) como baseline/piloto, no como modelo ganador ni selección final. El catálogo ofrece Nanbeige4.3-3B-Q4_K_M (2,793,675,360 bytes), Liquid LFM3-1.7B-Q4_K_M (1,099,627,808 bytes) y Llama-3.2-3B-Instruct-Q4_K_M (2,019,377,600 bytes). Las cuatro opciones comparten Q4_K_M, contexto 8192, salida máxima 1024 y cuatro hilos; esto controla el formato, no las diferencias de arquitectura y tamaño. Las variantes se instalan por separado y una se activa para inferencia.
- Para comparar modelos, fijar la misma aplicación, runtime y configuración experimental cuando sean compatibles; registrar por separado cualquier cambio de backend, cuantización o configuración.
- Ejecutar calidad/latencia en el Galaxy S24 FE con una misma build Android `release`; usar `profile` solo para sesiones de memoria separadas, sin comparar sus tiempos con `release`. Registrar hash de APK y usar únicamente entradas sintéticas.
- Registrar tiempos separados de descarga, verificación/instalación y carga nativa, latencia completa, memoria, estabilidad y estado térmico. El logger ahora captura TTFT, tokens/s y tokens generados con métricas del runtime o tiempos observados desde el cliente; la energía neta de batería y sensores CPU/SoC/GPU/NPU se reportan solo cuando Android los expone y con fuente/estado explícitos. Validar disponibilidad y repetibilidad de cada métrica antes de incluirla en resultados; los métodos y repeticiones se fijarán en el protocolo.
- Evaluar en todos los modelos las tres tareas confirmadas: mejora de redacción de notas (`SynthesisPurpose.improveNoteText`), señalización de entidades (`flagEntities`) y resumen de período (`periodSummary`). La comparación puede aportar evidencia sobre calidad y rendimiento en tareas sintéticas, sin convertirse en validación clínica. NER y resumen se ejecutarán como benchmarks aislados del adaptador; no requieren declarar implementados sus flujos de usuario.
- La ruta de pruebas es Android en el Galaxy S24 FE. El build Android debug con `llamadart` 0.28.0/llama.cpp 1.1.1 y `CRA_LLM_BENCHMARK=true` se compiló y lanzó por Wi-Fi con `pnpm app:run`; los puentes ADB a HAPI/Supabase están restaurados. HAPI contiene 20 recursos `Patient` y 20 `Encounter`, además de recursos clínicos relacionados; el visor CRA consulta solo `metadata` y `Patient?_count=20`. El almacenamiento privado conserva ASR, Qwen y el archivo Liquid BF16 anterior. El ID BF16 ya no está en el catálogo, así que la lógica selecciona Qwen como predeterminado hasta elegir otra variante; Liquid Q4_K_M requiere una descarga separada (~1.10 GB). El catálogo actualizado ofrece Nanbeige y Llama Q4_K_M (~2.79 GB y ~2.02 GB). No se han descargado ni ejecutado las nuevas variantes Q4; falta verificar inferencia, registro y rendimiento con entradas sintéticas.
- NER y resumen no tienen interfaz de usuario completa; para probarlos junto con mejora de notas se necesita un runner reproducible que invoque el adaptador GGUF real con fixtures sintéticos, no el fake de Flutter tests, y no publique ni persista salidas.
- Antes del piloto se deben registrar la versión de Android, la variante de build, el backend disponible, las condiciones de batería/temperatura y la instrumentación que efectivamente pueda usarse.
- La matriz actual no incluye iOS ni requiere adquirir o arrendar un Mac; la información sobre Xcode se conserva solo por el hardware disponible, no como paso del estudio.

## Diseño experimental por definir

Antes de ejecutar la matriz de modelos conviene cerrar estos elementos:

- **Pregunta de investigación (aprobada para el borrador):** qué configuraciones de modelos de lenguaje de tamaño reducido, ejecutadas localmente en el Samsung Galaxy S24 FE, ofrecen un equilibrio viable entre calidad de salida, latencia y uso de memoria para tareas sintéticas de documentación clínica en CRA. El consumo energético se incorporará solo si se valida un método reproducible. Puede refinarse al cerrar el protocolo.
- **Dispositivo:** Samsung Galaxy S24 FE (8 GB de RAM, 128 GB), único dispositivo del estudio. Falta registrar la versión de Android y verificar el build/inferencia nativos.
- **Modelos candidatos:** ADR-026 y el catálogo implementado fijan Qwen3-1.7B-Q4_K_M, Nanbeige4.3-3B-Q4_K_M, Liquid LFM3-1.7B-Q4_K_M y Llama-3.2-3B-Instruct-Q4_K_M con licencias, revisiones y checksums. La decisión unifica el formato de cuantización, pero no la arquitectura ni el tamaño; falta seleccionar qué variantes pasan a la matriz final tras verificar compatibilidad, memoria, latencia y estabilidad en el S24 FE.
- **Runtime y backend:** mantener `llamadart` como baseline si no se justifica cambiarlo; cualquier backend alternativo debe registrarse como variable independiente.
- **Tareas y corpus:** batería confirmada de tres tareas con textos sintéticos en español: mejora de redacción, señalización de entidades y resumen de período. El corpus, las anotaciones y las versiones de prompts quedan pendientes; usar las mismas entradas en todos los modelos.
- **Métricas:** cobertura/omisiones/adiciones no respaldadas y rúbrica de claridad por tarea; validez JSON y precisión/recall/F1 para NER; carga/descarga, latencia completa, tokens, TTFT, tokens/s, PSS/memoria, estabilidad, temperatura directa y estado térmico. El logger instrumenta estas mediciones cuando el runtime y los sensores del S24 FE las exponen; energía es consumo neto de batería del dispositivo, no energía atribuible al modelo. Validar la precisión y repetibilidad de cada fuente antes de analizarla. Separar calidad de rendimiento.
- **Condiciones:** tras descargar/verificar pesos, ejecutar el benchmark sin red para comprobar que la inferencia no depende de conexión; esto no demuestra que toda CRA opere offline. Fijar batería y estado térmico inicial, cerrar apps de fondo, usar la misma build, repeticiones y orden registrado.
- **Evidencia:** manifiesto de configuración, logs crudos, capturas, archivos CSV y guion de análisis. No conservar datos clínicos reales.
- **Análisis:** criterios de inclusión, comparaciones entre configuraciones en el mismo equipo, reporte de medianas y dispersión, y límites de inferencia.

### Preparación del equipo y batería de pruebas (propuesta)

- Antes del piloto, registrar modelo exacto, versión de Android/One UI y parche de seguridad, RAM Plus, espacio libre, estado de batería y build instalada. Completar las actualizaciones antes de comenzar y no cambiar la versión del sistema durante la matriz.
- Mantener fijos y registrar el modo de energía, RAM Plus, brillo, funda y estado de carga. Desactivar ahorro de batería, notificaciones y tareas en segundo plano durante las sesiones; ejecutar desconectado del cargador, en el mismo entorno y solo cuando el estado térmico vuelva a normal. Conservar un registro de temperatura/estado térmico antes y después.
- Habilitar depuración USB para ADB, verificar la conexión física y registrar la traza ligera opt-in idénticamente en todas las corridas del piloto. El logger mide PSS, CPU, energía de batería y sensores disponibles durante cada operación, además de métricas de inferencia y tiempos de ciclo del modelo; añade overhead que se debe informar. Reservar el profiler completo para sesiones separadas y no comparar perfiles instrumentados distintos.
- Descargar cada modelo antes de medir, registrar tamaño/origen/versión y verificar su SHA-256. El tiempo de descarga e instalación se informa aparte y no se mezcla con la latencia de inferencia. Una vez instalado el modelo, probar generación con entradas sintéticas sin conexión y sin publicar notas.
- Para cada configuración, registrar modelo, cuantización, checksum, `llamadart`/backend, versión de app/build, prompt, contexto, hilos, máximo de salida y temperatura. Mantener constantes los parámetros cuando sean compatibles; documentar cualquier excepción.
- **Mejora de nota (tarea principal confirmada):** casos sintéticos con hechos de referencia. Medir cobertura de hechos, omisiones, adiciones no respaldadas, cambios de negación/temporalidad/cantidades y claridad/seguimiento de instrucciones con una rúbrica explícita.
- **Señalización de entidades (benchmark aislado confirmado):** entradas sintéticas anotadas de antemano. Medir validez del JSON, validez de offsets y precisión/recall/F1 por span y tipo. Es evaluación directa del adaptador; no demuestra que exista UI NER en CRA.
- **Resumen de período (benchmark aislado confirmado):** conjuntos sintéticos de eventos fechados con hechos esperados. Medir cobertura, omisiones, afirmaciones no sustentadas/contradictorias y conservación del orden temporal y negaciones. No se presentará como flujo disponible de CRA.
- La evaluación formal incluirá las tres tareas. Como piloto, usar tres casos por tarea (corto, medio y largo) para validar el procedimiento. La propuesta inicial es 12 casos por tarea (4 por longitud) y 3 generaciones por caso con los mismos parámetros; ajustar el volumen tras el piloto y la revisión académica, sin quitar las tareas confirmadas.
- Por modelo, medir cinco cargas desde un proceso nuevo de la app; denominarlas cargas de proceso nuevo, no cargas de caché fría, porque no se limpia la caché del sistema operativo. Medir cada generación desde la invocación del proveedor hasta que devuelve el texto completo; hacer una generación de calentamiento por tarea que no se puntúa y registrar los fallos/timeouts.
- El proveedor sigue devolviendo la respuesta completa a su llamador, pero ahora consume internamente el stream para medir el primer fragmento y recoge tokens/timings del runtime. Reportar fuente de TTFT/duración y fórmula de tokens/s; no asumir conteos cuando el runtime no los informa. El logger de ADR-025 registra además PSS, CPU, RAM y métricas térmicas/energéticas disponibles; informar su método y overhead e incluir sesiones de profiler completas por separado. Reportar medianas e IQR por tarea y longitud, sin un puntaje único que mezcle calidad y rendimiento.
- La temperatura de batería, CPU/SoC, GPU y NPU son canales distintos; las lecturas directas y utilización de aceleradores pueden quedar no disponibles por restricciones Android/vendor. La energía es neta de batería mediante contador o integración estimada de corriente/voltaje y no representa consumo exclusivo de la app. Validar disponibilidad y repetibilidad en el S24 FE antes de tratar estas métricas como resultados.

## Preguntas pendientes

- ¿Qué aporte original y qué delimitación frente al Hito 4 se declararán en la introducción y la metodología del nuevo trabajo individual?
- ¿Qué partes del Hito 4 se citarán como antecedente y cuáles se reformularán con evidencia propia?
- ¿Qué taxonomía de entidades y qué lista de hechos de referencia se fijarán para las tres tareas sintéticas?
- ¿Qué versión de Android y qué variante de build se usarán en el Galaxy S24 FE?
- ¿Qué subconjunto del catálogo se mantendrá en la matriz final, tras medir compatibilidad, memoria, latencia y estabilidad en el S24 FE?
- ¿Qué casos sintéticos y qué esquemas de anotación se prepararán para las tres tareas confirmadas?
- ¿Qué métricas serán relevantes y cuál será el método de cada una?
- ¿Cómo se controlarán las condiciones, repeticiones, versiones y configuración para reproducibilidad?
- ¿Qué título, autor, correferente, mes y año se usarán en la portada?
- ¿Qué subsecciones y evidencia ocupará cada sección para alcanzar las ~50 páginas de cuerpo?
- ¿Se incluirán anexos y con qué contenido?
- ¿Qué fecha de corte y qué estado normativo se declararán en el nuevo escrito?

## Próximos pasos sugeridos

1. Revisar con la profesora guía el borrador actualizado, incluidos objetivos, brecha, aporte y límites de evidencia.
2. Mantener las verificaciones de integración FCE en la ruta autorizada `clinical-record`; el visor HAPI de debug es solo diagnóstico y no debe convertirse en un bypass de autorización. Usar exclusivamente el HAPI/volumen existentes y datos sintéticos. Para continuar la investigación de modelos, verificar en el S24 FE las inferencias de las variantes Q4_K_M y registrar las condiciones de batería/térmicas.
3. Construir y anotar el corpus sintético de las tres tareas; cerrar la rúbrica y los criterios de evaluación.
4. Preparar/validar en el Galaxy S24 FE un runner local para las tres tareas y ejecutar el piloto con Qwen3-1.7B-Q4_K_M; después descargar y probar individualmente Liquid LFM3-1.7B-Q4_K_M, Nanbeige4.3-3B-Q4_K_M y Llama-3.2-3B-Instruct-Q4_K_M.
5. Completar la portada y el material preliminar; redactar las secciones restantes, compilar con bibliografía y verificar la extensión final.

## Registro de cambios de enfoque

### 2026-12-16 — Primeras mediciones comparativas: resumen de período en el S24 FE

- Se ejecutó el resumen de período (`periodSummary`) sobre los 20 casos sintéticos con intervalo común 11–22/10/2026 (`America/Santiago`) para las cuatro variantes Q4_K_M del catálogo, en el Galaxy S24 FE (SM-S721B, Android 17/API 37), build debug con logger opt-in `CRA_LLM_BENCHMARK=true` y `llamadart` 0.28.0/llama.cpp 1.1.1, cuatro hilos, contexto 8192 y salida máxima 1024 tokens.
- Resultados medidos (piloto técnico, no protocolo formal): Qwen3 1.7B completó 20/20 (1 cancelación reintentada; ~1,8 t/s, TTFT medio 79 s); Liquid LFM3 1.7B completó 20/20 (5 `synthesis_incomplete_output` reintentadas; ~7,7 t/s, TTFT medio 45 s, salidas más largas ~755 tokens); Llama 3.2 3B completó 9/20 con 11 casos `case_skipped` por `synthesis_timeout` (TTFT 90–122 s, ~2,1 t/s; excede sistemáticamente el plazo de producción de 3 min); Nanbeige 4.3 3B no completó ningún caso (timeout y terminación de proceso).
- El plazo de inferencia de producción (3 min) no se modificó; los timeouts se documentan como no completados sin reintentos adicionales que alteren el contrato. La persistencia en Supabase (`public.period_summaries`) se verificó: 20 filas Qwen, 20 filas LFM3 y 9 filas Llama del intervalo; las 3 filas extra de Qwen corresponden a pruebas manuales previas con ventanas de noviembre.
- Evidencia exportada con `pnpm llm:benchmark:export` (118 registros, sin prompts/respuestas/IDs) a `memoria/evidencia/llm-benchmark/runs.jsonl`; revisión comparativa escrita en `memoria/evidencia/llm-benchmark/RESUMEN-COMPARATIVO.md`. No se crearon commits.
- Incidentes operativos registrados: caída del túnel ADB reverso a Supabase local (sesión inválida, restaurada con `adb reverse`), bloqueo repetido del teléfono por batería baja sin cargador, y dos terminaciones de proceso por Android durante la carga de modelos (Llama y Nanbeige). Sensores GPU/NPU/SoC no disponibles; energía por integración de corriente/voltaje.
- Queda pendiente: ejecución del protocolo formal (repeticiones, orden aleatorio, condiciones térmicas/batería controladas), corpus anotado con rúbrica de calidad, métricas de las otras dos tareas (mejora de notas y NER) y la comparación de calidad de las salidas. Estas corridas no constituyen resultados experimentales del protocolo ni validación clínica; no se selecciona modelo ganador.

### 2026-12-15 — Métricas ampliadas del logger LLM

- Se amplía el contrato de ADR-025 para registrar tokens generados, TTFT, duración de generación y tokens/s usando métricas de `llamadart`, con fuente explícita cuando TTFT o duración se observan desde la app.
- Se incorporan energía neta de batería (contador energético o estimación por corriente/voltaje), temperaturas directas de CPU/SoC/GPU/NPU y utilización GPU/NPU cuando Android/vendor las exponga. Los valores inaccesibles quedan nulos y etiquetados; la energía y los aceleradores describen el dispositivo, no consumo/actividad atribuible solo al modelo.
- Se registran por separado duración de descarga, verificación/instalación y carga nativa del GGUF. El diario sigue siendo opt-in, local, limitado a Android debug/S24 FE y sin prompts, respuestas ni IDs clínicos.
- Sigue pendiente validar en el teléfono qué sensores/contadores están accesibles y ejecutar inferencias sintéticas con las métricas nuevas. Esta implementación no constituye un resultado experimental ni una validación clínica.

### 2026-12-15 — Matriz LLM unificada en Q4_K_M

- A petición del usuario, las cuatro opciones del catálogo usan ahora Q4_K_M: Qwen3-1.7B, Nanbeige4.3-3B, Liquid LFM3-1.7B y Llama-3.2-3B-Instruct. Las revisiones, tamaños y SHA-256 quedan fijados en el catálogo y ADR-026.
- La decisión reemplaza Liquid BF16 y Llama Q4_1. Conserva `context_size=8192`, `max_tokens=1024` y cuatro hilos de ADR-025. Compartir el formato de cuantización controla una variable, pero arquitecturas, parámetros, plantillas y tamaños de modelo siguen distintos.
- La descarga BF16 ya instalada en el teléfono se conserva sin reutilizarla como Q4 ni borrarla automáticamente. Como su ID deja de existir en el catálogo, la selección volverá al Qwen predeterminado hasta seleccionar y descargar la nueva variante Liquid Q4_K_M.
- El usuario reportó que la prueba manual de Liquid BF16 iba muy lenta; no hay corridas controladas ni resultados comparativos. La inferencia de las variantes Q4_K_M sigue pendiente y se hará solo con datos sintéticos en el Galaxy S24 FE.

### 2026-12-15 — Parámetros comunes para las cuatro variantes LLM

- A petición del usuario, se amplían también Nanbeige4.3-3B-Q4_K_M, Liquid LFM3-1.7B-BF16 y Llama-3.2-3B-Instruct-Q4_1 a `context_size=8192` y `max_tokens=1024`, manteniendo cuatro hilos. Las cuatro entradas del catálogo quedan alineadas con el manifiesto activo Qwen3.
- Esta actualización sustituye la decisión inmediatamente anterior que mantenía los parámetros menores en las alternativas; queda registrada aquí para conservar la secuencia histórica.
- El presupuesto teórico del prompt del resumen sigue siendo 7136 tokens cuando el runtime acepta 8192 de contexto y reserva 1024 para salida más 32 de margen. No se ha verificado en dispositivo que todas las variantes soporten el consumo de memoria/latencia resultante. Se requieren corridas sintéticas por modelo en el Galaxy S24 FE antes de afirmar compatibilidad o rendimiento.

### 2026-12-15 — Contexto Qwen3 y registro por inferencia en el S24 FE

- Se amplía solo la configuración baseline Qwen3 a `context_size=8192` y `max_tokens=1024` (cuatro hilos). El resumen conserva margen de 32; si el motor aplica el contexto completo, quedan 7136 tokens teóricos para prompt renderizado. Las otras variantes conservan sus parámetros hasta probarse. Esto no garantiza que quepa toda hospitalización y no se habilita truncamiento.
- Se implementa con ADR-025 un logger de benchmark opt-in mediante `--dart-define=CRA_LLM_BENCHMARK=true`, limitado a builds Android debug y al modelo de equipo `SM-S721` (Galaxy S24 FE). Registra inicio, muestras cada segundo y cierre por inferencia; incluye modelo/runtime/parámetros/tarea, duración, resultado, longitud, caracteres de entrada y tokens cuando el resumen los mide, PSS, RAM disponible, CPU del proceso, batería y estado térmico.
- El diario incremental queda en el sandbox privado `files/llm-benchmark/events.jsonl`, sin prompt, respuesta, identificadores clínicos ni sincronización. El comando `pnpm llm:benchmark:export -- --device <serial>` verifica el Galaxy S24 FE y exporta/deduplica por `run_id` en `memoria/evidencia/llm-benchmark/runs.jsonl`; las ejecuciones sin cierre normal se conservan como interrumpidas. Q-OPS-03 queda resuelta en ADR-025.
- La temperatura anotada es la de batería; el estado térmico no expone grados del SoC. No se mide energía, TTFT ni tokens/s. El logger no incluye carga inicial del modelo. La traza añade overhead y se etiqueta como build debug/piloto.
- La configuración, instrumentación y exportador tienen pruebas dirigidas, pero no se ejecutó inferencia ni se han producido mediciones. El corpus anotado, la rúbrica, el protocolo final y los resultados siguen pendientes; solo se usarán datos sintéticos y el S24 FE. No cambia la afirmación de que el prototipo no está clínicamente validado.

### 2026-12-14 — Catálogo experimental ampliado y visor HAPI de diagnóstico

- Se agregan como opciones independientes Nanbeige4.3-3B-Q4_K_M, Liquid LFM3-1.7B-BF16 completo y Llama-3.2-3B-Instruct-Q4_1 junto al baseline Qwen3-1.7B-Q4_K_M. Se fijan revisiones, tamaños y SHA-256; el modelo activo se conserva por separado y no se descargan todas las variantes al primer inicio.
- Se actualiza el runtime del proyecto a `llamadart` 0.28.0, cuyo runtime llama.cpp 1.1.1 incluye soporte para las arquitecturas Nanbeige y LFM3. Esta compatibilidad del código fuente aún no equivale a una inferencia verificada en el Galaxy S24 FE.
- Se verifica por ADB Wi-Fi la conectividad del S24 FE con Supabase y HAPI mediante `adb reverse` en 54321/8080. HAPI responde FHIR R4 v4.0.1 y `/fhir/Patient?_count=3` devuelve un `Bundle` con pacientes sintéticos.
- Se añade en CRA una vista exclusiva de builds debug para `CapabilityStatement` y pacientes sintéticos de HAPI. Solo hace GET a loopback y acepta los IDs conocidos del fixture; no modifica el scaffold de ingesta, no persiste FHIR ni lo enlaza con pacientes de Supabase. El viewer pasa pruebas de repositorio/widget.
- El build Android debug con el runtime actualizado se compiló e instaló por Wi-Fi; los archivos anteriores de Qwen y ASR siguen presentes y los endpoints locales responden a través de `adb reverse`. En la prueba física, la lista clínica mostró pacientes seed de Supabase; desde Ajustes se abrió el visor HAPI y se confirmaron FHIR 4.0.1 y 20 recursos `Patient` sintéticos. La consulta implementada es exclusivamente `metadata` y `Patient?_count=20`; por eso no aparece una FCE clínica completa ni se ven allí `Encounter`/`Observation`. La lista clínica sigue leyendo Supabase y la ingesta no está implementada. En el gestor también se vieron Qwen activo/listo y las tres alternativas pendientes con tamaños correctos; no se inició ninguna descarga adicional.
- Tras el último formateo Dart: `flutter analyze --no-pub` pasó y las ocho suites dirigidas de HAPI, Ajustes, catálogo, inventario y configuración de modelos pasaron (73 pruebas). Prettier y markdownlint dirigidos a los archivos modificados pasaron. `pnpm docs:lint` global sigue reportando seis MD060 de alineación en `memoria/PLAN.md`; las comprobaciones dirigidas no reportaron problemas. `git diff --check` y `git diff --cached --check` pasaron; no se ejecutó la suite completa ni se cambió la base de datos.

### Revisión del HAPI persistente existente (2026-12-14)

- A petición del usuario, no se ejecutaron pruebas ni se creó/recreó un servidor. `docker ps` y `docker compose ls` identificaron el contenedor existente `carer-record-hapi-fhir`, del proyecto `carer-record-fhir`, definido en `E:\Carer Record\docker\hapi-fhir\docker-compose.yml`; estaba `Up 9 hours` y publicado solo en `127.0.0.1:8080`.
- El contenedor usa HAPI 8.12.0 fijado por digest y monta el volumen preexistente `carer-record-hapi-data` en `/data/hapi` (volumen creado el 2026-11-13). No se ejecutaron `compose up/down`, bootstrap/seed, reset ni operaciones de borrado.
- La inspección fue de solo lectura vía GET a `_summary=count`: Organization 1, Location 24, Patient 20, Encounter 20, Condition 41, Observation 674, AllergyIntolerance 20, MedicationRequest 20, Procedure 21 y DiagnosticReport 60. El servidor sí contiene la FCE sintética; lo que faltaba en pantalla era que el visor de CRA consultara y presentara esos tipos además de Patient.
- Si más adelante el contenedor está detenido, `docker compose -f "E:\Carer Record\docker\hapi-fhir\docker-compose.yml" -p carer-record-fhir start hapi-fhir` inicia el servicio existente sin crear uno nuevo. No se ejecutó ese comando porque el contenedor ya estaba activo.
- No se descargaron las tres variantes nuevas ni se midieron inferencia, calidad, latencia, memoria, energía o estabilidad.

### Incidente: pantalla de selección de modelos no avanzaba (2026-12-14)

- En el S24 FE, Dictado de hitos y Qwen aparecían `Listo`, pero CRA permanecía en `/setup`. Tras salir de esa pantalla la app llegó a `Cuenta suspendida`; el log mostraba `AuthRetryableFetchException` al refrescar sesión contra `127.0.0.1:54321`.
- Supabase y el HAPI existentes estaban activos en el PC, pero `adb reverse --list` no mostraba puentes. Se restauraron `tcp:54321` y `tcp:8080`; ambos puertos respondieron desde el teléfono. Tras reiniciar la app, abrió `Hospitalizaciones` con los datos seed de Supabase.
- Se corrigió el gate de modelos: `ModelSetupController.refresh()` invalida `modelReadinessProvider` después de actualizar el inventario; `Continuar` navega a `/login`, ruta pública que redirige a la pantalla autenticada cuando ya hay sesión. Se compiló e instaló un APK debug actualizado; no se ejecutaron pruebas en este incidente.
- No se inició ninguna descarga ni se creó/reinició contenedor. Qwen continúa activo y las alternativas siguen pendientes. Captura de la app después de recuperar la navegación: `E:\cra-tmp\opencode\s24fe-current.png`.

### Revisión tras suspender el PC (2026-12-14)

- Al volver, el contenedor HAPI existente `carer-record-hapi-fhir` y los servicios principales de Supabase seguían `Up`; HAPI `/fhir/metadata` y Supabase Auth `/auth/v1/health` respondieron HTTP 200. No hizo falta iniciar ni recrear contenedores.
- El Galaxy S24 FE seguía conectado por ADB, pero `adb reverse --list` estaba vacío. Se restauraron `tcp:54321` y `tcp:8080`, se confirmó conectividad a ambos puertos desde el teléfono y se relanzó CRA.
- Estado final observado en el teléfono: pantalla Hospitalizaciones con datos sintéticos de Supabase. Captura: `E:\cra-tmp\opencode\s24fe-current.png`. No se ejecutaron pruebas ni se descargaron modelos.

### 2026-12-13 — Evaluación limitada al Samsung Galaxy S24 FE

- Se confirma que todas las pruebas se realizarán únicamente en el Samsung Galaxy S24 FE con 8 GB de RAM y 128 GB de almacenamiento; no habrá comparadores de hardware.
- La versión de Android, la variante de build, la ejecución nativa y el método de instrumentación deben verificarse en el equipo antes de medir.
- Se registra una batería de evaluación para mejora de notas, señalización de entidades y resumen de período, separando el flujo implementado de los benchmarks sin UI completa. La inclusión de las tres tareas queda confirmada en la entrada siguiente; muestras y métodos siguen sujetos al piloto y revisión académica. No hay resultados propios.
- Se propone un piloto de tres casos por tarea (corto, mediano y largo) y, sujeto a viabilidad, 12 casos por tarea con tres generaciones por caso/modelo. Se excluye TTFT y tokens/s mientras la ruta no exponga streaming/conteo exacto; la energía queda condicionada a instrumentación válida.

### 2026-12-13 — Tres tareas confirmadas para la batería formal

- Se confirma que todos los modelos se evaluarán en mejora de redacción de notas, señalización de entidades y resumen de período, usando exclusivamente entradas sintéticas en español.
- La mejora de notas se mantiene como tarea principal vinculada al flujo existente. NER y resumen se medirán mediante un benchmark aislado del adaptador y no se describirán como funciones completas de usuario.
- Se mantienen pendientes el corpus anotado, la taxonomía de entidades, la rúbrica final y la validación del harness en Android; los conteos piloto/formales siguen sujetos a revisión.

### 2026-12-13 — Borrador de Propuesta de Solución

- Se redacta en `memoria/main.tex` un primer borrador de la Propuesta de Solución, separando el contexto implementado de CRA, la evaluación experimental propuesta y los resultados aún inexistentes.
- Se documenta la mejora local de redacción como la tarea candidata más cercana al flujo disponible; la inferencia nativa sigue sin verificación y el resumen de período continúa sin estar expuesto como flujo completo.
- Se registra Qwen3-1.7B-Q4_K_M con `llamadart` 0.11.1 y los parámetros del manifiesto como configuración candidata, no como modelo seleccionado ni medido. El runtime se actualiza en la entrada fechada 2026-12-14. Al redactarse este borrador, iPhone 16 Pro e iPad Pro M1 seguían como dispositivos posibles; la selección posterior del Galaxy S24 FE está registrada en la entrada inmediatamente anterior.
- Se actualiza `memoria/PLAN.md`; no cambian la pregunta, el alcance de CRA ni el estado experimental. No se reportan resultados propios ni validación clínica.

### 2026-12-05 — Inicio de la línea de investigación individual

- Se crea la rama de trabajo `llm-test`.
- Se orienta el proyecto a probar diferentes modelos de lenguaje localmente en el dispositivo móvil objetivo de despliegue de CRA.
- Se establece como objetivo construir y revisar progresivamente un escrito académico de unas 50 páginas, respaldado por pruebas en dispositivo móvil.
- Se acuerda almacenar documentos de trabajo en `CONTEXTO/`, ignorados por Git, y mantener este `CONTEXT.MD` versionado como registro maestro.
- Quedan pendientes la pregunta de investigación, el dispositivo, los modelos, el protocolo, las métricas y el índice detallado del escrito.

### 2026-12-05 — Inventario inicial de hardware

- Se registra un PC Windows con 16 GB de RAM y NVIDIA GTX 1080, un iPhone 16 Pro y un iPad Pro M1.
- Se propone usar el PC para preselección/pruebas funcionales y los dispositivos Apple físicos para las mediciones móviles; el iPhone se plantea como candidato principal y el iPad como comparación, pendiente de confirmación.
- Se identifica como pendiente confirmar acceso a macOS/Xcode para la compilación e instrumentación nativa de iOS y precisar el modelo/tamaño/almacenamiento del iPad.
- Se registra como baseline técnico candidato el GGUF Qwen3-1.7B-Q4_K_M que ya declara el manifiesto de CRA, ejecutado con `llamadart`; esto no constituye una selección final ni evidencia comparativa.

### 2026-12-05 — Acceso a Mac y configuración del iPad

- Se confirma que actualmente no hay acceso a un Mac.
- Se precisa el iPad como Pro de 12,9 pulgadas, M1 y 128 GB (8 GB de memoria unificada).
- Se recomienda evaluar primero un Mac mini reciente con Apple Silicon y 16 GB como mínimo; 24 GB o más si también alojará pruebas de modelos. La gama Studio/Max no es necesaria para el flujo iOS descrito.
- Para arriendo remoto queda como requisito comprobar acceso USB al dispositivo físico, Xcode y profiling con Instruments; una máquina que solo entrega builds no basta para la instrumentación completa.
- Quedan pendientes país/ciudad y presupuesto para recomendar ofertas o modalidades concretas.

### 2026-12-05 — MacBook Air M1 considerado

- Se consulta la viabilidad de un MacBook Air M1 con SSD de 256 GB para desplegar CRA en el iPhone 16 Pro y el iPad Pro M1.
- Se mantiene como candidato en evaluación, no como equipo adquirido ni decisión de compra.

### 2026-12-07 — Android y deployment desde Windows investigados

- Se confirma como alternativa posible evaluar un teléfono Android: Flutter documenta setup para desarrollo Android en Windows y deployment a equipos físicos.
- La versión `llamadart 0.11.1` fijada por CRA aparece en pub.dev con soporte de inferencia local GGUF para Android e iOS; falta validar el build y runtime reales de CRA en Android.
- Se aclara que el flujo oficial Flutter para ejecutar/build/deploy iOS usa Xcode; Windows no reemplaza ese toolchain. Servicios como Codemagic o runners macOS de GitHub pueden producir builds iOS, pero no dan por sí solos acceso USB a los dispositivos para perfilarlos con Instruments.
- Se registra que instalar desde Windows un `.ipa` ya compilado con herramientas de sideload es distinto de compilar/desarrollar iOS desde Windows.
- Android queda como opción bajo consideración, no como plataforma ya adoptada en el diseño experimental.

### 2026-12-08 — Antecedentes documentales incorporados

- Se incorporan a `CONTEXTO/` la visión de producto `carer-record.md` y el `Informe de Hito 4 - Desafío 10.pdf` (versión 4.0, 27 de octubre de 2026, 35 páginas).
- Se registra la identificación, autoría, estructura y huellas SHA-256 de ambos documentos.
- Se sintetiza la visión de producto: problema, propuesta de valor, usuarios, información objetivo, rol de la IA, principios y límites.
- Se sintetizan el problema, los RF-01 a RF-07, los RNF-01 a RNF-10, la arquitectura M1-M6, el estado de implementación declarado, la verificación propuesta, la planificación, los riesgos y las referencias del Hito 4.
- Se establece que el Hito 4 es un antecedente grupal y no el escrito de aproximadamente 50 páginas de esta línea individual.
- Se identifican vacíos aprovechables para la investigación: rendimiento en dispositivos representativos (RNF-07), calidad de ASR, asistencia de redacción, resumen de período y verificación del ciclo de borrado.
- Se precisan límites de implementación: ASR y síntesis local tienen evidencia parcial y el resumen de período no está expuesto en la app; no se presentan como capacidades plenamente verificadas.
- Se añaden preguntas pendientes sobre autoría, relación con el Hito 4, pregunta de investigación, dispositivo principal, matriz de modelos y estado normativo aplicable.

### 2026-12-08 — Relación con el Hito 4 definida

- Se confirma que el escrito de aproximadamente 50 páginas será un trabajo individual nuevo.
- El Hito 4 se usará como antecedente documental y conceptual, no como el nuevo escrito ni como validación del prototipo.
- La autoría del nuevo trabajo es individual; la autoría grupal del Hito 4 se conserva y se citará como tal.
- Se retiran de las preguntas pendientes la relación formal y la autoría; queda por delimitar el aporte original y qué partes del Hito 4 se citan.
- Se actualiza el alcance académico en `docs/foundation/03-scope.md`.

### 2026-12-08 — Formato LaTeX y estructura de memoria definidos

- Se adopta la plantilla de memoria de titulación UTFSM como formato de referencia del nuevo escrito individual.
- Se crea `memoria/main.tex` con la estructura solicitada y marcadores de redacción; se añaden `references.bib`, `glosario.tex`, `README.md`, `PLAN.md`, `figuras/` y `.gitignore`.
- Se fija una meta de aproximadamente 50 páginas de cuerpo y una distribución tentativa por sección.
- Se dejan pendientes los datos de portada, el contenido, las referencias reales, la compilación y el conteo final.
- Se validó el esqueleto con Tectonic (TeX/PDF sin `biber`) sobre una copia sin la etapa de bibliografía; la compilación completa de `main.tex` con `biber` y `biblatex-apa` queda pendiente. No se generó una versión final.
- Se actualiza la orientación académica en `docs/foundation/03-scope.md` con el formato y la ubicación de la fuente.

### 2026-12-08 — Pregunta, objetivos y flujo de redacción acordados

- Se aprueban para el borrador la pregunta de investigación y los objetivos general y específicos propuestos.
- Se confirma a Astrid Lozada Vergara como profesora guía.
- Se aclara que el logo UTFSM se gestiona en Overleaf; no es necesario incorporarlo al repositorio local.
- Se acuerda que el asistente redacte el documento por partes y que el autor las integre manualmente en LaTeX/Overleaf. No se mantiene una copia paralela del escrito.
- Se mantiene que el Hito 4 es un antecedente grupal, que no hay resultados experimentales y que el modelo y el dispositivo definitivo siguen abiertos.

### 2026-12-08 — Redacción pospuesta: prioridad a las fuentes

- Se corrige el avance: todavía no corresponde redactar la Introducción ni las secciones del documento.
- El borrador de Introducción entregado se considera descartado y no se integra en `main.tex`.
- La siguiente etapa es construir y verificar una base de fuentes suficiente antes de escribir.
- Se actualiza el estado de la Introducción en `memoria/PLAN.md` a `Pendiente` y se antepone la revisión bibliográfica al orden de escritura.
- Se mantienen la pregunta, los objetivos y el formato como orientación, sujetos a revisión cuando la literatura esté consolidada.

### 2026-12-11 — Plantilla LaTeX UTFSM incorporada y contrastada

- Se incorpora `CONTEXTO/Memoria_USM_Ignacio_Muñoz.zip` como fuente de la plantilla de memoria; el ZIP contiene `main.tex`, `references.bib`, `glosario.tex` y el logo `utfsm.jpg`.
- Se revisaron sus archivos: es una plantilla/esqueleto con marcadores y material de ejemplo (emú/GPS, referencia sobre rugby y texto de relleno); no aporta literatura sobre LLM móviles, protocolo, datos ni resultados de la investigación.
- Se contrastó con `memoria/main.tex`: la copia de `memoria/` ya es una adaptación posterior para CRA, con datos de portada parametrizados, guía de secciones y sin el contenido de ejemplo. Se conserva como fuente de trabajo y no se reemplaza por el ZIP original.
- Se confirma que `memoria/references.bib` y `memoria/glosario.tex` del trabajo deben construirse para la investigación; las entradas de ejemplo del ZIP no se consideran fuentes válidas para el tema.
- No cambia la pregunta, objetivos, alcance ni estado experimental: no se encontraron resultados ni nuevas fuentes académicas en el archivo.

### 2026-12-11 — Papers IEEE descargados localizados y resumidos

- Se localiza el corpus en `E:\\cra-tmp\\opencode\\cra-ieee-papers`, fuera del repositorio: diez PDF con sus extracciones de texto, descargados el 2026-12-07 según los encabezados de IEEE Xplore.
- Se identifican temas de inferencia local móvil y optimización multidimensional (m²LLM), energía del motor de inferencia (YODA), memoria e I/O (H2O), skipping de capas (CALSI), arquitectura de edge móvil (survey MEI), compresión consciente del despliegue (survey Dritsas/Trigka), seguridad de modelos en TEE (SecureLLaMa), resumen clínico (GoT-HCS y MedESM) y SLM móvil con evaluación semántica/energética en HAR.
- Se crea y amplía `memoria/resumen-papers-encontrados.html` con síntesis individual detallada de problema, arquitectura/método, conjuntos, dispositivos, métricas, resultados reportados, lectura crítica, pertinencia y límites de transferencia. Las cifras se atribuyen a los artículos; no son resultados reproducidos por CRA.
- Se añade `memoria/REGISTRO-PAPERS-IEEE.md` como manifiesto reutilizable: relaciona los diez PDF con DOI, claves de `references.bib`, fichas del HTML y checksums SHA-256. El registro explica cómo retomar o recuperar el corpus en otra sesión; los PDF y extracciones siguen almacenados fuera del repositorio.
- La colección amplía la base documental, pero no cierra la revisión bibliográfica: falta verificar metadatos y versiones editoriales, inspeccionar en detalle las tablas/métodos antes de citar, completar BibLaTeX y decidir la matriz experimental.
- Se mantienen pendientes el dispositivo principal, modelos finales, tareas/corpus/métricas definitivos y el protocolo; no hay resultados experimentales propios ni cambios en la pregunta u objetivos.

### 2026-12-11 — Estrategia de bibliografía y redacción acordada

- Se confirma que los diez artículos IEEE —ocho de revista y dos de conferencia— ya fueron revisados a texto completo, incluidos métodos, resultados y limitaciones. La selección combina evidencia móvil directa, estudios de borde, surveys y artículos de resumen clínico; esas categorías y sus límites de transferencia deben mantenerse diferenciados.
- Se acuerda no esperar a tener cerradas todas las fuentes para iniciar la Introducción y el Estado del Arte. Se puede comenzar con las diez revisadas y añadir alrededor de veinte fuentes durante la redacción, en respuesta a vacíos temáticos y antes de cerrar esas secciones.
- Se mantendrá una base candidata de 30–35 fuentes para seleccionar las pertinentes, sin incluir referencias de relleno. Las fuentes deben sostener afirmaciones concretas y añadirse a `memoria/references.bib` cuando se usen.
- Se registra como pregunta pendiente confirmar si la exigencia de “30 citas” se refiere a 30 obras distintas o a 30 apariciones de cita en el texto.
- No cambian la pregunta de investigación, el alcance ni el estado experimental; no hay resultados propios.

### 2026-12-11 — Primer borrador de Introducción y Estado del Arte

- Se aclara que “30 citas” significa treinta obras bibliográficas distintas; se solicita proponer los objetivos general y específicos para el borrador.
- Se completa en `memoria/main.tex` un primer borrador extenso de Introducción y Estado del Arte. Se citan treinta obras académicas distintas y, adicionalmente, el Informe de Hito 4 como antecedente documental grupal.
- Se incorporan en `memoria/references.bib` las obras citadas. Las fuentes se distinguen por tipo y alcance; los resultados de artículos se atribuyen a sus respectivos estudios y no se presentan como mediciones propias. Los textos completos de las obras citadas fueron consultados.
- Los objetivos incluidos son una propuesta de trabajo coherente con la pregunta vigente, sujeta a revisión y al cierre del protocolo. Dispositivo principal, modelos definitivos, tareas experimentales y métodos de medición siguen pendientes; no hay resultados propios.
- Se actualiza `memoria/PLAN.md` para reflejar el estado de borrador. No cambia la orientación de CRA ni su alcance clínico.

### 2026-12-11 — Restricción de procedencia de las fuentes

- La persona autora precisa que solo puede obtener fuentes académicas desde IEEE Xplore, Web of Science Master Journal List y las bases de datos disponibles con la cuenta institucional de Biblioteca USM; recomienda especialmente Elsevier/ScienceDirect.
- Se aclara la procedencia del borrador: diez obras IEEE, quince obras citadas desde arXiv y cinco publicaciones de Oxford University Press, Elsevier, Springer Nature, ACM y Nature, más el informe académico interno Hito 4. Los textos completos se habían consultado, pero eso no prueba que cada fuente se obtuviera por una base institucional permitida.
- Las treinta obras académicas quedan como una selección provisional pendiente de auditoría de acceso e indexación. Las referencias que no puedan localizarse en las bases autorizadas se reemplazarán, y se revisará el texto que dependa de ellas. No cambia la pregunta de investigación ni el alcance de CRA.

### 2026-12-11 — Sustitución y auditoría de la bibliografía

- Se sustituye el conjunto provisional de quince preprints/informes de arXiv y el artículo de ACM FAccT por dieciséis obras publicadas: dos artículos consultados a texto completo en Springer Nature y catorce artículos con texto completo en PubMed Central. Se mantienen las cuatro fuentes académicas ya publicadas y revisadas en PMC y las diez obras IEEE iniciales.
- La selección final queda en treinta obras académicas distintas: diez IEEE Xplore (ocho de revista y dos de conferencia), dos Springer Nature y dieciocho PubMed/PMC; el Informe de Hito 4 sigue como referencia adicional.
- El catálogo A-Z de Biblioteca USM se consultó con la búsqueda PubMed y muestra PubMed Central y PubMed como recursos de acceso abierto. Los identificadores DOI/PMC, títulos, autores y datos de publicación de los registros PMC se contrastaron con NLM; los metadatos Springer se contrastaron con Crossref y las páginas del editor. Se consultaron los textos completos de las treinta obras seleccionadas.
- Se verificaron las revistas en MJL y se documentaron los índices observados, diferenciando SCIE, SSCI y ESCI. La búsqueda por título no localizó una coincidencia exacta para _IEEE Transactions on Artificial Intelligence_; se registra como indexación no confirmada, no como ausencia demostrada.
- Se reescriben las afirmaciones asociadas a los preprints retirados: se evitan detalles de MobileLLM, TinyLlama, Phi-3, Qwen3 como estudio publicado, GPTQ/AWQ/SmoothQuant, Transformer-Lite, PowerInfer-2, HELM, BERTScore/G-Eval/MT-Bench y FActScore. Se añaden estudios de compresión y generación clínica con sus respectivos diseños y límites.
- Se crea `memoria/AUDITORIA-BIBLIOGRAFICA.md` con procedencia por obra, textos completos, estado MJL y una matriz breve de afirmación/evidencia/límite. No cambian la pregunta de investigación, el alcance de CRA ni el estado experimental; no hay resultados propios.

### 2026-12-15 — Integración de `origin/main` y verificación FCE sintética

- `llm-test` avanzó por fast-forward hasta `a9d589f`, que contiene el estado completo de `origin/main`. Se repusieron los cambios locales pendientes de catálogo/modelos y del visor HAPI debug; no se creó ningún commit. La copia de seguridad temporal de Git se conserva como protección adicional.
- La base local preexistente ya tenía los vínculos estructurales, pero no las migraciones aditivas más recientes ni tres cuentas sintéticas del manifest de asignaciones. Se aplicaron las migraciones con `supabase migration up`, se ejecutó `supabase/seed.sql` en una transacción idempotente y se generaron las asignaciones ausentes. No se ejecutó `db:reset`.
- `pnpm env:up` reutilizó Supabase y el HAPI ya activos, cargó mediante bootstrap create-only los recursos sintéticos faltantes y llegó a la etapa de asignaciones; el primer intento se detuvo porque faltaban esas tres cuentas en la base antigua. Tras completar el seed, las asignaciones se generaron y se sirvió `clinical-record` localmente. El contenedor `carer-record-hapi-fhir` y el volumen `carer-record-hapi-data` se conservaron; no se creó ni recreó ningún contenedor.
- En el Galaxy S24 FE se verificó la lista con 20 casos sintéticos y se abrió la ruta autorizada «Ficha clínica electrónica» para `Facundo Valdés` (`CRA-DEMO-11`). La pantalla mostró el episodio abierto y las secciones sintéticas: 2 condiciones, 42 observaciones, 1 medicamento, 1 procedimiento, 3 informes, 1 alergia y 2 administraciones. Captura: `E:\\cra-tmp\\opencode\\s24fe-record-expanded.png`. El visor HAPI debug no se usó para esta ficha.
- Pasaron `flutter analyze`, formato Dart, pruebas dirigidas de `fhir_record`, `fhir_demo`, `patient`, `period_summary`, catálogo/modelos y Ajustes; también las pruebas dirigidas de `clinical-record`, sincronización FHIR y `env`. `functions:lint` y `functions:typecheck` pasaron. No se ejecutó la suite completa ni se descargaron/probaron modelos en esta verificación. El resultado acredita una prueba funcional técnica con datos sintéticos en un dispositivo; no implica validación clínica ni resultados de investigación.
