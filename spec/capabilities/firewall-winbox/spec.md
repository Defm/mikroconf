# firewall-winbox

Входящий Winbox на anna только через `chain-winbox-staged-control`
по схеме SSH: allow, бан, стадии, accept оставшихся.

## Requirements

### Requirement: Winbox только через chain-winbox-staged-control

На anna входящий Winbox tcp/8291 живёт только в
`chain-winbox-staged-control`. Схема правил совпадает с SSH anna:
сначала allow-list, затем бан, затем стадии, затем accept оставшихся.
Внешних accept и drop Winbox нет.

#### Scenario: Вход в цепочку

- WHEN пакет `input` `tcp` с `dst-port=8291`
- THEN срабатывает jump в `chain-winbox-staged-control`
- AND у jump нет матчера интерфейса

#### Scenario: Allow-list

- WHEN источник в `alist-fw-winbox-allow`
- THEN первое правило цепочки его `accept`
- AND стадии не применяются

#### Scenario: Состав allow-list

- WHEN смотрят `alist-fw-winbox-allow` на anna
- THEN в листе есть `192.168.90.0/24`, `192.168.80.0/24` и `192.168.168.0/24`
- AND записи `192.168.98.0/24` нет

#### Scenario: Бан внутри цепочки

- WHEN источник в `alist-fw-winbox-ban` и пакет уже в Winbox-цепочке
- THEN цепочка его `drop`
- AND на input и forward нет отдельного drop по `alist-fw-winbox-ban`

#### Scenario: Неизбранный до бана

- WHEN источник не в allow-list и не в winbox-ban
- THEN пакет проходит стадии 5 с / 40 с / 3 мин / бан 1w3d без `dst-port`
  на стадиях
- AND у каждой стадии `connection-state=new`
- AND последнее правило цепочки его `accept`

#### Scenario: Стадии считают только новый коннект

- WHEN пакет Winbox уже в цепочке и это не новый коннект
- THEN четыре правила `add-src-to-address-list` его не считают
- AND `connection-state=new` есть только у этих четырёх правил

#### Scenario: Нет Winbox вне цепочки

- WHEN проверяют `chain-router-services-lan`,
  `chain-router-services-wan` и input/forward
- THEN accept tcp/8291 вне Winbox-цепочки отсутствует
- AND drop tcp/8291 вне Winbox-цепочки отсутствует
