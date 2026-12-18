#!/usr/bin/env node
import { execFileSync } from "node:child_process";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, isAbsolute, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const repo = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const PACKAGE = "io.carerrecord.carer_record_app";
const REMOTE_LOG = "files/llm-benchmark/events.jsonl";
const DEFAULT_OUTPUT = "memoria/evidencia/llm-benchmark/runs.jsonl";

export function parseExportArgs(argv) {
  if (argv[0] !== "export") {
    throw new Error(
      "Uso: pnpm llm:benchmark:export -- --device <serial> [--output <ruta>]",
    );
  }
  let device;
  let output = DEFAULT_OUTPUT;
  for (let index = 1; index < argv.length; index++) {
    const argument = argv[index];
    if (argument === "--device" || argument === "--output") {
      const value = argv[++index];
      if (!value || value.startsWith("--")) {
        throw new Error(`${argument} requiere un valor.`);
      }
      if (argument === "--device") device = value;
      else output = value;
    } else {
      throw new Error(`Argumento no reconocido: ${argument}`);
    }
  }
  if (!device) throw new Error("Indica el serial del Galaxy S24 FE con --device.");
  return {
    device,
    output: isAbsolute(output) ? output : resolve(repo, output),
  };
}

export function parseRunLog(source, label = "registro del teléfono") {
  const records = [];
  const ids = new Set();
  for (const [index, line] of source.split(/\r?\n/u).entries()) {
    if (!line.trim()) continue;
    let record;
    try {
      record = JSON.parse(line);
    } catch {
      throw new Error(`${label}: JSON inválido en la línea ${index + 1}.`);
    }
    if (
      record?.schema_version !== 1 ||
      typeof record.run_id !== "string" ||
      !record.run_id ||
      !Array.isArray(record.samples) ||
      !record.metadata ||
      !record.metrics
    ) {
      throw new Error(`${label}: registro incompleto en la línea ${index + 1}.`);
    }
    if (!ids.has(record.run_id)) {
      records.push(record);
      ids.add(record.run_id);
    }
  }
  return records;
}

export function foldRunEvents(source, label = "eventos del teléfono") {
  const runs = new Map();
  for (const [index, line] of source.split(/\r?\n/u).entries()) {
    if (!line.trim()) continue;
    let event;
    try {
      event = JSON.parse(line);
    } catch {
      throw new Error(`${label}: JSON inválido en la línea ${index + 1}.`);
    }
    if (event?.schema_version !== 1 || typeof event.run_id !== "string") {
      throw new Error(`${label}: evento incompleto en la línea ${index + 1}.`);
    }
    let run = runs.get(event.run_id);
    if (event.event === "run_start") {
      if (run) throw new Error(`${label}: run_id duplicado en la línea ${index + 1}.`);
      if (!event.metadata || !event.device) {
        throw new Error(`${label}: inicio incompleto en la línea ${index + 1}.`);
      }
      run = {
        schema_version: 1,
        run_id: event.run_id,
        started_at_utc: event.started_at_utc,
        device: event.device,
        metadata: event.metadata,
        metrics: {
          outcome: "interrupted",
          error_code: "process_terminated",
          duration_ms: null,
          prompt_tokens: null,
          output_characters: null,
          output_tokens: null,
          ttft_ms: null,
          tokens_per_second: null,
          energy_consumed_mwh: null,
          energy_measurement: "unavailable",
        },
        samples: [],
        complete: false,
      };
      runs.set(event.run_id, run);
    } else if (!run) {
      throw new Error(`${label}: ${event.event} sin inicio previo en la línea ${index + 1}.`);
    } else if (event.event === "sample") {
      if (!event.sample || typeof event.sample.elapsed_ms !== "number") {
        throw new Error(`${label}: muestra incompleta en la línea ${index + 1}.`);
      }
      run.samples.push(event.sample);
    } else if (event.event === "run_end") {
      if (!event.metrics || typeof event.metrics.outcome !== "string") {
        throw new Error(`${label}: cierre incompleto en la línea ${index + 1}.`);
      }
      run.ended_at_utc = event.ended_at_utc;
      run.metrics = event.metrics;
      run.samples_written = event.samples_written;
      run.sample_errors = event.sample_errors;
      run.complete = true;
    } else {
      throw new Error(`${label}: tipo de evento desconocido en la línea ${index + 1}.`);
    }
  }
  for (const run of runs.values()) {
    if (!run.complete && run.samples.length > 0) {
      const lastSample = run.samples.at(-1);
      run.metrics.duration_ms = lastSample.elapsed_ms;
      if (typeof lastSample.battery_energy_counter_delta_nwh === "number") {
        run.metrics.energy_consumed_mwh =
          lastSample.battery_energy_counter_delta_nwh / 1_000_000;
        run.metrics.energy_measurement = "battery_energy_counter";
      } else if (
        typeof lastSample.battery_current_integration_mwh === "number" &&
        lastSample.battery_current_integration_mwh > 0
      ) {
        run.metrics.energy_consumed_mwh =
          lastSample.battery_current_integration_mwh;
        run.metrics.energy_measurement = "battery_current_integration_estimate";
      }
      if (run.metadata.operation_type === "download") {
        run.metrics.install_duration_ms = lastSample.elapsed_ms;
      } else if (run.metadata.operation_type === "load") {
        run.metrics.load_duration_ms = lastSample.elapsed_ms;
      }
    }
  }
  return [...runs.values()];
}

export async function appendNewRuns(outputPath, source) {
  const incoming = foldRunEvents(source);
  let existingText = "";
  try {
    existingText = await readFile(outputPath, "utf8");
  } catch (error) {
    if (error.code !== "ENOENT") throw error;
  }
  const existing = parseRunLog(existingText, "registro local");
  const records = new Map(existing.map((record) => [record.run_id, record]));
  let changed = 0;
  for (const record of incoming) {
    const previous = records.get(record.run_id);
    if (!previous) {
      records.set(record.run_id, record);
      changed++;
    } else if (
      (!previous.complete && record.complete) ||
      (!previous.complete && record.samples.length > previous.samples.length)
    ) {
      records.set(record.run_id, record);
      changed++;
    }
  }
  if (changed === 0) return 0;

  await mkdir(dirname(outputPath), { recursive: true });
  await writeFile(
    outputPath,
    `${[...records.values()].map((record) => JSON.stringify(record)).join("\n")}\n`,
    "utf8",
  );
  return changed;
}

function adb(args) {
  return execFileSync("adb", args, {
    cwd: repo,
    encoding: "utf8",
    maxBuffer: 50 * 1024 * 1024,
    stdio: ["ignore", "pipe", "pipe"],
  });
}

export async function exportRuns({ device, output, runAdb = adb }) {
  const model = runAdb(["-s", device, "shell", "getprop", "ro.product.model"]).trim();
  if (!/SM[-_]S721[A-Z0-9]*|Galaxy S24 FE/iu.test(model)) {
    throw new Error(`Dispositivo rechazado (${model || "modelo desconocido"}); se requiere Galaxy S24 FE.`);
  }
  const eventLog = runAdb([
    "-s",
    device,
    "exec-out",
    "run-as",
    PACKAGE,
    "cat",
    REMOTE_LOG,
  ]);
  const changed = await appendNewRuns(output, eventLog);
  return { changed, output, model };
}

async function main(argv) {
  const options = parseExportArgs(argv);
  const result = await exportRuns(options);
  console.log(
    result.changed
      ? `Exportados/actualizados ${result.changed} registros (${result.model}) en ${result.output}`
      : `No hay cambios (${result.model}); archivo: ${result.output}`,
  );
}

if (
  process.argv[1] &&
  import.meta.url === pathToFileURL(resolve(process.argv[1])).href
) {
  main(process.argv.slice(2)).catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
  });
}
