import assert from "node:assert/strict";
import { mkdtemp, readFile, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import {
  appendNewRuns,
  exportRuns,
  foldRunEvents,
  parseExportArgs,
  parseRunLog,
} from "./llm-benchmark.mjs";

const record = (runId) => ({
  schema_version: 1,
  run_id: runId,
  metadata: { model_id: "synthetic-model" },
  metrics: { outcome: "success" },
  samples: [],
});

const runEvents = (runId) =>
  [
    {
      schema_version: 1,
      event: "run_start",
      run_id: runId,
      started_at_utc: "2026-12-15T12:00:00.000Z",
      device: { model: "SM-S721B" },
      metadata: { model_id: "synthetic-model" },
    },
    {
      schema_version: 1,
      event: "sample",
      run_id: runId,
      sample: {
        elapsed_ms: 0,
        process_pss_kb: 1000,
        battery_energy_counter_delta_nwh: 1250000,
        battery_current_integration_mwh: 0.4,
      },
    },
    {
      schema_version: 1,
      event: "run_end",
      run_id: runId,
      ended_at_utc: "2026-12-15T12:00:01.000Z",
      metrics: { outcome: "success", duration_ms: 1000 },
      samples_written: 2,
      sample_errors: 0,
    },
  ]
    .map((event) => JSON.stringify(event))
    .join("\n");

test("benchmark export requires a device and defaults to the evidence journal", () => {
  assert.throws(() => parseExportArgs(["export"]), /--device/u);
  assert.equal(
    parseExportArgs(["export", "--device", "s24fe"])
      .output.replaceAll("\\", "/")
      .endsWith("memoria/evidencia/llm-benchmark/runs.jsonl"),
    true,
  );
});

test("benchmark journal parser rejects malformed and incomplete records", () => {
  assert.deepEqual(parseRunLog(`${JSON.stringify(record("run-1"))}\n`).length, 1);
  assert.throws(() => parseRunLog("{oops\n"), /JSON inválido/u);
  assert.throws(() => parseRunLog('{"run_id":"run-1"}\n'), /incompleto/u);
});

test("event folding retains measurements for an inference interrupted by process termination", () => {
  const start = JSON.parse(runEvents("run-crashed").split("\n")[0]);
  const sample = JSON.parse(runEvents("run-crashed").split("\n")[1]);
  const [run] = foldRunEvents(`${JSON.stringify(start)}\n${JSON.stringify(sample)}\n`);
  assert.equal(run.complete, false);
  assert.equal(run.metrics.outcome, "interrupted");
  assert.equal(run.metrics.duration_ms, 0);
  assert.equal(run.metrics.energy_consumed_mwh, 1.25);
  assert.equal(run.metrics.energy_measurement, "battery_energy_counter");
  assert.equal(run.samples.length, 1);
});

test("benchmark export appends unseen run IDs without duplicating prior exports", async () => {
  const directory = await mkdtemp(join(tmpdir(), "cra-llm-benchmark-"));
  const output = join(directory, "runs.jsonl");
  try {
    const first = `${runEvents("run-1")}\n`;
    assert.equal(await appendNewRuns(output, first), 1);
    assert.equal(
      await appendNewRuns(output, `${first}${runEvents("run-2")}\n`),
      1,
    );
    assert.equal(await appendNewRuns(output, first), 0);
    assert.deepEqual(
      (await readFile(output, "utf8"))
        .trim()
        .split("\n")
        .map((line) => JSON.parse(line).run_id),
      ["run-1", "run-2"],
    );
  } finally {
    await rm(directory, { recursive: true, force: true });
  }
});

test("an interrupted exported run is updated when its closing event arrives", async () => {
  const directory = await mkdtemp(join(tmpdir(), "cra-llm-benchmark-recovery-"));
  const output = join(directory, "runs.jsonl");
  try {
    const [start, sample] = runEvents("run-recovered").split("\n");
    assert.equal(await appendNewRuns(output, `${start}\n${sample}\n`), 1);
    assert.equal(await appendNewRuns(output, `${runEvents("run-recovered")}\n`), 1);
    const [saved] = parseRunLog(await readFile(output, "utf8"));
    assert.equal(saved.complete, true);
    assert.equal(saved.metrics.outcome, "success");
  } finally {
    await rm(directory, { recursive: true, force: true });
  }
});

test("device export refuses devices other than Galaxy S24 FE", async () => {
  const calls = [];
  await assert.rejects(
    exportRuns({
      device: "emulator-5554",
      output: "unused.jsonl",
      runAdb: (args) => {
        calls.push(args);
        return "Pixel 7";
      },
    }),
    /Galaxy S24 FE/u,
  );
  assert.equal(calls.length, 1);
});

test("device export reads the private Android journal on Galaxy S24 FE", async () => {
  const directory = await mkdtemp(join(tmpdir(), "cra-llm-benchmark-device-"));
  const output = join(directory, "runs.jsonl");
  const calls = [];
  try {
    const result = await exportRuns({
      device: "192.0.2.10:12345",
      output,
      runAdb: (args) => {
        calls.push(args);
        return args.includes("getprop") ? "SM-S721B" : `${runEvents("run-1")}\n`;
      },
    });
    assert.equal(result.changed, 1);
    assert.equal(calls.length, 2);
    assert.ok(calls[1].includes("run-as"));
    assert.equal(parseRunLog(await readFile(output, "utf8")).length, 1);
  } finally {
    await rm(directory, { recursive: true, force: true });
  }
});
