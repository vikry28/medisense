#include "mqtt_publisher.h"

#include <LittleFS.h>

#include "config.h"

bool MqttPublisher::begin() {
  const String base = String(MQTT_TOPIC_PREFIX) + "/device/" + DEVICE_CODE;
  statusTopic_ = base + "/status";
  telemetryTopic_ = base + "/telemetry";
  ecgTopic_ = base + "/ecg";
  clientId_ = String("medisense-") + DEVICE_CODE;

  loadCaCertificate();
  if (!caCertificate_.isEmpty()) {
    secureClient_.setCACert(caCertificate_.c_str());
  } else if (ALLOW_INSECURE_TLS) {
    secureClient_.setInsecure();
    Serial.println("WARNING: TLS certificate verification is disabled");
  } else {
    Serial.println(
        "ERROR: no CA certificate. Upload data/ca.crt or set MQTT_CA_CERT.");
  }
  secureClient_.setTimeout(15);

  client_.begin(MQTT_HOST, MQTT_PORT, secureClient_);
  client_.setOptions(MQTT_KEEPALIVE_SECONDS, false, MQTT_SOCKET_TIMEOUT_MS);
  client_.setWill(statusTopic_.c_str(), "{\"status\":\"offline\"}", true, 1);

  Serial.printf("MQTT target %s:%d, topics %s/*\n", MQTT_HOST, MQTT_PORT,
                base.c_str());
  return true;
}

void MqttPublisher::loop() {
  if (!client_.connected()) {
    ensureConnected();
    return;
  }

  if (!client_.loop()) {
    Serial.println("MQTT connection lost");
    return;
  }

  while (!queue_.empty()) {
    String topic;
    String payload;
    queue_.peek(topic, payload);
    if (!client_.publish(topic, payload, false, 1)) {
      Serial.printf("MQTT replay failed (%u pending)\n",
                    static_cast<unsigned>(queue_.size()));
      return;
    }
    queue_.pop();
  }
}

bool MqttPublisher::connected() { return client_.connected(); }

bool MqttPublisher::publishTelemetry(const String &payload) {
  return publishNow(telemetryTopic_, payload, false);
}

bool MqttPublisher::publishEcg(const String &payload) {
  return publishNow(ecgTopic_, payload, false);
}

void MqttPublisher::publishStatus(const char *status) {
  if (!client_.connected()) {
    return;
  }
  const String payload = String("{\"status\":\"") + status +
                         "\",\"firmwareVersion\":\"" FIRMWARE_VERSION "\"}";
  if (!client_.publish(statusTopic_, payload, true, 1)) {
    Serial.println("Failed to publish device status");
  }
}

bool MqttPublisher::ensureConnected() {
  if (client_.connected()) {
    return true;
  }
  if (millis() - lastConnectAttemptMs_ < MQTT_RECONNECT_INTERVAL_MS) {
    return false;
  }
  lastConnectAttemptMs_ = millis();

  if (caCertificate_.isEmpty() && !ALLOW_INSECURE_TLS) {
    if (!warnedMissingCa_) {
      warnedMissingCa_ = true;
      Serial.println("MQTT disabled until a CA certificate is available");
    }
    return false;
  }

  Serial.printf("MQTT connecting as %s...\n", DEVICE_CODE);
  if (!client_.connect(clientId_.c_str(), MQTT_USERNAME, MQTT_PASSWORD)) {
    Serial.printf("MQTT connect failed (err=%d, rc=%d)\n",
                  static_cast<int>(client_.lastError()),
                  static_cast<int>(client_.returnCode()));
    secureClient_.stop();
    return false;
  }

  Serial.println("MQTT connected");
  publishStatus("online");
  return true;
}

bool MqttPublisher::publishNow(const String &topic, const String &payload,
                               bool retained) {
  if (!client_.connected()) {
    queue_.push(topic, payload);
    return false;
  }

  if (!client_.publish(topic, payload, retained, 1)) {
    Serial.printf("Publish to %s failed (%u bytes), queued\n", topic.c_str(),
                  static_cast<unsigned>(payload.length()));
    queue_.push(topic, payload);
    return false;
  }
  return true;
}

bool MqttPublisher::loadCaCertificate() {
  caCertificate_ = "";

  if (LittleFS.begin(true)) {
    File file = LittleFS.open("/ca.crt", "r");
    if (file && file.size() > 0) {
      caCertificate_ = file.readString();
      file.close();
    }
  }

  if (caCertificate_.isEmpty()) {
    caCertificate_ = MQTT_CA_CERT;
  }
  return !caCertificate_.isEmpty();
}
