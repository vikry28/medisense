#pragma once

#include <Arduino.h>

class TimeSync {
 public:
  /** Calls configTime(); invoke after the Wi-Fi link is up. */
  void begin();

  /** True once the wall clock is plausibly synchronized. */
  bool synced() const;
};
