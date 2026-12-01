# iot-lora

На anna нет неиспользуемых LoRa TTS/TTN servers; MQTT Mosquitto
сохраняется.

## Requirements

### Requirement: Нет неиспользуемых LoRa TTS/TTN servers на anna

На anna нет записей `/iot lora servers` для TTS Cloud и TTN V3
(eu1/nam1/au1), добавленных как заготовка без применения.

#### Scenario: Servers сняты

- WHEN проверяют `/iot lora servers` на anna
- THEN записей TTS Cloud и TTN V3 из прежнего набора нет

### Requirement: MQTT Mosquitto сохранён

Брокер MQTT `Mosquitto` (will, subscriptions к WB/SH) на anna не
удаляют и не отключают ради снятия LoRa.

#### Scenario: MQTT на месте

- WHEN проверяют IoT MQTT на anna
- THEN broker Mosquitto, will-topic и существующие subscriptions
  на месте
