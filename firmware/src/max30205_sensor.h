#pragma once

#include <Arduino.h>

/** MAX30205 body-temperature sensor on the shared I2C bus. */
class Max30205Sensor {
 public:
  bool begin();

  /**
   * Reads the temperature register and converts it to degrees Celsius.
   * Returns false when the sensor is absent, the I2C transfer fails, or the
   * value is outside the plausible body-temperature range.
   */
  bool read(float &temperatureC);

 private:
  bool present_ = false;
};
