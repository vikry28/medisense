#pragma once

#include <Arduino.h>
#include <MQTT.h>
#include <WiFiClientSecure.h>

#include "config.h"
#include "offline_queue.h"

class MqttPublisher {
 public:
  bool begin();
  void loop();

  bool connected();
  bool publishTelemetry(const String &payload);
  bool publishEcg(const String &payload);
  void publishStatus(const char *status);

  size_t pending() const { return queue_.size(); }

 private:
  bool ensureConnected();
  bool publishNow(const String &topic, const String &payload, bool retained);
  bool loadCaCertificate();

  WiFiClientSecure secureClient_;
  MQTTClient client_{MQTT_BUFFER_BYTES};
  OfflineQueue queue_{24};

  String caCertificate_;
  String statusTopic_;
  String telemetryTopic_;
  String ecgTopic_;
  String clientId_;

  uint32_t lastConnectAttemptMs_ = 0;
  bool warnedMissingCa_ = false;
};
