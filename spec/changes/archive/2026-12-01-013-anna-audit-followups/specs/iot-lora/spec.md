# iot-lora: дельта

## ADDED Requirements

### Requirement: Нет неиспользуемых LoRa TTS/TTN servers на anna

На anna нет записей `/iot lora servers` для TTS Cloud и TTN V3
(eu1/nam1/au1), добавленных как заготовка без применения.

#### Scenario: Servers сняты

- WHEN проверяют `/iot lora servers` на anna после change
- THEN записей TTS Cloud и TTN V3 из прежнего набора нет

### Requirement: MQTT Mosquitto сохранён

Брокер MQTT `Mosquitto` (will, subscriptions к WB/SH) на anna не
удаляют и не отключают в рамках снятия LoRa.

#### Scenario: MQTT на месте

- WHEN снимают LoRa servers
- THEN broker Mosquitto, will-topic и существующие subscriptions
  остаются
