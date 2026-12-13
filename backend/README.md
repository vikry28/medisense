# MediSense Backend

Real-time health monitoring backend built with **NestJS 11**, **PostgreSQL**, **Prisma**, **MQTT** and **Socket.IO**.

The backend:

- serves the REST API used by the Flutter app,
- consumes telemetry from ESP32 devices (or the MQTT simulator) over MQTT,
- validates, deduplicates and persists measurements,
- stores raw ECG waveform batches for the live graph,
- evaluates per-user thresholds and creates alerts,
- pushes measurements, ECG batches, device status and alerts to authenticated Socket.IO clients.

> This is a portfolio / demonstration project. Measurements and alerts are not medical diagnoses and must not be used for clinical decisions.

Related documents:

- [`../infrastructure/doc/architecture.md`](../infrastructure/doc/architecture.md)
- [`../infrastructure/doc/api-specification.md`](../infrastructure/doc/api-specification.md)

## Stack

| Layer | Technology |
| --- | --- |
| Runtime | Node.js 26 LTS, TypeScript 5.9 |
| Framework | NestJS 11 (Express) |
| Database | PostgreSQL 18, Prisma 6 |
| Real-time | Socket.IO 4 |
| IoT | MQTT 5 (`mqtt` package), Eclipse Mosquitto 2 |
| Auth | Argon2id, JWT access token + rotating opaque refresh token, email OTP verification |
| Mail | nodemailer (`console` or `smtp` transport) |
| Validation | class-validator / class-transformer |
| Documentation | Swagger / OpenAPI at `/docs` |
| Logging | pino (`nestjs-pino`) with secret redaction |

## Quick start (Docker)

Docker Compose lives in `../infrastructure`.

```bash
cd infrastructure
cp .env.example .env       # change all secrets for anything other than local dev
docker compose up -d --build
```

The backend container:

1. waits for PostgreSQL,
2. runs `prisma migrate deploy`,
3. starts the API on <http://localhost:3000>.

Seed demo data once the stack is healthy:

```bash
docker compose exec backend npx prisma db seed
```

Then:

- API: <http://localhost:3000/api/v1>
- Swagger: <http://localhost:3000/docs>
- Readiness: <http://localhost:3000/health/ready>
- Mailpit (verification emails): <http://localhost:8025>

New registrations must verify their email before they can log in. In the
Compose stack, the 6-digit code is delivered to Mailpit.

### Seeded accounts

| Role | Email | Password |
| --- | --- | --- |
| User | `demo@medisense.local` | `Demo1234!` |
| User | `pasien@medisense.local` | `Pasien1234!` |
| Admin | `admin@medisense.local` | `Admin1234!` |
| Unverified | `unverified@medisense.local` | `Demo1234!` |

All accounts except the unverified one are seeded as already verified, so login
returns tokens immediately.

### Seeded devices

| Device | Owner | State | Pairing |
| --- | --- | --- | --- |
| `ESP32-001` | demo | ONLINE | pre-paired |
| `ESP32-003` | demo | ONLINE | pre-paired |
| `ESP32-004` | pasien | OFFLINE | pre-paired |
| `ESP32-005` | admin | ONLINE | pre-paired |
| `ESP32-002` | — | OFFLINE | code `123456` (valid 30 days) |

### Seeded telemetry

The seed is **re-runnable**: every run first deletes the previously generated
`seed-` telemetry and regenerates it relative to the current time, so REST and
WebSocket history stays fresh without wiping user-created rows.

For each paired device it creates:

- ~7 days of measurements with tiered density (1 h buckets, 15 min buckets,
  5 min buckets and 1 min buckets) so every history range returns data.
- Continuous one-second ECG batches (250 Hz) covering the last 2 minutes, so the
  10 s, 30 s and 2 min presets return a waveform.
- Clinical anomalies (high/low heart rate, low SpO2, high temperature) linked to
  `READ` and `UNREAD` alerts, plus device-connection alerts.
- Default alert configurations for every account.

Re-run the seed whenever you want the demo data re-anchored to "now".


> The host PostgreSQL port defaults to **5433** because port 5432 is commonly already in use. Change `POSTGRES_PORT` in `infrastructure/.env` if needed.

## Local development (without Docker)

Requirements: Node.js 26+ (see `.nvmrc`), PostgreSQL 14+ (for `date_bin`), Mosquitto 2+.

```bash
cp .env.example .env
npm install
npx prisma migrate deploy
npx prisma db seed
npm run start:dev
```

The default `.env` expects PostgreSQL on `localhost:5433` and MQTT on
`localhost:1883` (plaintext, convenient for a host-run backend).
`MAIL_TRANSPORT=console` writes verification codes to the application log, so a
local SMTP server is optional. To use Mailpit from Compose while the API runs on
the host, set `MAIL_TRANSPORT=smtp`, `SMTP_HOST=localhost` and `SMTP_PORT=1025`.

If you run only PostgreSQL/Mosquitto from Compose while the API runs on the host, use:

```bash
cd infrastructure
docker compose up -d postgres mosquitto-init mosquitto-cert-init mosquitto
```

The Compose broker also exposes TLS on `localhost:8883`. To use it from a
host-run backend, copy the development CA out of the volume and point the client
at it:

```bash
docker compose cp mosquitto:/mosquitto/certs/ca.crt ./ca.crt
# .env
MQTT_URL=mqtts://localhost:8883
MQTT_CA_PATH=./ca.crt
MQTT_REJECT_UNAUTHORIZED=true
```

## Environment variables

See `.env.example`. Important values:

| Variable | Default | Notes |
| --- | --- | --- |
| `DATABASE_URL` | `postgresql://...@localhost:5433/medisense` | PostgreSQL connection string |
| `JWT_ACCESS_SECRET` | dev secret | Minimum 32 characters; change outside development |
| `JWT_ACCESS_TTL_SECONDS` | `900` | Access token lifetime |
| `JWT_REFRESH_TTL_DAYS` | `30` | Refresh token lifetime |
| `PAIRING_CODE_PEPPER` | dev pepper | Must match the seed when generating pairing codes |
| `PAIRING_ALLOW_DEVICE_CODE` | `true` in `.env.example` | Allow pairing with `deviceCode` alone; **must be `false` in production** |
| `EMAIL_OTP_PEPPER` | dev pepper | Minimum 16 characters; HMAC key for stored OTP hashes |
| `EMAIL_OTP_TTL_MINUTES` | `10` | Verification code lifetime |
| `EMAIL_OTP_MAX_ATTEMPTS` | `5` | Failed attempts before a code is locked |
| `EMAIL_OTP_RESEND_COOLDOWN_SECONDS` | `60` | Minimum wait between resends |
| `GOOGLE_CLIENT_IDS` | empty | Comma-separated web/iOS OAuth client IDs accepted by `POST /auth/google`; empty disables Google sign-in |
| `WEBAUTHN_ENABLED` | `false` | Enable passkey registration and login |
| `WEBAUTHN_RP_ID` | `medisense.local` | WebAuthn relying-party ID (the domain that serves the asset links) |
| `WEBAUTHN_RP_NAME` | `MediSense` | Human-readable relying-party name |
| `WEBAUTHN_ORIGINS` | `https://medisense.local` | Comma-separated expected origins, including `android:apk-key-hash:<hash>` when needed |
| `WEBAUTHN_CHALLENGE_TTL_SECONDS` | `300` | Single-use challenge lifetime |
| `ANDROID_PACKAGE_NAME` | `com.example.medisense_app` | Package name published in `/.well-known/assetlinks.json` |
| `ANDROID_SHA256_CERT_FINGERPRINTS` | empty | Comma-separated SHA-256 signing fingerprints for Digital Asset Links |
| `APPLE_APP_IDS` | empty | Comma-separated `TEAMID.bundleId` values published in the Apple association file |
| `MAIL_TRANSPORT` | `console` | `console` logs the OTP; `smtp` sends email |
| `SMTP_HOST` / `SMTP_PORT` | `localhost` / `1025` | SMTP server (Mailpit in Compose) |
| `SMTP_SECURE` | `false` | Use TLS for SMTP |
| `SMTP_USER` / `SMTP_PASSWORD` | empty | Optional SMTP credentials |
| `SMTP_FROM` | `MediSense <no-reply@medisense.local>` | Sender address |
| `MQTT_ENABLED` | `true` | Set `false` to run REST/WS without a broker |
| `MQTT_URL` | `mqtt://localhost:1883` | Compose uses `mqtts://mosquitto:8883`; use TLS outside local debugging |
| `MQTT_REJECT_UNAUTHORIZED` | `true` | Keep `true` when using `mqtts://` |
| `MQTT_CA_PATH` | empty | CA bundle used to verify the broker certificate |
| `MQTT_CERT_PATH` / `MQTT_KEY_PATH` | empty | Optional client certificate for mutual TLS |
| `MQTT_TOPIC_PREFIX` | `medisense` | Topic namespace |
| `DEVICE_OFFLINE_THRESHOLD_SECONDS` | `90` | Presence timeout for the sweeper |
| `ECG_RETENTION_HOURS` | `24` | How long raw ECG batches are kept |
| `ECG_RETENTION_SWEEP_INTERVAL_MS` | `3600000` | Retention sweep interval (minimum 1 minute) |
| `CORS_ORIGINS` | `*` | Comma-separated allowlist |

## API

Base path: `/api/v1`. Success responses use `{ "data": ..., "meta": ... }`; errors use RFC 9457-style `application/problem+json` with a stable `code`.

### Auth

| Method | Path | Description |
| --- | --- | --- |
| POST | `/auth/register` | Create an account and send a verification OTP (no tokens) |
| POST | `/auth/verify-email` | Verify with `{ email, otp }` and receive tokens |
| POST | `/auth/resend-verification` | Send a new OTP after the cooldown |
| POST | `/auth/login` | Email + password login (403 until verified) |
| POST | `/auth/google` | Exchange a verified Google ID token for tokens |
| POST | `/auth/passkeys/register/options` | Create WebAuthn registration options (Bearer) |
| POST | `/auth/passkeys/register/verify` | Verify and store a passkey (Bearer) |
| POST | `/auth/passkeys/login/options` | Create a WebAuthn authentication request |
| POST | `/auth/passkeys/login/verify` | Verify a passkey assertion and issue tokens |
| POST | `/auth/refresh` | Rotate refresh token |
| POST | `/auth/logout` | Revoke one refresh token |
| POST | `/auth/logout-all` | Revoke every session for the current user |

Refresh tokens are opaque, hashed at rest, rotated on use, and protected by reuse detection (reuse revokes the whole token family).

#### Email verification

1. `POST /auth/register` creates the user with `emailVerified: false`, stores an
   HMAC-SHA256 hash of a 6-digit code, and sends the code.
2. Read the code from Mailpit (<http://localhost:8025>) or the backend log.
3. `POST /auth/verify-email` with `{ "email": "...", "otp": "123456" }` marks the
   account verified and returns `{ user, tokens }`.
4. Unverified accounts receive `403 AUTH_EMAIL_NOT_VERIFIED` on login. The error
   includes `resendAfterSeconds` so the client can offer a resend.

Codes expire after `EMAIL_OTP_TTL_MINUTES`, allow `EMAIL_OTP_MAX_ATTEMPTS`
failures, and can be resent after `EMAIL_OTP_RESEND_COOLDOWN_SECONDS`. The resend
endpoint returns the same response for unknown and verified emails to prevent
account enumeration. Mail delivery failures are logged and do not fail
registration; the client should retry the resend.

### Users

| Method | Path | Description |
| --- | --- | --- |
| GET | `/users/me` | Current profile |
| PATCH | `/users/me` | Update `name` / `timezone` |
| PUT | `/users/me/password` | Change password and revoke all sessions |

### Devices

| Method | Path | Description |
| --- | --- | --- |
| GET | `/devices` | Devices paired to the current user |
| POST | `/devices/pair` | Pair with `{ deviceCode, pairingCode?, name? }` |
| GET | `/devices/:id` | Device details, status and `lastSeenAt` |
| PATCH | `/devices/:id` | Rename |
| DELETE | `/devices/:id` | Unpair (history is preserved) |
| POST | `/devices/:id/pairing-code` | Generate a new 6-digit code after unpairing |

When `PAIRING_ALLOW_DEVICE_CODE=true`, `pairingCode` may be omitted for local
development and simulator demos. Normal pairing still uses the six-digit code
stored as an HMAC hash with an expiry.

Device discovery (BLE scanning and nearby-device selection) is handled by the
Flutter app, not the backend. The backend pairs a known `deviceCode` after
validating the device row and pairing code.

### Measurements

| Method | Path | Description |
| --- | --- | --- |
| GET | `/measurements/latest?deviceId=` | Latest measurement |
| GET | `/measurements?deviceId=&parameter=&from=&to=&cursor=&limit=` | Cursor-paginated history |
| GET | `/measurements/:id` | Measurement detail |
| GET | `/measurements/series?from=&to=&bucket=5m` | Bucketed averages for charts |

`parameter` is one of `HEART_RATE`, `SPO2`, `TEMPERATURE`. `bucket` is one of `1m`, `5m`, `15m`, `1h`, `1d`.

### ECG

| Method | Path | Description |
| --- | --- | --- |
| GET | `/ecg/latest?deviceId=` | Latest one-second ECG batch (raw ADC samples) |
| GET | `/ecg?deviceId=&from=&to=&limit=&maxPoints=` | Flattened waveform for a time range |

Raw ECG batches arrive over MQTT (see below) and are stored per device. `GET
/ecg` reads up to `limit` batches (default `30`, max `120`) working backwards from
`to`, flattens them into one sample array in chronological order, then applies
min–max downsampling to `maxPoints` (default `2000`, max `5000`) so R-wave peaks
survive. The response reports `batchCount`, `sampleRate`, `unit: "adc"` and
`downsampled`. `/ecg/latest` returns `null` when no batches exist; the history
endpoint returns an empty `samples` array with `batchCount: 0`.

Both endpoints require a bearer token and accept an optional `deviceId` that must
belong to the current user.

### Alerts

| Method | Path | Description |
| --- | --- | --- |
| GET | `/alerts?status=&parameter=&from=&to=&cursor=&limit=` | Alert history |
| GET | `/alerts/config` | Thresholds |
| PUT | `/alerts/config` | Bulk upsert thresholds |
| PATCH | `/alerts/:id/read` | Mark one alert read |
| PATCH | `/alerts/read-all` | Mark all alerts read |

`parameter` on `GET /alerts` accepts `HEART_RATE`, `SPO2`, `TEMPERATURE` and
`DEVICE_CONNECTION`. A device that transitions from online to offline produces
one `DEVICE_CONNECTION` alert per outage; those rows have `measurementId`,
`value`, `minValue`, `maxValue` and `direction` set to `null`. Only the three
measurement parameters are configurable through `/alerts/config`.

Default demonstration thresholds:

| Parameter | Min | Max |
| --- | --- | --- |
| Heart rate | 50 bpm | 100 bpm |
| SpO2 | 95 % | 100 % |
| Body temperature | 36.1 °C | 37.5 °C |

### Health

- `GET /health/live` — process liveness, no dependencies.
- `GET /health/ready` — database check; reports MQTT connectivity as `degraded` when disconnected.

## MQTT contract

Topics:

```text
medisense/device/{deviceCode}/telemetry   device -> backend
medisense/device/{deviceCode}/ecg         device -> backend (raw waveform batches)
medisense/device/{deviceCode}/status      device -> backend (online/offline/LWT)
medisense/device/{deviceCode}/command     backend -> device (reserved)
```

Telemetry payload:

```json
{
  "deviceCode": "ESP32-001",
  "messageId": "a6a2c7f2-8a6c-4b8f-9d0e-5f1c2b3a4d5e",
  "sequence": 1024,
  "timestamp": "2026-11-04T12:00:00.000Z",
  "measurements": {
    "heartRate": 78,
    "spo2": 98,
    "temperature": 36.7
  },
  "signalQuality": "good",
  "firmwareVersion": "1.0.0"
}
```

Ingestion rules:

- `deviceCode` must match the MQTT topic.
- `messageId` is unique per device; duplicates are ignored.
- Payload fields are strictly validated (`400`-style rejection is logged, not returned over MQTT).
- Sensor ranges: heart rate 20–250, SpO2 50–100, temperature 30–45.
- Timestamps may be at most 24 hours old and 5 minutes in the future.
- The device must be paired with an active user assignment.

ECG payload (one batch per second, published to the `ecg` topic):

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

| Field | Required | Notes |
| --- | --- | --- |
| `deviceCode` | yes | Must match the MQTT topic |
| `messageId` | yes | 8–64 chars, unique per device; duplicates ignored |
| `sequence` | no | Monotonic counter, stored as `BigInt` |
| `timestamp` | yes | ISO 8601, capture time of the first sample |
| `sampleRate` | yes | Integer 50–1000 Hz (firmware uses 250) |
| `samples` | yes | 1–5000 raw 12-bit ADC values, each 0–4095 |
| `leadOff` | no | AD8232 leads-off flag, defaults to `false` |
| `firmwareVersion` | no | Max 32 chars |

ECG ingestion rejects unknown fields, out-of-range samples and timestamps outside
`-24 h … +5 min` (accounting for the batch duration). A valid batch also refreshes
the device presence (`ONLINE`, `lastSeenAt`) and emits `ecg:update`.

Status payload:

```json
{ "status": "online", "firmwareVersion": "1.0.0" }
```

Use a retained `{ "status": "offline" }` MQTT Last Will for disconnect detection. A sweeper also marks devices offline when `lastSeenAt` exceeds `DEVICE_OFFLINE_THRESHOLD_SECONDS`. Every online → offline transition creates one `DEVICE_CONNECTION` alert and emits `alert:new`; unpairing is a user action and does not.

Connection over TLS (Compose defaults):

```js
import mqtt from "mqtt";
import { readFileSync } from "node:fs";

const client = mqtt.connect("mqtts://localhost:8883", {
  username: "ESP32-001",
  password: "device-secret-001",
  ca: readFileSync("./ca.crt"),
  rejectUnauthorized: true,
});
```

The plaintext listener on `1883` exists for local debugging only.

### Broker credentials (development defaults)

Generated by `mosquitto-init` from `infrastructure/.env`:

| Username | Password | Access |
| --- | --- | --- |
| `medi-backend` | `backend-secret` | Read all telemetry/status |
| `ESP32-001` | `device-secret-001` | Publish only its own topics |
| `ESP32-002` | `device-secret-002` | Publish only its own topics |

Change these before exposing the broker. The ACL file restricts each device to `medisense/device/%u/telemetry` and `.../status`. The Compose stack generates a development CA and serves TLS on `8883`; replace those certificates and remove the plaintext listener before exposing the broker.

Device credentials are provisioned manually in this milestone: there is no
device self-registration endpoint. To add a device, create its database row, add
a broker user to the `mosquitto-init` password file, and configure the firmware
with that username and password.

## Live telemetry simulator

The seed populates REST history, but live Socket.IO events require MQTT traffic.
`prisma/mqtt-simulator.ts` publishes realistic telemetry, ECG and status
messages for one device, so the ingestor stores them and emits
`measurement:update`, `ecg:update`, `device:status` and `alert:new` exactly like
real hardware.

Run it on the host against the plaintext listener:

```bash
cd backend
npm run simulate
```

Or inside the backend container against TLS:

```bash
docker compose exec backend npm run simulate
```

Defaults: device `ESP32-001`, `mqtt://localhost:1883`, telemetry every 2 s, ECG
every 1 s and status every 15 s. Override with environment variables:

| Variable | Default | Notes |
| --- | --- | --- |
| `SIM_DEVICE_CODE` | `ESP32-001` | Must exist in the database and have a broker user |
| `SIM_MQTT_URL` | `mqtt://localhost:1883` | Use `mqtts://mosquitto:8883` inside Compose |
| `SIM_MQTT_USERNAME` / `SIM_MQTT_PASSWORD` | device code / `device-secret-001` | Must match a broker user |
| `SIM_MQTT_CA_PATH` | empty | CA bundle for `mqtts://`; Compose path is `/mosquitto/certs/ca.crt` |
| `SIM_TELEMETRY_INTERVAL_MS` | `2000` | Telemetry publish interval |
| `SIM_ECG_INTERVAL_MS` | `1000` | ECG batch publish interval |
| `SIM_STATUS_INTERVAL_MS` | `15000` | Online status publish interval |

Only `ESP32-001` and `ESP32-002` have development broker credentials; point
`mosquitto-init` at other device codes before simulating them.

## WebSocket contract

Namespace: `/realtime`. Authenticate during the Socket.IO handshake:

```js
const socket = io('http://localhost:3000/realtime', {
  auth: { token: accessToken },
  transports: ['websocket'],
});
```

Client events:

| Event | Payload | Description |
| --- | --- | --- |
| `device:subscribe` | `{ deviceId }` | Join the device measurement room (ownership checked) |
| `device:unsubscribe` | `{ deviceId }` | Leave the room |

Server events:

| Event | Room | Description |
| --- | --- | --- |
| `measurement:update` | `device:{deviceId}` | New measurement |
| `ecg:update` | `device:{deviceId}` | New raw ECG batch |
| `device:status` | `user:{userId}` | Online/offline change |
| `alert:new` | `user:{userId}` | New threshold or device connection alert |
| `exception` | socket | Error from a client event |

Clients automatically join `user:{userId}` on connect; measurements require an explicit `device:subscribe`.

## Data model

`prisma/schema.prisma` contains:

- `users` (includes `email_verified_at`)
- `refresh_tokens`
- `email_verification_codes` (hashed OTP, expiry, attempts)
- `devices`
- `device_assignments` (partial unique index enforces one active assignment per device)
- `measurements`
- `ecg_batches`
- `alert_configs`
- `alerts`

`measurements` and `alerts` store `user_id` in addition to `device_id` so history survives unpairing and authorization queries stay efficient. `alerts.measurement_id`, `value` and `direction` are nullable so the same table can also hold `DEVICE_CONNECTION` notifications.

`ecg_batches` stores one row per published window: `samples` is a PostgreSQL
`integer[]` of raw ADC values, `(device_id, message_id)` is unique, and the table
is indexed on `(user_id, measured_at DESC)` and `(device_id, measured_at DESC)`.
Rows older than `ECG_RETENTION_HOURS` are deleted by a periodic sweep.

## Project structure

```text
src/
├── common/          # guards, filters, errors, pagination, crypto/password utils
├── config/          # environment validation (Joi)
├── prisma/          # PrismaService
└── modules/
    ├── auth/        # register, email verification, login, refresh, logout
    ├── mail/        # console/SMTP verification email delivery
    ├── users/       # profile + password
    ├── devices/     # pairing, presence sweeper
    ├── measurements/# history, series, telemetry ingestion
    ├── ecg/         # raw waveform ingestion, queries, retention
    ├── alerts/      # thresholds, evaluator, alert history
    ├── mqtt/        # broker consumer and routing
    ├── realtime/    # Socket.IO gateway
    └── health/      # liveness/readiness
prisma/
├── schema.prisma
├── migrations/
├── seed.ts
└── mqtt-simulator.ts
test/                # e2e specs (database required)
```

## Testing

```bash
npm run format:check   # Prettier check
npm test               # unit tests (no database needed)
npm run build          # type-check + production build
```

GitHub Actions runs formatting, Prisma validation, build, unit tests and the
PostgreSQL-backed e2e suite (`.github/workflows/ci.yml`).

Integration/e2e tests require a **separate** PostgreSQL database:

```bash
createdb -U medisense medisense_test   # or use Docker
DATABASE_URL=postgresql://medisense:medisense@localhost:5433/medisense_test npx prisma migrate deploy
TEST_DATABASE_URL=postgresql://medisense:medisense@localhost:5433/medisense_test npm run test:e2e
```

Current unit coverage includes the alert evaluator, alert serialization (including
`DEVICE_CONNECTION` rows), telemetry validation, pagination cursors and email
verification (OTP helpers and service). The e2e suite covers registration,
email verification, login/refresh rotation, unauthenticated access, and the
device disconnected alert deduplication path.

## Security notes

- Argon2id password hashing.
- Short-lived JWT access tokens; rotating refresh token families with reuse detection.
- Every device, measurement and alert query is scoped by `user_id`; cross-account access returns `404`.
- MQTT ACL limits each device to its own topic. The Compose broker exposes TLS on 8883 with a generated development CA; the backend connects with `mqtts://` and validates the CA.
- Global rate limiting plus stricter limits on auth endpoints.
- Helmet, CORS allowlist, 64 KB body limit.
- Secrets and sensitive request fields are redacted from logs.
- Pairing codes are stored as HMAC-SHA256 hashes and expire. Development pairing
  by `deviceCode` is opt-in through `PAIRING_ALLOW_DEVICE_CODE` and must be
  disabled in production.
- Email verification codes are stored as HMAC-SHA256 hashes (peppered), expire
  after 10 minutes, lock after 5 failed attempts and are compared in constant
  time. Resend responses are generic to prevent account enumeration.
- Google ID tokens are verified server-side against the configured OAuth client
  IDs; a verified Google email marks the local email verified and links the
  provider identity without revealing whether the account already existed.
- WebAuthn challenges are random, single-use, user-bound for registration, and
  stored server-side with a short TTL. Sign counters are updated on every
  successful assertion.
- `/.well-known/assetlinks.json` and
  `/.well-known/apple-app-site-association` are served from the API host. They
  must be reachable over HTTPS on the RP domain for Android Credential Manager
  and iOS associated domains to accept the app.

Before production: change all development secrets, replace the generated MQTT
CA/certificates and remove the plaintext listener, run multiple instances behind
a shared rate limiter (Redis), add a Redis adapter for Socket.IO, add
backup/retention policies, and review healthcare data compliance requirements.

## Push notifications (FCM)

Alerts are delivered in-app over Socket.IO and can also be pushed to mobile
devices through Firebase Cloud Messaging:

- `POST /notifications/device-tokens` registers the FCM token for the signed-in
  user (body: `{ "token": "...", "platform": "android" | "ios" | "web" }`).
- `DELETE /notifications/device-tokens` removes it (body: `{ "token": "..." }`).
- When `FCM_ENABLED=true` and the Firebase service-account variables are set,
  the backend sends a push for every new alert. Without credentials the push
  layer stays disabled and alerting continues over WebSocket.

Push token registration is best-effort and never blocks the app: if the
`device_tokens` migration has not been applied yet, the endpoint logs a warning
and the app keeps working.

## Out of scope for this backend milestone

- PDF report export (PRD FR-023, low priority)
- Caregiver and administrator workflows
- ECG clinical analysis (arrhythmia detection, QRS feature extraction); the
  backend stores and streams the raw AD8232 waveform only
