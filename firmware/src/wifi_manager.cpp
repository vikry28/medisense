#include "wifi_manager.h"

#include <WiFi.h>

#include "config.h"

void WifiManager::begin() {
  WiFi.mode(WIFI_STA);
  WiFi.setAutoReconnect(true);
  // Disable modem sleep: stable latency matters more than power for the ECG
  // stream and MQTT keepalive.
  WiFi.setSleep(false);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  lastAttemptMs_ = millis();
  Serial.printf("Wi-Fi connecting to SSID \"%s\"\n", WIFI_SSID);
}

void WifiManager::loop() {
  const bool isConnected = connected();
  if (isConnected && !wasConnected_) {
    wasConnected_ = true;
    Serial.printf("Wi-Fi connected, IP %s\n", WiFi.localIP().toString().c_str());
    return;
  }

  if (!isConnected && wasConnected_) {
    wasConnected_ = false;
    Serial.println("Wi-Fi connection lost");
  }

  if (isConnected) {
    return;
  }

  if (millis() - lastAttemptMs_ >= WIFI_RETRY_INTERVAL_MS) {
    lastAttemptMs_ = millis();
    Serial.printf("Wi-Fi retry (status=%d)\n", static_cast<int>(WiFi.status()));
    WiFi.disconnect();
    WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  }
}

bool WifiManager::connected() const { return WiFi.status() == WL_CONNECTED; }
