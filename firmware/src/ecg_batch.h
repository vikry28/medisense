#pragma once

#include <Arduino.h>

#include "config.h"

/**
 * One ECG sampling window. The timestamp is captured when the first sample is
 * taken, so it stays stable even if the batch is published later.
 */
struct EcgBatch {
  uint16_t samples[ECG_SAMPLES_PER_BATCH];
  size_t count;
  bool leadOff;
  char timestamp[32];
};
