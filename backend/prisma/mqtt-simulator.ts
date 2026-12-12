/**
 * Live MQTT telemetry simulator.
 *
 * Publishes realistic telemetry, ECG and status messages to the broker so the
 * backend's REST history and Socket.IO realtime feed are both populated while
 * you develop the mobile app. The backend ingests the messages exactly like a
 * real device would.
 *
 * Run on the host (plaintext broker from infrastructure/docker-compose.yml):
 *   npm run simulate
 *
 * Run inside the backend container (TLS broker):
 *   docker compose exec backend npm run simulate
 *
 * Environment overrides:
 *   SIM_DEVICE_CODE=ESP32-001
 *   SIM_MQTT_URL=mqtt://localhost:1883   (or mqtts://mosquitto:8883)
 *   SIM_MQTT_USERNAME=ESP32-001
 *   SIM_MQTT_PASSWORD=device-secret-001
 *   SIM_MQTT_CA_PATH=/mosquitto/certs/ca.crt
 *   SIM_TELEMETRY_INTERVAL_MS=2000
 *   SIM_ECG_INTERVAL_MS=1000
 *   SIM_STATUS_INTERVAL_MS=15000
 */
import { connect } from "mqtt";
import type { IClientOptions } from "mqtt";
import { readFileSync } from "node:fs";

const DEVICE_CODE = process.env.SIM_DEVICE_CODE ?? "ESP32-001";
const TOPIC_PREFIX = process.env.MQTT_TOPIC_PREFIX ?? "medisense";

const url =
  process.env.SIM_MQTT_URL ?? process.env.MQTT_URL ?? "mqtt://localhost:1883";
const username = process.env.SIM_MQTT_USERNAME ?? DEVICE_CODE;
const password = process.env.SIM_MQTT_PASSWORD ?? "device-secret-001";
const caPath = process.env.SIM_MQTT_CA_PATH ?? process.env.MQTT_CA_PATH;
const rejectUnauthorized =
  (process.env.SIM_MQTT_REJECT_UNAUTHORIZED ?? "true").toLowerCase() !==
  "false";

const telemetryIntervalMs = Number(
  process.env.SIM_TELEMETRY_INTERVAL_MS ?? 2_000,
);
const ecgIntervalMs = Number(process.env.SIM_ECG_INTERVAL_MS ?? 1_000);
const statusIntervalMs = Number(process.env.SIM_STATUS_INTERVAL_MS ?? 15_000);

const topics = {
  telemetry: `${TOPIC_PREFIX}/device/${DEVICE_CODE}/telemetry`,
  ecg: `${TOPIC_PREFIX}/device/${DEVICE_CODE}/ecg`,
  status: `${TOPIC_PREFIX}/device/${DEVICE_CODE}/status`,
};

const options: IClientOptions = {
  clientId: `medisense-sim-${Math.random().toString(16).slice(2, 10)}`,
  username,
  password,
  clean: true,
  reconnectPeriod: 5_000,
  connectTimeout: 10_000,
  rejectUnauthorized,
};

if (caPath) {
  try {
    options.ca = readFileSync(caPath);
  } catch (error) {
    console.error(
      `Cannot read SIM_MQTT_CA_PATH/MQTT_CA_PATH "${caPath}": ${(error as Error).message}`,
    );
    process.exit(1);
  }
}

const client = connect(url, options);

let telemetrySeq = 1;
let ecgSeq = 1;
let publishedTelemetry = 0;
let publishedEcg = 0;

function publish(topic: string, payload: unknown): void {
  client.publish(topic, JSON.stringify(payload), { qos: 1 }, (error) => {
    if (error) {
      console.error(`Publish to ${topic} failed: ${error.message}`);
    }
  });
}

function round2(value: number): number {
  return Math.round(value * 100) / 100;
}

/** Same P-QRS-T morphology used by the seed script. */
function generateEcgSamples(
  sampleRate: number,
  bpm: number,
  batchOffset: number,
): number[] {
  const samples: number[] = new Array<number>(sampleRate);
  const beatPeriod = 60 / bpm;

  for (let i = 0; i < sampleRate; i++) {
    const tTotal = batchOffset + i / sampleRate;
    const phase = (tTotal % beatPeriod) / beatPeriod;

    const pWave = 110 * Math.exp(-Math.pow((phase - 0.16) / 0.032, 2));
    const qWave = -140 * Math.exp(-Math.pow((phase - 0.285) / 0.011, 2));
    const rWave = 1120 * Math.exp(-Math.pow((phase - 0.31) / 0.012, 2));
    const sWave = -360 * Math.exp(-Math.pow((phase - 0.34) / 0.014, 2));
    const tWave = 230 * Math.exp(-Math.pow((phase - 0.54) / 0.055, 2));

    const wander = 24 * Math.sin(tTotal * 1.4);
    const noise = ((i * 37 + batchOffset * 13) % 19) - 9;

    samples[i] = Math.max(
      0,
      Math.min(
        4095,
        Math.round(
          2048 + pWave + qWave + rWave + sWave + tWave + wander + noise,
        ),
      ),
    );
  }

  return samples;
}

function publishTelemetry(): void {
  const now = Date.now();
  const seconds = now / 1000;
  const anomalyIndex = Math.floor(telemetrySeq / 90) % 3;
  const isAnomaly = telemetrySeq % 90 === 0;

  let heartRate = Math.round(76 + Math.sin(seconds / 5) * 6);
  let spo2 = 97 + Math.round(Math.sin(seconds / 9));
  let temperature = round2(36.6 + Math.sin(seconds / 17) * 0.2);
  let signalQuality = "GOOD";

  if (isAnomaly) {
    signalQuality = "FAIR";
    if (anomalyIndex === 0) {
      heartRate = 122;
    } else if (anomalyIndex === 1) {
      spo2 = 90;
    } else {
      temperature = 38.2;
    }
  }

  publish(topics.telemetry, {
    deviceCode: DEVICE_CODE,
    messageId: `sim-${DEVICE_CODE}-${now}-${telemetrySeq}`,
    sequence: telemetrySeq,
    timestamp: new Date(now).toISOString(),
    measurements: { heartRate, spo2, temperature },
    signalQuality,
    firmwareVersion: "sim-1.0.0",
  });

  telemetrySeq += 1;
  publishedTelemetry += 1;
}

function publishEcg(): void {
  const now = Date.now();
  const samples = generateEcgSamples(250, 76, ecgSeq);

  publish(topics.ecg, {
    deviceCode: DEVICE_CODE,
    messageId: `sim-ecg-${DEVICE_CODE}-${now}-${ecgSeq}`,
    sequence: ecgSeq,
    timestamp: new Date(now).toISOString(),
    sampleRate: 250,
    samples,
    leadOff: false,
    firmwareVersion: "sim-1.0.0",
  });

  ecgSeq += 1;
  publishedEcg += 1;
}

function publishStatus(): void {
  publish(topics.status, {
    status: "online",
    firmwareVersion: "sim-1.0.0",
  });
}

let telemetryTimer: NodeJS.Timeout | undefined;
let ecgTimer: NodeJS.Timeout | undefined;
let statusTimer: NodeJS.Timeout | undefined;
let summaryTimer: NodeJS.Timeout | undefined;

function shutdown(code = 0): void {
  if (telemetryTimer) clearInterval(telemetryTimer);
  if (ecgTimer) clearInterval(ecgTimer);
  if (statusTimer) clearInterval(statusTimer);
  if (summaryTimer) clearInterval(summaryTimer);
  client.end(false, {}, () => process.exit(code));
}

client.on("connect", () => {
  console.log(
    `MQTT simulator connected to ${url} as ${username} (device ${DEVICE_CODE})`,
  );
  console.log(
    `Publishing telemetry every ${telemetryIntervalMs} ms and ECG every ${ecgIntervalMs} ms`,
  );

  publishStatus();
  publishTelemetry();
  publishEcg();

  telemetryTimer = setInterval(publishTelemetry, telemetryIntervalMs);
  ecgTimer = setInterval(publishEcg, ecgIntervalMs);
  statusTimer = setInterval(publishStatus, statusIntervalMs);
  summaryTimer = setInterval(() => {
    console.log(
      `Published ${publishedTelemetry} telemetry messages, ${publishedEcg} ECG batches`,
    );
  }, 30_000);
});

client.on("reconnect", () => console.log("Reconnecting to MQTT…"));
client.on("offline", () => console.warn("MQTT client offline"));
client.on("error", (error) => console.error(`MQTT error: ${error.message}`));

process.on("SIGINT", () => shutdown(0));
process.on("SIGTERM", () => shutdown(0));
