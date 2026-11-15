#pragma once

#include <Arduino.h>

#include "ecg_batch.h"

/** Initializes the per-boot message ID nonce. Call once from setup(). */
void telemetryInit();

/** Formats the current UTC time as ISO 8601 with milliseconds. */
void formatIso8601Now(char *out, size_t len);

/** Builds a stable messageId such as `ESP32-001-e-1a2b3c4d-42`. */
String makeMessageId(char kind, uint32_t sequence);

String buildTelemetryPayload(const String &messageId, uint32_t sequence,
                             bool heartRateValid, int heartRate,
                             bool spo2Valid, int spo2,
                             bool temperatureValid, float temperature,
                             const char *signalQuality);

String buildEcgPayload(const EcgBatch &batch, const String &messageId,
                       uint32_t sequence);
