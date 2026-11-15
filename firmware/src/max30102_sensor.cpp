#include "max30102_sensor.h"

#include <Wire.h>

#include "config.h"
#include "spo2_algorithm.h"

bool Max30102Sensor::begin() {
  if (!sensor_.begin(Wire, I2C_SPEED_FAST)) {
    Serial.println("MAX30102 not detected on I2C bus");
    return false;
  }

  // brightness 60, 4x averaging, red+IR, 100 sps, 411 us pulse, 4096 nA range.
  sensor_.setup(60, 4, 2, 100, 411, 4096);
  sensor_.setPulseAmplitudeRed(0x0A);
  sensor_.setPulseAmplitudeGreen(0);
  sensor_.clearFIFO();

  initialized_ = true;
  Serial.println("MAX30102 initialized");
  return true;
}

void Max30102Sensor::update() {
  if (!initialized_) {
    return;
  }

  while (sensor_.available()) {
    const uint32_t red = sensor_.getRed();
    const uint32_t ir = sensor_.getIR();
    sensor_.nextSample();

    lastIr_ = ir;
    lastSampleMs_ = millis();

    redBuffer_[fillIndex_] = red;
    irBuffer_[fillIndex_] = ir;
    fillIndex_ += 1;

    if (fillIndex_ >= BUFFER_LENGTH) {
      calculate();
      // Keep the most recent samples and slide the window forward.
      for (size_t index = SHIFT; index < BUFFER_LENGTH; index += 1) {
        redBuffer_[index - SHIFT] = redBuffer_[index];
        irBuffer_[index - SHIFT] = irBuffer_[index];
      }
      fillIndex_ = BUFFER_LENGTH - SHIFT;
    }
  }
}

bool Max30102Sensor::fingerPresent() const {
  return lastSampleMs_ != 0 && (millis() - lastSampleMs_ < 2000) &&
         lastIr_ >= MAX30102_FINGER_IR_THRESHOLD;
}

bool Max30102Sensor::heartRateValid() const {
  return heartRateValid_ != 0 && heartRate_ >= 20 && heartRate_ <= 250;
}

int Max30102Sensor::heartRate() const { return static_cast<int>(heartRate_); }

bool Max30102Sensor::spo2Valid() const {
  return spo2Valid_ != 0 && spo2_ >= 50 && spo2_ <= 100;
}

int Max30102Sensor::spo2() const { return static_cast<int>(spo2_); }

void Max30102Sensor::calculate() {
  maxim_heart_rate_and_oxygen_saturation(
      irBuffer_, static_cast<int32_t>(BUFFER_LENGTH), redBuffer_, &spo2_,
      &spo2Valid_, &heartRate_, &heartRateValid_);
}
