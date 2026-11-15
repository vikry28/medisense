#pragma once

#include <Arduino.h>
#include <Preferences.h>

/**
 * Monotonic message sequence stored in NVS. Writes are batched to limit flash
 * wear; the backend deduplicates with messageId, so a repeated sequence after
 * a power loss is harmless.
 */
class SequenceStore {
 public:
  void begin();
  uint32_t next();
  void flush();

 private:
  static constexpr uint32_t FLUSH_EVERY = 60;

  Preferences preferences_;
  uint32_t value_ = 0;
  uint32_t lastFlushed_ = 0;
};
