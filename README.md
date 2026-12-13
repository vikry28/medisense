# MediSense — Real-Time Health Monitoring System

MediSense is an IoT healthcare monitoring portfolio project: an ESP32-based
sensor device streams heart rate, SpO2, body temperature and a raw ECG waveform
through MQTT, a NestJS backend validates and stores the data, and a Flutter app
displays live readings, charts and threshold alerts over REST and WebSocket.

> **Demonstration project only.** Measurements and alerts are not medical
> diagnoses and must not be used for clinical decisions.

## Repository layout

```text
MediSense/
├── backend/                 NestJS REST API, MQTT ingestion, Socket.IO gateway
│   ├── prisma/              schema, migration, seed
│   ├── src/                 application source
│   └── test/                opt-in database e2e spec
├── firmware/                ESP32 PlatformIO firmware (MAX30102, MAX30205, AD8232)
│   ├── include/             pin/timing config and git-ignored secrets.h
│   ├── src/                 sampling, telemetry, MQTT, offline queue
│   └── data/                LittleFS assets (broker CA certificate)
├── infrastructure/          Docker Compose, Mosquitto config, project docs
│   ├── docker-compose.yml
│   ├── mosquitto/
│   └── doc/
│       ├── architecture.md
│       └── api-specification.md
├── mobile/medisense_app/    Flutter app (Android + iOS)
│   ├── lib/                 app, core and feature modules
│   └── test/                unit and widget tests
└── simulator/               MQTT device simulator (next milestone)
```

## Documentation

| Document | Contents |
| --- | --- |
| [`infrastructure/doc/architecture.md`](infrastructure/doc/architecture.md) | System design, data flows, security, deployment |
| [`infrastructure/doc/api-specification.md`](infrastructure/doc/api-specification.md) | REST, WebSocket and MQTT contracts |
| [`backend/README.md`](backend/README.md) | Backend setup, API summary, operations |
| [`firmware/README.md`](firmware/README.md) | ESP32 wiring, secrets, build/flash, MQTT contract |
| [`mobile/medisense_app/README.md`](mobile/medisense_app/README.md) | Flutter setup, configuration, features, FCM notes |
| Swagger UI | <http://localhost:3000/docs> once the stack is running |

## Quick start

Requirements: Docker Desktop (or Docker Engine + Compose v2).

```bash
cd infrastructure
cp .env.example .env
docker compose up -d --build
docker compose exec backend npx prisma db seed
```

Then:

- REST API: <http://localhost:3000/api/v1>
- Swagger: <http://localhost:3000/docs>
- Readiness: <http://localhost:3000/health/ready>
- MQTT broker over TLS: `mqtts://localhost:8883` (plaintext `mqtt://localhost:1883` is for local debugging)
- Mailpit (verification emails): <http://localhost:8025>

New accounts must verify their email with a 6-digit code before they can log in.
In the Compose stack the code is delivered to Mailpit.

Demo credentials created by the seed:

```text
email:    demo@medisense.local
password: Demo1234!
```

The demo account is already email-verified. `ESP32-001` is pre-paired with the
demo user. `ESP32-002` is unpaired with pairing code `123456`.

## Implemented scope

- Email/password auth with Argon2id, JWT access tokens and rotating refresh
  token families
- Google sign-in verified server-side and passwordless passkey/biometric sign-in
  through Android Credential Manager and iOS AuthenticationServices
- Digital Asset Links and Apple association files served from the API host
- Email verification with expiring 6-digit OTP codes (Mailpit/SMTP in development)
- User profile and password management
- Device pairing, pairing-code regeneration, rename and unpair
- MQTT telemetry ingestion with validation, idempotency and presence tracking
- Raw AD8232 ECG waveform ingestion, REST history and `ecg:update` streaming
- MQTT over TLS (listener 8883) with a generated development CA
- Measurement history, latest value and bucketed chart series
- Per-user alert thresholds, abnormal-value alerts and device disconnected alerts
- Alert history and read state
- Socket.IO real-time measurement, ECG, device-status and alert events
- Flutter app with auth, device pairing, live monitor, ECG, history, alerts and
  profile (BLoC/Cubit, Android + iOS)
- Client-side FCM handling for foreground notifications and notification taps
- Server-side FCM push delivery for new alerts
- MQTT device simulator for live telemetry, ECG and alerts
- ESP32 firmware (PlatformIO + Arduino) for MAX30102, MAX30205 and AD8232
- PostgreSQL schema, migrations, seed and Docker Compose stack
- Health probes, structured logging, rate limiting and Swagger
- Unit tests plus PostgreSQL-backed API e2e tests, run in GitHub Actions

Not implemented in this milestone: Apple sign-in, PDF export, caregiver/admin
workflows and clinical ECG analysis.
