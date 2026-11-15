#pragma once

// Credentials and broker settings live in secrets.h, which is git-ignored.
// Copy secrets.example.h to secrets.h before building.
#if defined(__has_include)
#if __has_include("secrets.h")
#include "secrets.h"
#else
#error "Missing include/secrets.h. Copy include/secrets.example.h to include/secrets.h."
#endif
#else
#include "secrets.h"
#endif

// ---------------------------------------------------------------------------
// Firmware identity
// ---------------------------------------------------------------------------
#define FIRMWARE_VERSION "0.1.0"

static_assert(sizeof(DEVICE_CODE) - 1 <= 32,
              "DEVICE_CODE must be 32 characters or fewer so message IDs fit");

// ---------------------------------------------------------------------------
// Hardware pin map (ESP-WROOM-32)
// ---------------------------------------------------------------------------
// MAX30102 and MAX30205 share the I2C bus.
#define PIN_I2C_SDA 21
#define PIN_I2C_SCL 22

// AD8232 ECG front end.
#define PIN_ECG_OUTPUT 34   // ADC1 channel, input-only pin
#define PIN_ECG_LO_PLUS 32  // leads-off detection, active high
#define PIN_ECG_LO_MINUS 33
// AD8232 SDN must be tied to 3.3 V for normal operation.

#define PIN_STATUS_LED 2

// ---------------------------------------------------------------------------
// Sensor configuration
// ---------------------------------------------------------------------------
#define MAX30205_I2C_ADDRESS 0x48
#define MAX30102_FINGER_IR_THRESHOLD 50000UL

// ECG sampling. The AD8232 output is read as a raw 12-bit ADC value.
#define ECG_SAMPLE_RATE_HZ 250
#define ECG_SAMPLES_PER_BATCH 250
#define ECG_QUEUE_DEPTH 20

// ---------------------------------------------------------------------------
// Network and MQTT timing
// ---------------------------------------------------------------------------
#define TELEMETRY_INTERVAL_MS 5000
#define MQTT_KEEPALIVE_SECONDS 30
#define MQTT_SOCKET_TIMEOUT_MS 5000
#define MQTT_RECONNECT_INTERVAL_MS 5000
#define MQTT_BUFFER_BYTES 4096
#define WIFI_RETRY_INTERVAL_MS 5000

#define NTP_SERVER_1 "pool.ntp.org"
#define NTP_SERVER_2 "time.google.com"

// ---------------------------------------------------------------------------
// Defaults for optional secrets.h entries
// ---------------------------------------------------------------------------
#ifndef MQTT_PORT
#define MQTT_PORT 8883
#endif

#ifndef MQTT_TOPIC_PREFIX
#define MQTT_TOPIC_PREFIX "medisense"
#endif

#ifndef MQTT_CA_CERT
#define MQTT_CA_CERT ""
#endif

// Debug only. Never enable this on a shared network.
#ifndef ALLOW_INSECURE_TLS
#define ALLOW_INSECURE_TLS 0
#endif
