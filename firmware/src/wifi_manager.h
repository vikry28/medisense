#pragma once

#include <Arduino.h>

class WifiManager {
 public:
  void begin();
  void loop();
  bool connected() const;

 private:
  uint32_t lastAttemptMs_ = 0;
  bool wasConnected_ = false;
};
