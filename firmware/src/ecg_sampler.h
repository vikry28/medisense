#pragma once

#include <Arduino.h>
#include <freertos/FreeRTOS.h>
#include <freertos/queue.h>
#include <freertos/task.h>

#include "ecg_batch.h"

/**
 * Samples the AD8232 output at 250 Hz from a dedicated high-priority task and
 * emits one EcgBatch per second. Publishing happens on the main task so I2C,
 * MQTT and TLS work never perturb the sampling interval.
 */
class EcgSampler {
 public:
  bool begin();
  void start();
  bool popBatch(EcgBatch &batch, TickType_t waitTicks = 0);

 private:
  static void taskEntry(void *parameter);
  void run();

  QueueHandle_t queue_ = nullptr;
  TaskHandle_t task_ = nullptr;
};
