#include "telemetry.h"

#include <ArduinoJson.h>
#include <sys/time.h>
#include <time.h>

namespace {
uint32_t bootNonce = 0;
}

void telemetryInit() { bootNonce = esp_random(); }

void formatIso8601Now(char *out, size_t len) {
  struct timeval now;
  gettimeofday(&now, nullptr);
  struct tm utc;
  gmtime_r(&now.tv_sec, &utc);
  snprintf(out, len, "%04d-%02d-%02dT%02d:%02d:%02d.%03ldZ", utc.tm_year + 1900,
           utc.tm_mon + 1, utc.tm_mday, utc.tm_hour, utc.tm_min, utc.tm_sec,
           static_cast<long>(now.tv_usec / 1000));
}

String makeMessageId(char kind, uint32_t sequence) {
  char buffer[96];
  snprintf(buffer, sizeof(buffer), "%s-%c-%08lx-%lu", DEVICE_CODE, kind,
           static_cast<unsigned long>(bootNonce),
           static_cast<unsigned long>(sequence));
  return String(buffer);
}

String buildTelemetryPayload(const String &messageId, uint32_t sequence,
                             bool heartRateValid, int heartRate,
                             bool spo2Valid, int spo2,
                             bool temperatureValid, float temperature,
                             const char *signalQuality) {
  JsonDocument doc;
  doc["deviceCode"] = DEVICE_CODE;
  doc["messageId"] = messageId;
  doc["sequence"] = sequence;

  char timestamp[32];
  formatIso8601Now(timestamp, sizeof(timestamp));
  doc["timestamp"] = timestamp;

  JsonObject measurements = doc["measurements"].to<JsonObject>();
  if (heartRateValid) {
    measurements["heartRate"] = heartRate;
  }
  if (spo2Valid) {
    measurements["spo2"] = spo2;
  }
  if (temperatureValid) {
    // Force two decimals so the backend Decimal(4,2) column is happy.
    measurements["temperature"] = serialized(String(temperature, 2));
  }

  doc["signalQuality"] = signalQuality;
  doc["firmwareVersion"] = FIRMWARE_VERSION;

  String payload;
  serializeJson(doc, payload);
  return payload;
}

String buildEcgPayload(const EcgBatch &batch, const String &messageId,
                       uint32_t sequence) {
  JsonDocument doc;
  doc["deviceCode"] = DEVICE_CODE;
  doc["messageId"] = messageId;
  doc["sequence"] = sequence;
  doc["timestamp"] = batch.timestamp;
  doc["sampleRate"] = ECG_SAMPLE_RATE_HZ;

  JsonArray samples = doc["samples"].to<JsonArray>();
  for (size_t index = 0; index < batch.count; index += 1) {
    samples.add(batch.samples[index]);
  }

  doc["leadOff"] = batch.leadOff;
  doc["firmwareVersion"] = FIRMWARE_VERSION;

  String payload;
  serializeJson(doc, payload);
  return payload;
}
