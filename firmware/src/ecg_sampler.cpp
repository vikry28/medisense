#include "ecg_sampler.h"

#include "config.h"
#include "telemetry.h"

bool EcgSampler::begin() {
  pinMode(PIN_ECG_LO_PLUS, INPUT);
  pinMode(PIN_ECG_LO_MINUS, INPUT);

  analogReadResolution(12);
  analogSetPinAttenuation(PIN_ECG_OUTPUT, ADC_11db);

  queue_ = xQueueCreate(ECG_QUEUE_DEPTH, sizeof(EcgBatch));
  if (queue_ == nullptr) {
    Serial.println("Failed to create ECG queue");
    return false;
  }

  Serial.printf("ECG sampler ready: %d Hz, %d samples per batch\n",
                ECG_SAMPLE_RATE_HZ, ECG_SAMPLES_PER_BATCH);
  return true;
}

void EcgSampler::start() {
  if (task_ != nullptr) {
    return;
  }
  xTaskCreatePinnedToCore(taskEntry, "ecg-sampler", 8192, this, 2, &task_, 1);
}

bool EcgSampler::popBatch(EcgBatch &batch, TickType_t waitTicks) {
  if (queue_ == nullptr) {
    return false;
  }
  return xQueueReceive(queue_, &batch, waitTicks) == pdTRUE;
}

void EcgSampler::taskEntry(void *parameter) {
  static_cast<EcgSampler *>(parameter)->run();
}

void EcgSampler::run() {
  TickType_t lastWake = xTaskGetTickCount();
  const TickType_t period = pdMS_TO_TICKS(1000 / ECG_SAMPLE_RATE_HZ);

  EcgBatch batch{};
  batch.count = 0;

  for (;;) {
    vTaskDelayUntil(&lastWake, period);

    if (batch.count == 0) {
      formatIso8601Now(batch.timestamp, sizeof(batch.timestamp));
    }

    int raw = analogRead(PIN_ECG_OUTPUT);
    if (raw < 0) {
      raw = 0;
    } else if (raw > 4095) {
      raw = 4095;
    }
    batch.samples[batch.count] = static_cast<uint16_t>(raw);
    batch.count += 1;

    if (batch.count >= ECG_SAMPLES_PER_BATCH) {
      batch.leadOff = digitalRead(PIN_ECG_LO_PLUS) == HIGH ||
                      digitalRead(PIN_ECG_LO_MINUS) == HIGH;

      if (xQueueSend(queue_, &batch, 0) != pdTRUE) {
        // Drop the oldest batch to make room for the newest one.
        EcgBatch discarded;
        xQueueReceive(queue_, &discarded, 0);
        xQueueSend(queue_, &batch, 0);
      }
      batch.count = 0;
    }
  }
}
