#include <Arduino.h>
#include <Wire.h>

#include "config.h"
#include "ecg_sampler.h"
#include "max30102_sensor.h"
#include "max30205_sensor.h"
#include "mqtt_publisher.h"
#include "sequence_store.h"
#include "telemetry.h"
#include "time_sync.h"
#include "wifi_manager.h"

namespace {

WifiManager wifi;
TimeSync timeSync;
MqttPublisher mqtt;
Max30102Sensor max30102;
Max30205Sensor max30205;
EcgSampler ecgSampler;
SequenceStore sequences;

bool ntpConfigured = false;
bool samplingStarted = false;
uint32_t lastTelemetryMs = 0;
uint32_t lastLedToggleMs = 0;
bool ledState = false;

void updateLed(bool solid, uint32_t blinkMs) {
  if (solid) {
    digitalWrite(PIN_STATUS_LED, HIGH);
    ledState = true;
    return;
  }

  if (blinkMs == 0) {
    return;
  }

  if (millis() - lastLedToggleMs >= blinkMs) {
    lastLedToggleMs = millis();
    ledState = !ledState;
    digitalWrite(PIN_STATUS_LED, ledState ? HIGH : LOW);
  }
}

void drainEcg() {
  EcgBatch batch;
  if (!ecgSampler.popBatch(batch)) {
    return;
  }

  const uint32_t sequence = sequences.next();
  const String messageId = makeMessageId('e', sequence);
  const String payload = buildEcgPayload(batch, messageId, sequence);
  mqtt.publishEcg(payload);
}

void publishTelemetry() {
  const bool heartRateValid = max30102.heartRateValid();
  const bool spo2Valid = max30102.spo2Valid();

  float temperature = 0.0f;
  const bool temperatureValid = max30205.read(temperature);

  if (!heartRateValid && !spo2Valid && !temperatureValid) {
    Serial.println("Telemetry skipped: no valid sensor values");
    return;
  }

  const bool finger = max30102.fingerPresent();
  const char *quality = "POOR";
  if (finger && heartRateValid && spo2Valid) {
    quality = "GOOD";
  } else if (finger && (heartRateValid || spo2Valid)) {
    quality = "FAIR";
  }

  const uint32_t sequence = sequences.next();
  const String messageId = makeMessageId('t', sequence);
  const String payload = buildTelemetryPayload(
      messageId, sequence, heartRateValid, max30102.heartRate(), spo2Valid,
      max30102.spo2(), temperatureValid, temperature, quality);

  Serial.printf(
      "Telemetry HR=%d(%s) SpO2=%d(%s) T=%.2f(%s) quality=%s queued=%u\n",
      max30102.heartRate(), heartRateValid ? "ok" : "skip", max30102.spo2(),
      spo2Valid ? "ok" : "skip", temperature, temperatureValid ? "ok" : "skip",
      quality, static_cast<unsigned>(mqtt.pending()));

  mqtt.publishTelemetry(payload);
}

}  // namespace

void setup() {
  Serial.begin(115200);
  delay(300);
  Serial.println();
  Serial.println("========================================");
  Serial.println("MediSense ESP32 firmware " FIRMWARE_VERSION);
  Serial.println("Device: " DEVICE_CODE);
  Serial.println("========================================");

  pinMode(PIN_STATUS_LED, OUTPUT);
  digitalWrite(PIN_STATUS_LED, LOW);

  telemetryInit();
  sequences.begin();

  Wire.begin(PIN_I2C_SDA, PIN_I2C_SCL);
  Wire.setClock(400000);

  max30205.begin();
  max30102.begin();

  if (!ecgSampler.begin()) {
    Serial.println("ECG sampler initialization failed");
  }

  mqtt.begin();
  wifi.begin();
}

void loop() {
  // Keep the optical front end draining even while the network is down.
  max30102.update();
  wifi.loop();

  if (!wifi.connected()) {
    updateLed(false, 200);
    delay(10);
    return;
  }

  if (!ntpConfigured) {
    timeSync.begin();
    ntpConfigured = true;
  }

  if (!timeSync.synced()) {
    updateLed(false, 500);
    delay(10);
    return;
  }

  if (!samplingStarted) {
    samplingStarted = true;
    ecgSampler.start();
    Serial.println("Clock synchronized, ECG sampling started");
  }

  mqtt.loop();
  drainEcg();

  if (millis() - lastTelemetryMs >= TELEMETRY_INTERVAL_MS) {
    lastTelemetryMs = millis();
    publishTelemetry();
  }

  updateLed(mqtt.connected(), 250);
  delay(1);
}
