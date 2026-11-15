#include "max30205_sensor.h"

#include <Wire.h>

#include "config.h"

namespace {
constexpr uint8_t REG_TEMPERATURE = 0x00;
constexpr uint8_t REG_CONFIGURATION = 0x01;
constexpr float LSB_CELSIUS = 0.00390625f;
constexpr float MIN_BODY_CELSIUS = 30.0f;
constexpr float MAX_BODY_CELSIUS = 45.0f;
}  // namespace

bool Max30205Sensor::begin() {
  Wire.beginTransmission(MAX30205_I2C_ADDRESS);
  present_ = Wire.endTransmission() == 0;

  if (!present_) {
    Serial.println("MAX30205 not detected on I2C bus");
    return false;
  }

  // Normal continuous-conversion mode.
  Wire.beginTransmission(MAX30205_I2C_ADDRESS);
  Wire.write(REG_CONFIGURATION);
  Wire.write(0x00);
  Wire.endTransmission();

  Serial.println("MAX30205 initialized");
  return true;
}

bool Max30205Sensor::read(float &temperatureC) {
  if (!present_) {
    return false;
  }

  Wire.beginTransmission(MAX30205_I2C_ADDRESS);
  Wire.write(REG_TEMPERATURE);
  if (Wire.endTransmission(false) != 0) {
    return false;
  }

  if (Wire.requestFrom(static_cast<uint8_t>(MAX30205_I2C_ADDRESS),
                       static_cast<uint8_t>(2)) != 2) {
    return false;
  }

  const uint8_t msb = Wire.read();
  const uint8_t lsb = Wire.read();
  const int16_t raw = static_cast<int16_t>((msb << 8) | lsb);
  const float value = raw * LSB_CELSIUS;

  if (value < MIN_BODY_CELSIUS || value > MAX_BODY_CELSIUS) {
    return false;
  }

  temperatureC = value;
  return true;
}
