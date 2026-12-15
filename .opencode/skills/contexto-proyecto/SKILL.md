---
name: contexto-proyecto
description: Mantiene actualizado CONTEXTO/CONTEXT.MD y su registro fechado cuando cambia la orientación, alcance o decisiones de la investigación de CRA.
---

# Mantenimiento del contexto de investigación CRA

Usa este procedimiento cuando una conversación cambie, precise o acuerde la orientación de investigación, sus objetivos, preguntas, alcance, modelos, dispositivo, protocolo, métricas, estructura del escrito, límites o estado de resultados. También úsalo al incorporar documentos de contexto que alteren lo que se considera vigente.

## Procedimiento obligatorio

1. Lee `CONTEXTO/CONTEXT.MD` antes de proponer o aplicar cambios relacionados con el enfoque.
2. Distingue hechos comprobados, decisiones, propuestas, pendientes y resultados experimentales. No conviertas una intención en resultado ni infieras implementación a partir de la documentación.
3. Cuando el usuario cambie o confirme el enfoque, actualiza `CONTEXTO/CONTEXT.MD` en el mismo cambio de trabajo:
   - revisa el resumen y las secciones del estado vigente;
   - añade una entrada fechada en `Registro de cambios de enfoque`, con la fecha actual en formato `YYYY-MM-DD`;
   - conserva las entradas anteriores para mantener el historial;
   - registra explícitamente preguntas pendientes que el cambio deje abiertas.
4. Si una decisión cambia la dirección, el alcance o un contrato de la fundación, actualiza también los documentos canónicos afectados en `docs/foundation/` y las ADR cuando corresponda, siguiendo `AGENTS.md`. El contexto maestro complementa esos documentos y no sustituye sus contratos.
5. No inventes resultados, medidas, fuentes ni detalles de dispositivo/modelo. Presenta la evidencia y las condiciones experimentales antes de incorporar conclusiones al contexto o al escrito.
6. Conserva la política de `CONTEXTO/`: los materiales aportados allí no se versionan; `CONTEXTO/CONTEXT.MD` es la excepción intencional y debe seguir bajo control de versiones. El escrito formal se mantiene en `memoria/`, fuera de `CONTEXTO/`, para versionar su fuente LaTeX.
7. Al terminar, verifica que el archivo maestro está versionado/no ignorado y que el diff está limpio de errores de formato. Resume la actualización y los pendientes relevantes.

## Al redactar partes del escrito

- Redacta en `memoria/main.tex` con el formato de memoria UTFSM y actualiza `memoria/PLAN.md`; no mantengas una versión paralela en Markdown o Word salvo solicitud explícita.
- Construye el documento gradualmente y solicita/revisa secciones de manera iterativa con el usuario.
- Mantén trazabilidad entre pregunta, método, configuración, prueba, resultado y afirmación.
- Declara modelo y versión, runtime, cuantización, dispositivo, condiciones, repeticiones y límites cuando la evidencia esté disponible.
- Evita lenguaje de eficacia clínica o de preparación productiva: el alcance actual es una investigación individual de modelos locales en un prototipo académico.
