# Device trust anchor

Copy the Mosquitto development CA here as `ca.crt` before uploading the
filesystem:

```sh
docker compose -f infrastructure/docker-compose.yml cp \
  mosquitto:/mosquitto/certs/ca.crt firmware/data/ca.crt
cd firmware
pio run -t uploadfs
```

The firmware loads `/ca.crt` from LittleFS at boot. If the file is missing it
falls back to `MQTT_CA_CERT` from `include/secrets.h`.

Do **not** commit `ca.crt`; it is listed in `.gitignore`.
