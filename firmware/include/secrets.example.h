#pragma once

// ---------------------------------------------------------------------------
// Wi-Fi (2.4 GHz only on ESP32)
// ---------------------------------------------------------------------------
#define WIFI_SSID "your-wifi-ssid"
#define WIFI_PASSWORD "your-wifi-password"

// ---------------------------------------------------------------------------
// Device identity. Must match a row in the backend `devices` table and a
// Mosquitto password-file user.
// ---------------------------------------------------------------------------
#define DEVICE_CODE "ESP32-001"

// ---------------------------------------------------------------------------
// MQTT broker. Use the host LAN address when flashing a physical device.
// If MQTT_HOST is an IP address, the Mosquitto certificate must include that
// IP in its subject alternative names (set MQTT_TLS_SAN when starting the
// infrastructure stack).
// ---------------------------------------------------------------------------
#define MQTT_HOST "192.168.1.10"
#define MQTT_PORT 8883
#define MQTT_USERNAME "ESP32-001"
#define MQTT_PASSWORD "device-secret-001"
#define MQTT_TOPIC_PREFIX "medisense"

// ---------------------------------------------------------------------------
// TLS. Preferred: copy the broker CA to firmware/data/ca.crt and upload the
// filesystem with `pio run -t uploadfs`. Alternatively paste the PEM here.
// ---------------------------------------------------------------------------
#define MQTT_CA_CERT ""

// Set to 1 only for temporary debugging when no CA is available.
#define ALLOW_INSECURE_TLS 0
