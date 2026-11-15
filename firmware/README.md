# MediSense ESP32 Firmware

PlatformIO + Arduino firmware for the MediSense wearable node. It reads three
sensors on an **ESP-WROOM-32**, publishes scalar telemetry and a raw ECG
waveform over MQTT-over-TLS, and tolerates short network outages.

> **Demonstration project only.** Readings are not medical diagnoses and must not
> be used for clinical decisions.

## Hardware

| Component | Bus / pin | Purpose |
| --- | --- | --- |
| ESP-WROOM-32 (ESP32 DevKit) | — | MCU + Wi-Fi |
| MAX30102 | I2C `SDA=21`, `SCL=22` | Heart rate + SpO2 (optical) |
| MAX30205 | I2C `SDA=21`, `SCL=22`, address `0x48` | Body temperature |
| AD8232 | `OUTPUT=34`, `LO+=32`, `LO-=33` | Raw ECG waveform + leads-off |
| Status LED | GPIO `2` | Network/MQTT state |

### Wiring notes

- MAX30102 and MAX30205 share the I2C bus. Power both from **3.3 V**, not 5 V.
- `GPIO34` is input-only and lives on ADC1, so it keeps working while Wi-Fi is
  active (ADC2 is unavailable with Wi-Fi on).
- Connect the AD8232 `SDN` pin to **3.3 V** for normal operation. Leave `3.3V`,
  `GND` and the electrode pads wired as in the AD8232 datasheet.
- `LO+` / `LO-` are driven high by the AD8232 when an electrode detaches; the
  firmware forwards that as `leadOff: true`.
- Keep the analog ECG lead away from the Wi-Fi antenna and power wiring to
  reduce noise.

## Software requirements

- [PlatformIO Core](https://docs.platformio.org/en/latest/core/installation/)
  (`pio`) or the VS Code PlatformIO extension.
- USB access to the board (CP210x/CH340 driver, usually preinstalled on Linux).

```bash
pip install --user platformio      # or your preferred install method
pio --version
```

Dependencies are declared in `platformio.ini` and fetched automatically:

- `bblanchon/ArduinoJson` — payload serialization
- `256dpi/MQTT` — TLS MQTT client
- `sparkfun/SparkFun MAX3010x Pulse and Proximity Sensor Library` — MAX30102
  driver plus Maxim's `spo2_algorithm`

## Configuration

1. Copy the template and fill in your values:

   ```bash
   cp include/secrets.example.h include/secrets.h
   ```

2. Edit `include/secrets.h`:

   | Macro | Meaning |
   | --- | --- |
   | `WIFI_SSID` / `WIFI_PASSWORD` | 2.4 GHz Wi-Fi credentials (ESP32 cannot use 5 GHz) |
   | `DEVICE_CODE` | Must match the backend `devices` row and the Mosquitto username (max 32 chars) |
   | `MQTT_HOST` | Broker address reachable from the device (LAN IP for a physical board) |
   | `MQTT_PORT` | `8883` for TLS |
   | `MQTT_USERNAME` / `MQTT_PASSWORD` | Broker credentials (see the infrastructure docs) |
   | `MQTT_TOPIC_PREFIX` | Defaults to `medisense` |
   | `MQTT_CA_CERT` | Optional PEM fallback if `data/ca.crt` is not uploaded |
   | `ALLOW_INSECURE_TLS` | Debug only. Leave `0`; `1` disables certificate checks |

`include/secrets.h` is git-ignored. Never commit real credentials.

Other tunables live in `include/config.h`: pins, `ECG_SAMPLE_RATE_HZ` (250),
`ECG_SAMPLES_PER_BATCH` (250), telemetry interval, connect timeouts and buffer
size.

## Broker TLS and the device trust anchor

The Compose stack generates a development CA and a Mosquitto server certificate.
A physical board reaches the broker through the host's **LAN IP**, so that IP
must be present in the certificate's subject alternative names:

```bash
# infrastructure/.env
MQTT_TLS_SAN=IP:192.168.1.10
```

Then restart the stack so `mosquitto-cert-init` re-signs the server certificate.
The CA is preserved, so devices that already trust it keep working. To force new
certificates, set `MQTT_TLS_FORCE_REGENERATE=true` once and remove it afterwards.

Copy the CA into the firmware filesystem and upload it to LittleFS:

```bash
docker compose -f infrastructure/docker-compose.yml cp \
  mosquitto:/mosquitto/certs/ca.crt firmware/data/ca.crt

cd firmware
pio run -t uploadfs
```

At boot the firmware loads `/ca.crt` from LittleFS. If it is missing it falls
back to `MQTT_CA_CERT` in `secrets.h`; if both are empty and
`ALLOW_INSECURE_TLS=0`, MQTT stays disabled and the serial log says so. If you
re-sign the server certificate with `MQTT_TLS_FORCE_REGENERATE`, re-copy the CA.

## Build and flash

```bash
cd firmware
pio run                 # compile
pio run -t upload       # flash over USB
pio device monitor      # serial log at 115200 baud
```

With the filesystem image (CA certificate):

```bash
pio run -t uploadfs
pio run -t upload
```

For a clean rebuild:

```bash
pio run -t clean
```

## Runtime behavior

```text
setup()
  ├─ I2C init, MAX30205 + MAX30102 init
  ├─ ECG sampler allocation, MQTT client/TLS setup, Wi-Fi start
loop()
  ├─ MAX30102 FIFO drain (always, even offline)
  ├─ Wi-Fi reconnect with backoff
  ├─ on first connect: start SNTP, wait for a plausible clock
  ├─ start the 250 Hz ECG task once the clock is valid
  ├─ MQTT connect/reconnect + drain the offline queue
  ├─ drain one ECG batch per loop iteration
  └─ publish telemetry every TELEMETRY_INTERVAL_MS (5 s)
```

### ECG sampling

A dedicated FreeRTOS task pinned to core 1 wakes every 4 ms
(`1000 / ECG_SAMPLE_RATE_HZ`), reads `analogRead(GPIO34)` with 12-bit resolution
and `ADC_11db` attenuation (≈0–3.3 V), and closes a batch after 250 samples
(1 second). Batches go through a small FreeRTOS queue (`ECG_QUEUE_DEPTH = 20`)
so a slow TLS handshake on the main task never blocks sampling; when the queue
is full the oldest batch is dropped.

The batch timestamp is captured at the **first sample** and kept while the
batch waits for publishing. Samples are published as raw ADC integers
(`0…4095`); no filtering or voltage conversion is applied on the device.

### Telemetry

Every 5 seconds the firmware publishes whichever values are currently valid:

- heart rate and SpO2 from Maxim's algorithm (needs ~4 s of stable finger
  contact after boot),
- body temperature from MAX30205,
- a `signalQuality` of `GOOD` (finger present, HR and SpO2 valid), `FAIR`
  (finger present, one value valid) or `POOR` (otherwise).

If no value is valid the cycle is skipped. Telemetry therefore never publishes
placeholder numbers, which keeps the alert evaluator clean.

### Sequence and message IDs

- `sequence` is monotonic and persisted in NVS (`medisense` namespace). It is
  written every 60 increments to limit flash wear; a power loss can repeat a
  few values, which is harmless because deduplication uses `messageId`.
- `messageId` is `DEVICE_CODE + "-" + kind + "-" + bootNonce + "-" + sequence`
  (for example `ESP32-001-e-1a2b3c4d-42`), where `bootNonce` is a random value
  per boot. Ids stay stable across retries.

### Offline queue

Publishing while disconnected pushes the payload into a bounded in-RAM outbox
(24 entries). When it fills, the **oldest** entry is dropped, prioritizing fresh
data. Replay happens after every successful reconnect and sends the original
`messageId`, so the backend ignores anything already stored. The queue is not
persisted across reboots.

## MQTT contract

Topics (prefix configurable):

```text
medisense/device/{deviceCode}/telemetry   device -> backend   QoS 1
medisense/device/{deviceCode}/ecg         device -> backend   QoS 1
medisense/device/{deviceCode}/status      device -> backend   QoS 1 (retained)
```

The `status` topic uses a retained `{"status":"offline"}` Last Will, replaced by
`{"status":"online","firmwareVersion":"..."}` after connecting. The backend and
Mosquitto ACL are documented in `backend/README.md` and
`infrastructure/doc/api-specification.md`.

Telemetry example:

```json
{
  "deviceCode": "ESP32-001",
  "messageId": "ESP32-001-t-1a2b3c4d-43",
  "sequence": 43,
  "timestamp": "2026-11-14T12:00:05.000Z",
  "measurements": { "heartRate": 78, "spo2": 98, "temperature": 36.72 },
  "signalQuality": "GOOD",
  "firmwareVersion": "0.1.0"
}
```

ECG batch example:

```json
{
  "deviceCode": "ESP32-001",
  "messageId": "ESP32-001-e-1a2b3c4d-42",
  "sequence": 42,
  "timestamp": "2026-11-14T12:00:00.000Z",
  "sampleRate": 250,
  "samples": [2048, 2051, 2067, 2040],
  "leadOff": false,
  "firmwareVersion": "0.1.0"
}
```

The `samples` array contains 250 values in normal operation; the backend accepts
up to 5000 so a device can flush a short burst.

## Testing

### Bench check without a broker

1. Flash the firmware and open `pio device monitor`.
2. Confirm `MAX30102 initialized` and `MAX30205 initialized`. A missing sensor is
   logged but does not stop the device.
3. Confirm `Wi-Fi connected, IP ...`, then `NTP synchronization started`, then
   `Clock synchronized, ECG sampling started`.
4. Breathe on / press the sensors and watch the 5-second telemetry lines.
   `queued=N` shows the offline outbox size.

### Verify the backend receives data

With the Compose stack running:

```bash
# MQTT traffic (uses the broker CA)
docker compose -f infrastructure/docker-compose.yml exec mosquitto \
  mosquitto_sub -h localhost -p 1883 -u medi-backend -P backend-secret \
  -t 'medisense/device/+/ecg' -v

# Stored waveform through the REST API (after logging in)
curl -s -H "Authorization: Bearer $TOKEN" \
  'http://localhost:3000/api/v1/ecg/latest?deviceId='"$DEVICE_ID" | head -c 400
```

In the Flutter app, subscribe to the device and confirm the ECG graph updates
from the `ecg:update` Socket.IO event.

### Simulator-free sanity checks

- Unplug an electrode: the next ECG batch should carry `"leadOff": true`.
- Power off Wi-Fi: telemetry/ECG continue to be sampled; the outbox grows and
  replays on reconnect.
- Move the board out of range and back within 5 minutes: the timestamp is still
  accepted by the backend (which allows timestamps up to 24 hours old).

## Troubleshooting

| Symptom | Check |
| --- | --- |
| `MAX30102 not detected` | 3.3 V power, `SDA=21`/`SCL=22`, pull-ups, sensor not in reset |
| `MAX30205 not detected` | Address `0x48` (`A0`–`A2` low), shared bus wiring |
| `MQTT disabled until a CA certificate is available` | Upload `data/ca.crt` or set `MQTT_CA_CERT` |
| TLS connect fails | `MQTT_HOST` IP must be in the server certificate SAN; re-run `mosquitto-cert-init` |
| `MQTT connect failed (rc=5)` | Wrong username/password or ACL; check the broker log |
| No ECG samples | Clock not synchronized yet; `GPIO34` wiring; `SDN` not tied high |
| Noisy/flat waveform | Electrode contact, `LO+`/`LO-`, cable routing near the antenna |
| Timestamps rejected by backend | Board clock not synchronized (SNTP blocked) |

## Privacy and safety

- The device sends raw ADC values; it does not claim clinical-grade ECG.
- Credentials are compiled into the binary via `secrets.h`. Treat a flashed
  board as holding those secrets and rotate broker passwords if it is lost.
- ECG batches are retained for `ECG_RETENTION_HOURS` (default 24 h) by the
  backend; see `backend/README.md`.
