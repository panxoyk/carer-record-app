# Plan de escritura de la memoria

## Meta de extensión

- **Cuerpo:** aproximadamente 50 páginas con numeración arábiga.
- **No contabilizado:** portada, agradecimientos, dedicatoria, resumen, abstract, glosario, tabla de contenido, índices, referencias y anexos.
- Si la coordinación académica cuenta el total del documento, reducir el cuerpo a unas 40 páginas para dejar espacio al material preliminar y a las referencias.
- Los conteos son una guía de trabajo, no una medición realizada.

## Distribución tentativa

| Sección                            | Páginas objetivo | Contenido principal                                                                                                                             | Evidencia o fuente                                    | Estado                      |
| ---------------------------------- | ---------------: | ----------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------- | --------------------------- |
| Introducción                       |                5 | Contexto, motivación, problema, pregunta, objetivos, alcance, aporte y organización.                                                            | Visión de producto, Hito 4, literatura                | Borrador; fuentes auditadas |
| Estado del Arte                    |                9 | Modelos pequeños, cuantización, runtimes móviles, evaluación de calidad y eficiencia, contexto clínico y brecha.                                | Literatura revisada y referencias APA                 | Borrador; fuentes auditadas |
| Propuesta de Solución              |                5 | Propuesta de investigación, relación con CRA, configuración candidata, evaluación y límites.                                                    | Diseño propio, código y Hito 4 como antecedente       | Borrador inicial            |
| Requisitos del Sistema             |                5 | Requisitos funcionales y no funcionales del prototipo y del protocolo experimental; criterios de aceptación.                                    | Hito 4, fundación de CRA y protocolo                  | Pendiente                   |
| Diseño de Arquitectura del Sistema |                6 | Arquitectura de CRA, runtime local, fuente sintética, backend y componentes de medición.                                                        | Código, ADR y diagramas                               | Pendiente                   |
| Metodología                        |                7 | Pregunta, modelos, runtime, cuantización, corpus sintético de tres tareas, métricas, condiciones, repeticiones y análisis en un único teléfono. | Protocolo experimental y manifiestos de configuración | Pendiente                   |
| Resultados                         |                9 | Resultados medidos, tablas, figuras, dispersión, errores y límites; separar calidad de rendimiento.                                             | Logs, CSV, capturas y ejecuciones reproducibles       | Pendiente                   |
| Conclusiones                       |                4 | Respuesta a la pregunta, síntesis de evidencia, límites, aporte y trabajo futuro.                                                               | Resultados y discusión                                | Pendiente                   |
| **Total cuerpo**                   |           **50** |                                                                                                                                                 |                                                       |                             |
| Referencias                        |             2--4 | Bibliografía en APA.                                                                                                                            | `references.bib`                                      | Pendiente                   |
| Anexos                             |         Opcional | Instrumentos, configuraciones, tablas extensas, guiones de prueba.                                                                              | Material complementario                               | Pendiente                   |

## Orden de escritura y estado

El borrador cita treinta obras académicas distintas y el Informe de Hito 4 como antecedente grupal adicional. La auditoría de procedencia y acceso está registrada en [`AUDITORIA-BIBLIOGRAFICA.md`](AUDITORIA-BIBLIOGRAFICA.md): se conservan diez obras IEEE (ocho revistas y dos conferencias), se incorporan veinte artículos procedentes de Springer Nature y PubMed/PMC disponibles en el catálogo de Biblioteca USM, y se revisaron las afirmaciones afectadas. La cobertura MJL se distingue entre SCIE, SSCI y ESCI; el registro exacto de _IEEE Transactions on Artificial Intelligence_ no se confirmó.

1. Revisar con la profesora guía la Introducción y el Estado del Arte, incluidos objetivos, brecha, aporte esperado y límites de evidencia.
2. Completar la portada, agradecimientos, dedicatoria, resumen y abstract.
3. Revisar la Propuesta de Solución con la profesora guía; redactar Requisitos y Arquitectura.
4. Cerrar el corpus y las anotaciones de las tres tareas; redactar Metodología para el único dispositivo, Samsung Galaxy S24 FE, registrando versión de Android, build e instrumentación.
5. Verificar el build/runtime y el runner en el Galaxy S24 FE; ejecutar el piloto y completar Resultados solo con evidencia obtenida; redactar Conclusiones.
6. Completar referencias, anexos, índices y conteo de páginas; compilar con la cadena completa de LaTeX/Biber.

## Checklist de evidencia experimental

- [ ] Pregunta de investigación e hipótesis.
- [ ] Modelos candidatos, familia, tamaño, licencia y checksum.
- [ ] Runtime y versión.
- [ ] Cuantización y configuración de inferencia.
- [ ] Samsung Galaxy S24 FE (8 GB RAM, 128 GB), versión de Android, variante de build y condiciones de ejecución; ningún otro dispositivo en la matriz.
- [ ] Corpus sintético y tareas.
- [ ] Prompts y versiones.
- [ ] Condiciones de ejecución: batería, temperatura, modo avión, carga en frío/caliente.
- [ ] Repeticiones y orden de ejecución.
- [ ] Métricas de calidad y rúbrica.
- [ ] Métricas: descarga/verificación/carga, latencia completa, tokens, TTFT, tokens/s, PSS/memoria, estabilidad, energía neta de batería y temperaturas/utilización disponibles; validar precisión y disponibilidad antes de analizarlas.
- [ ] Logs crudos, CSV y figuras reproducibles.
- [ ] Límites y amenazas a la validez.

## Preparación del teléfono y protocolo de pruebas (borrador)

### Preparar el Galaxy S24 FE

1. Antes de iniciar, registrar el número de modelo, Android, One UI, parche de seguridad, RAM Plus, espacio libre y build de CRA. Completar actualizaciones antes del piloto y congelar esas versiones durante la matriz.
2. Instalar o verificar Android Platform Tools/ADB y el controlador USB Samsung en Windows. Habilitar opciones de desarrollador y depuración USB. Comprobar conexión y recolectar una ficha inicial con:

   ```powershell
   adb devices -l
   adb shell getprop ro.product.model
   adb shell getprop ro.build.version.release
   adb shell getprop ro.build.version.sdk
   adb shell getprop ro.build.version.security_patch
   adb shell dumpsys battery
   adb shell dumpsys thermalservice
   ```

   Guardar la salida junto al identificador de sesión; temperatura o sensores no disponibles se anotan como tales.

3. Mantener fijos modo de energía, RAM Plus, brillo, tasa de refresco, funda y conectividad; desactivar ahorro de energía, brillo adaptativo, notificaciones y tareas de fondo. Como punto inicial, usar brillo fijo de 50% y comenzar cada bloque entre 60–80% de batería, desconectado del cargador; registrar los valores exactos. Esperar a que el estado térmico vuelva a normal entre sesiones y no cambiar ajustes a mitad de la matriz.
4. Descargar un modelo por vez, verificar SHA-256 y registrar tamaño y espacio libre. La descarga/verificación es una prueba de instalación separada; no se mezcla con inferencia. Después de instalar los pesos, hacer una prueba local sin red con texto sintético. No publicar los borradores de prueba.
5. Usar la misma build Android `release` para calidad/latencia y la misma configuración de runtime/backend para todos los modelos cuando sea compatible; usar `profile` únicamente en sesiones separadas de memoria y no comparar sus latencias con `release`. Registrar hash de cada APK. La matriz candidata usa Q4_K_M para los cuatro modelos y fija contexto 8192, cuatro hilos, máximo 1024 tokens, temperatura 0.2 y razonamiento interno desactivado; registrar y justificar cualquier excepción. El formato de cuantización compartido no iguala arquitecturas ni tamaños. Congelar versión de prompts y entradas. Preparar cada caso dentro del límite efectivo del contexto; estratificar por 50–100, 101–250 y 251–500 palabras y registrar conteo exacto.
6. Ejecutar en el Galaxy físico, no en emulador. Mantener el logger opt-in idéntico para cada corrida instrumentada, declarar que requiere build `debug` y reportar su overhead; hacer sesiones de memoria con profiler por separado. Sortear el orden de los modelos entre sesiones y dejar enfriar el teléfono entre bloques.

Para memoria, escoger antes del piloto un único método entre Android Studio Profiler o Perfetto y mantenerlo para todos los modelos; `adb shell dumpsys meminfo <PID>` sirve como captura auxiliar de PSS, no como pico de memoria. No usar el mismo perfilador durante las corridas de latencia. Registrar el cambio térmico del dispositivo; la energía del logger es neta de batería del equipo, medida por contador energético o integración estimada de corriente/voltaje, no por porcentaje ni atribuible solo a CRA.

### Pruebas idénticas para cada configuración de modelo

Las tres tareas están confirmadas. Mejora de notas se ejecuta como tarea principal; NER y resumen se ejecutan mediante el runner local del adaptador, pues no tienen UI completa. Los tests Flutter con fake no cuentan como pruebas experimentales de los modelos.

| Prueba                                        | Casos y salida                                                                                                                                                                                    | Métricas por modelo                                                                                                                                                                                                                      |
| --------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Disponibilidad e instalación                  | Instalar pesos, comprobar checksum y cargar el motor.                                                                                                                                             | Instalación verificada, tamaño, espacio libre, tiempo de descarga separado, éxito/error de carga y latencia de `load`. Cinco cargas desde proceso nuevo; no llamarlas “caché fría”.                                                      |
| Mejora de redacción — principal               | Nota sintética con hechos esperados; tres longitudes (50–100, 101–250, 251–500 palabras).                                                                                                         | Cobertura de hechos, omisiones, afirmaciones sin respaldo, contradicciones, preservación de negación/tiempo/cantidades/unidades y rúbrica de claridad/instrucciones 0–2.                                                                 |
| Señalización de entidades — benchmark aislado | Texto sintético anotado en spans/tipos; invocar el proveedor directamente.                                                                                                                        | JSON válido, offsets válidos, precisión/recall/F1 con coincidencia exacta span+tipo, falsos positivos/negativos. No equivale a UI NER implementada.                                                                                      |
| Resumen de período — benchmark aislado        | Eventos sintéticos fechados con hechos esperados; invocar el proveedor directamente.                                                                                                              | Cobertura/omisión de hechos, afirmaciones no respaldadas o contradictorias, orden temporal y negaciones. No equivale a una función de CRA desplegada.                                                                                    |
| Generación y recursos                         | Batería formal de tres tareas; piloto de tres casos por tarea y propuesta de 12 por tarea (4 por longitud), con 3 generaciones/caso/modelo. Una generación de calentamiento por tarea se excluye. | Latencia total; tokens de salida, TTFT y tokens/s del runtime/stream; energía neta de batería y sensores directos/aceleradores si accesibles; longitud y resultado. PSS/peak en sesión separada; estado térmico y batería antes/después. |

Para nota y resumen, calcular cobertura como `hechos esperados reproducidos correctamente / total de hechos esperados`; registrar por separado omisiones y afirmaciones añadidas sin respaldo. Contar cambios de negación, tiempo, cantidades o unidades como errores semánticos críticos. La rúbrica de claridad/seguimiento es 0 = inutilizable/incumple, 1 = parcialmente útil/requiere correcciones importantes, 2 = claro/ajustado con cambios menores. Para NER, considerar acierto solo la coincidencia exacta de límites del span y etiqueta; reportar precisión, recall y F1 micro, más JSON inválido y offsets fuera del texto. Para resumen, añadir el porcentaje de pares de eventos conservados en orden temporal. Preparar estos gold labels antes de ejecutar modelos; el modelo evaluado no se usa como juez de su propia salida.

Para cada configuración se guardará modelo/versión/cuántización, SHA-256, runtime/backend, versión de app y Android, parámetros, prompt/caso/run, longitud de entrada, carga/latencia, salida sintética, errores y medidas disponibles. Resumir latencias con mediana e IQR por tarea y longitud; reportar calidad por tarea, sin un puntaje global que mezcle calidad y velocidad.

El proveedor devuelve la respuesta completa a su llamador, aunque consume internamente el stream para medir TTFT y obtiene el conteo/duración del runtime. Los datos no disponibles quedan nulos; tokens/s usa el conteo real de salida sobre duración de generación e incluye TTFT. El logger complementario de energía/sensores requiere build `debug`, mide el dispositivo y no atribuye el consumo al modelo; se validará en el S24 FE antes de usar estas medidas como resultados. Tras el piloto se revisarán el tamaño final del corpus, la rúbrica y la factibilidad del harness directo para NER y resumen; las tres tareas ya están confirmadas.

## Reglas de afirmación

- No presentar el Hito 4 como el nuevo escrito ni como validación del prototipo.
- No reutilizar participantes, mediciones, resultados ni puntajes que no existan.
- No confundir capturas de interfaz con evidencia de usabilidad o rendimiento.
- No afirmar eficacia clínica, seguridad productiva ni cumplimiento normativo garantizado.
- No seleccionar un modelo ganador antes de contar con evidencia.
- Declarar siempre modelo, versión, runtime, cuantización, dispositivo, condiciones y repeticiones cuando se reporte una medición.
