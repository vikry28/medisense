#include "time_sync.h"

#include <time.h>

#include "config.h"

namespace {
// Any timestamp after 2023 means SNTP has set the clock.
constexpr time_t VALID_EPOCH = 1700000000;
}

void TimeSync::begin() {
  configTime(0, 0, NTP_SERVER_1, NTP_SERVER_2);
  Serial.println("NTP synchronization started");
}

bool TimeSync::synced() const { return time(nullptr) > VALID_EPOCH; }
