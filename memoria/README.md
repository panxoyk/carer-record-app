# Memoria de titulación

Esta carpeta contiene la fuente LaTeX del escrito individual de aproximadamente 50 páginas. El Informe de Hito 4 se usa como antecedente documental y conceptual, no como el nuevo escrito ni como validación del prototipo.

## Archivos

- `main.tex`: documento principal y formato de referencia.
- `references.bib`: referencias en BibTeX/BibLaTeX para APA.
- `AUDITORIA-BIBLIOGRAFICA.md`: procedencia, acceso a texto completo, cobertura MJL y trazabilidad breve de afirmaciones.
- `REGISTRO-PAPERS-IEEE.md`: inventario de los diez papers IEEE revisados, mapeo a las claves BibTeX y checksums de los PDF guardados fuera del repositorio.
- `resumen-papers-encontrados.html`: fichas extensas de los diez artículos y síntesis transversal.
- `glosario.tex`: glosario y acrónimos.
- `PLAN.md`: distribución tentativa de páginas, orden de escritura y checklist.
- `figuras/`: imágenes y logo institucional. Colocar `utfsm.jpg` en esta carpeta.
- `.gitignore`: artefactos de compilación.

## Compilación

Se requiere una instalación de LaTeX con `biblatex-apa`, `biber`, `glossaries`, `babel-spanish` y los paquetes usados por la plantilla. La opción recomendada es:

```bash
latexmk -pdf main.tex
```

Si se compila manualmente con `pdflatex`:

```bash
pdflatex main.tex
biber main
pdflatex main.tex
pdflatex main.tex
```

El glosario usa el modo `noidx` de `glossaries`, por lo que no es necesario ejecutar `makeglossaries`.

## Flujo de trabajo

La redacción se integra progresivamente en `main.tex` y se revisa sobre la fuente LaTeX o en Overleaf; no se mantiene una copia paralela del escrito en Markdown o Word. La Introducción y el Estado del Arte citan treinta obras académicas distintas y el Informe de Hito 4 como antecedente adicional. La Propuesta de Solución tiene un primer borrador; la procedencia de las fuentes y el alcance de las afirmaciones se documentan en `AUDITORIA-BIBLIOGRAFICA.md`. El orden de trabajo y el checklist experimental están en `PLAN.md`.

Para retomar las fuentes en otra sesión, consultar `../CONTEXTO/CONTEXT.MD`, `REGISTRO-PAPERS-IEEE.md`, `resumen-papers-encontrados.html` y `AUDITORIA-BIBLIOGRAFICA.md`, en ese orden. El inventario aclara que los PDF y textos extraídos de los diez papers IEEE están en `E:\cra-tmp\opencode\cra-ieee-papers`, fuera del repositorio; contiene sus checksums y DOI/claves BibTeX para recuperarlos y comprobarlos si esa ruta no está disponible.

## Estado, próximos pasos y consideraciones

- **Estado:** Introducción y Estado del Arte tienen borradores; Propuesta de Solución tiene un borrador inicial. El build Android debug con registro opt-in se compiló y lanzó en el Samsung Galaxy S24 FE. Aún falta verificar la inferencia nativa de las variantes Q4_K_M y no hay resultados experimentales propios.
- **Próximos pasos:** revisar los tres borradores con la profesora guía; redactar Requisitos y Arquitectura; verificar Android/build e inferencia en el Galaxy S24 FE; preparar un runner local para las tres tareas y cerrar corpus/rúbricas. La propuesta de preparación y medición está en [`PLAN.md`](PLAN.md), y el estado de decisiones en [`../CONTEXTO/CONTEXT.MD`](../CONTEXTO/CONTEXT.MD).
- **Consideraciones:** el Samsung Galaxy S24 FE (8 GB RAM, 128 GB) es el único equipo de pruebas; el build e inferencia nativos de las nuevas variantes aún deben verificarse y no hay mediciones. La batería formal incluye mejora de notas, señalización de entidades y resumen de período; NER/resumen se ejecutarán como benchmarks aislados, no como funciones completas de usuario. El catálogo candidato usa Qwen3-1.7B-Q4_K_M, Nanbeige4.3-3B-Q4_K_M, Liquid LFM3-1.7B-Q4_K_M y Llama-3.2-3B-Instruct-Q4_K_M con `llamadart` 0.28.0/llama.cpp 1.1.1. El formato común controla cuantización, pero no iguala arquitecturas ni tamaños; Qwen sigue como baseline inicial, no como ganador. CRA es un prototipo académico con datos sintéticos, no validado clínicamente. El Hito 4 es antecedente grupal, no resultado de esta investigación.
- **Compilación:** al 2026-12-13 no están disponibles `latexmk`, `biber`, `pdflatex` ni `tectonic` en el entorno, por lo que la compilación completa de `main.tex` sigue pendiente.

## Estado de validación

La estructura se compiló anteriormente con Tectonic sobre una copia sin la etapa de bibliografía para comprobar portada, materia preliminar, glosario, índices y secciones. Esa validación no ejecutó `biber`; la compilación completa del borrador actual de `main.tex` con TeX Live, `biber` y `biblatex-apa` debe verificarse antes de entregar. El PDF de validación no se versiona.

## Notas de la plantilla

- Se usa `letterpaper` en lugar de `letter` para que la clase `article` aplique el tamaño de papel.
- Las opciones de `caption` se unificaron en una sola carga para evitar un conflicto de opciones.
- `txfonts` se carga después de `amsmath` para evitar la redefinición de `\iint`.
- El glosario usa `noidx` y sus entradas se definen en el preámbulo.
- La materia preliminar usa numeración romana en mayúsculas para evitar un conflicto entre `babel` español y `glossaries`; el cuerpo usa numeración arábiga.
- El logo oficial se gestiona en Overleaf; la copia local no lo versiona y la portada muestra un recuadro de reserva mientras no se coloque `utfsm.jpg` en `figuras/`.

## Antes de entregar

1. Completar los datos de portada en la versión de Overleaf: título, autor, correferente, mes y año.
2. Reemplazar los marcadores `[Pendiente de redacción.]` de cada sección.
3. Revisar que cada cita corresponda a una fuente incluida en `references.bib` y a una afirmación respaldada; la procedencia actual está documentada en `AUDITORIA-BIBLIOGRAFICA.md`.
4. Revisar que cada figura y tabla tenga título y fuente.
5. Verificar el conteo de páginas del cuerpo contra `PLAN.md`.
6. Confirmar que no haya datos clínicos reales ni afirmaciones de eficacia clínica.
7. Compilar y revisar la portada, los índices, las referencias y los anexos.

## Reglas de contenido

- El documento es un trabajo individual nuevo; citar el Hito 4 como antecedente grupal.
- No reutilizar participantes, mediciones, resultados ni validaciones inexistentes del Hito 4.
- Distinguir siempre entre capacidades implementadas, diseño experimental, resultados medidos y límites.
- Usar datos sintéticos o no sensibles; no incorporar información clínica real.
- No afirmar eficacia clínica, seguridad productiva ni cumplimiento normativo garantizado.
- Mantener el formato LaTeX como única fuente del escrito; no crear versiones paralelas en Markdown o Word salvo solicitud explícita.
