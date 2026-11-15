#pragma once

#include <Arduino.h>
#include <MAX30105.h>

/**
 * Wraps the MAX30102 and the Maxim SPO2/HR algorithm. The optical front end is
 * sampled continuously; a new HR/SpO2 estimate is produced about once per
 * second after the initial four-second warm-up.
 */
class Max30102Sensor {
 public:
  bool begin();
  void update();

  bool fingerPresent() const;
  bool heartRateValid() const;
  int heartRate() const;
  bool spo2Valid() const;
  int spo2() const;

 private:
  static constexpr size_t BUFFER_LENGTH = 100;
  static constexpr size_t SHIFT = 25;

  void calculate();

  MAX30105 sensor_;
  bool initialized_ = false;

  uint32_t irBuffer_[BUFFER_LENGTH] = {0};
  uint32_t redBuffer_[BUFFER_LENGTH] = {0};
  size_t fillIndex_ = 0;

  uint32_t lastIr_ = 0;
  uint32_t lastSampleMs_ = 0;

  int32_t heartRate_ = 0;
  int8_t heartRateValid_ = 0;
  int32_t spo2_ = 0;
  int8_t spo2Valid_ = 0;
};
