# Registro de papers IEEE revisados

- **Fecha del inventario:** 2026-12-11
- **Descarga indicada en los encabezados de los PDF:** 2026-12-07
- **Origen observado:** IEEE Xplore
- **Corpus local:** `E:\cra-tmp\opencode\cra-ieee-papers`

## Cómo retomar esta revisión en otra sesión

1. Leer [`../CONTEXTO/CONTEXT.MD`](../CONTEXTO/CONTEXT.MD) para conocer la orientación actual, las decisiones y el estado de la investigación.
2. Consultar este registro para relacionar cada paper con su referencia, archivo de origen y checksum.
3. Abrir el resumen extenso en [`resumen-papers-encontrados.html`](resumen-papers-encontrados.html); los enlaces de la tabla llevan directamente a cada ficha.
4. Usar [`references.bib`](references.bib) como registro bibliográfico canónico y [`AUDITORIA-BIBLIOGRAFICA.md`](AUDITORIA-BIBLIOGRAFICA.md) para la auditoría de procedencia, cobertura MJL y trazabilidad de afirmaciones de las treinta obras citadas en el borrador.

## Estado y alcance del respaldo

La documentación versionable conserva la síntesis crítica de los diez artículos, sus claves BibTeX y DOI, y la relación con los archivos revisados. Los PDF y los `.txt` extraídos **no están dentro del repositorio**: permanecen en la carpeta externa indicada arriba. Los checksums SHA-256 permiten comprobar que un PDF disponible corresponde al inventariado, pero no contienen ni recuperan el archivo. Si la carpeta no está disponible en otra máquina, localizar el artículo por su DOI desde IEEE Xplore, volver a descargarlo por la vía institucional autorizada y comparar el checksum.

Los resultados numéricos resumidos en las fichas son los reportados por cada artículo; no son replicaciones ni mediciones de Carer Record App. La colección sirve como base de lectura y no constituye por sí sola una revisión sistemática ni una matriz experimental homogénea.

## Inventario y huellas de los PDF

Los títulos y DOI completos están en `references.bib`; aquí se incluye la clave estable y el foco de lectura para facilitar su localización. SHA-256 corresponde al PDF local.

| N.º | Paper / tema                                                                                                | Clave BibTeX             | Ficha                                           | PDF local                                | SHA-256 del PDF                                                    |
| --: | ----------------------------------------------------------------------------------------------------------- | ------------------------ | ----------------------------------------------- | ---------------------------------------- | ------------------------------------------------------------------ |
|   1 | Mobile Edge Intelligence for Large Language Models: A Contemporary Survey — edge, arquitectura y despliegue | `qu2025mobileedge`       | [Ficha 1](resumen-papers-encontrados.html#p1)   | `01_mobile_edge_intelligence_survey.pdf` | `6DD32F5FFBE1306D284AF032F80978A4EF42C2BF5A5250434383AB7819DAEBEC` |
|   2 | m²LLM — latencia, energía, compresión de prompt y planificación móvil                                       | `liu2025m2llm`           | [Ficha 2](resumen-papers-encontrados.html#p2)   | `02_m2llm.pdf`                           | `5FD8637D91647703C2C3FAF521851453220D6078AE1867D40DEC85E778F75051` |
|   3 | YODA — eficiencia energética del motor en teléfonos Android/iOS                                             | `huang2026yoda`          | [Ficha 3](resumen-papers-encontrados.html#p3)   | `03_yoda.pdf`                            | `E0A13EBF821F37AAD35FD5E47BA5F31A592BEFE278F52673B74556BF6C107613` |
|   4 | H2O — uso de memoria, carga de pesos e I/O                                                                  | `zeng2026h2o`            | [Ficha 4](resumen-papers-encontrados.html#p4)   | `04_h2o.pdf`                             | `1996192DE1391204CFC59FD9C04E47C00BBFCE3E75A3C5268EFF068E78F4E53C` |
|   5 | CALSI — compresión adaptativa mediante omisión de capas                                                     | `luo2026calsi`           | [Ficha 5](resumen-papers-encontrados.html#p5)   | `05_calsi.pdf`                           | `240B435FD843F0C34856D60B0249354567F2C32D1AE591F7E84E7648D514F8D9` |
|   6 | SecureLLaMa — aislamiento TEE y protección de pesos del modelo                                              | `tang2026securellama`    | [Ficha 6](resumen-papers-encontrados.html#p6)   | `06_securellama.pdf`                     | `8CE08E648C8BB664A1A6F7D61D665AD11A26334428081A3842810354D7DAF139` |
|   7 | Deployment-Aware Compression survey — compresión y benchmarking de edge LLM                                 | `dritsas2026compression` | [Ficha 7](resumen-papers-encontrados.html#p7)   | `07_deployment_compression_survey.pdf`   | `510DE5E5B6345332E471048489A6E1EC3243FFCD0DFAB57F2EC46603B068538C` |
|   8 | GoT-HCS — resumen jerárquico de curso hospitalario                                                          | `alhashmi2026gothcs`     | [Ficha 8](resumen-papers-encontrados.html#p8)   | `08_got_hcs.pdf`                         | `C81FB933738ED32F8886C23F127B71E335F2428119741BAB556E0D38BB0E5EC1` |
|   9 | MedESM — resumen estructurado de notas clínicas con modelo pequeño                                          | `dias2025medesm`         | [Ficha 9](resumen-papers-encontrados.html#p9)   | `09_medesm.pdf`                          | `BD7DBEBD3CF8AA52DE9D1D671EB2B8B003A2E7842EE09047E863AE02CF5D1ED9` |
|  10 | Small Language Model for Real-World HAR — evaluación semántica y energía local                              | `an2025har`              | [Ficha 10](resumen-papers-encontrados.html#p10) | `10_slm_har_energy.pdf`                  | `2A7CC36CE60F51DB70BC5457274C612C0C7BD8B468C110E5DFFD8AA9C3397183` |

## Extracciones de texto

Junto a cada PDF existe una extracción de texto con el mismo nombre base y extensión `.txt`. La extracción permite búsquedas rápidas; para confirmar tablas, ecuaciones, diagramas o una cifra ambigua, volver al PDF. Para YODA también existe `03_yoda_clean.txt`, una copia de trabajo normalizada que se consultó durante la revisión.

## Límites registrados para continuar el trabajo

- Verificar en la fuente editorial cualquier metadato o cifra que vaya a citarse; la ficha extensa no reemplaza al PDF.
- Mantener separados los surveys, los estudios de runtime/sistema, los trabajos de documentación clínica y HAR. Sus resultados no forman una comparación directa.
- No trasladar a CRA resultados de hardware, runtimes, idioma, tarea o métricas distintos como si fueran mediciones propias.
- La cobertura MJL de `IEEE Transactions on Artificial Intelligence` quedó sin confirmación exacta en la auditoría del 2026-12-11; consultar [`AUDITORIA-BIBLIOGRAFICA.md`](AUDITORIA-BIBLIOGRAFICA.md) antes de describir su indexación.
