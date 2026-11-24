# firewall-worms

На `anna` нет legacy-цепочки `chain-worms-detector`; снятие таких блоков
документирует traffic-destiny.

## Requirements

### Requirement: Нет chain-worms-detector на anna

На `anna` во filter firewall нет цепочки `chain-worms-detector` и jump в неё
из `input`.

#### Scenario: Цепочка отсутствует

- WHEN проверяют filter на anna
- THEN правила с `chain=chain-worms-detector` отсутствуют
- AND jump с `jump-target=chain-worms-detector` отсутствует

### Requirement: Destiny при снятии worms

Снятие worms документирует, куда уходит трафик, который раньше мог
матчить drop-правила цепочки (ожидаемо: дальше по input, new без своего
accept — финальный input drop).

#### Scenario: Destiny worms

- WHEN удаляют jump или правила worms
- THEN в design/tasks указано последующее правило или final-drop для
  затронутых dst-port
