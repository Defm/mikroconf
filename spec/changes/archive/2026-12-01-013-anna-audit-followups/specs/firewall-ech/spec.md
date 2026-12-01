# firewall-ech: дельта

## ADDED Requirements

### Requirement: Нет filter с layer7 ECH на anna

На anna нет правил `/ip firewall filter` с `layer7-protocol=ECH`:
ни accept comment `SYSL` на UDP 514/5140, ни drop comment `ECH_block`
на DNS UDP :53 в input, forward и output (четыре правила из снимка
до change). Сразу после снятия первым правилом filter остаётся
Drop Invalid Connections (input) — бывший сосед снизу блока ECH.

#### Scenario: Четыре правила сняты

- WHEN проверяют filter на anna после change
- THEN нет правил с comment `SYSL` и `layer7-protocol=ECH`
- AND нет правил с comment `ECH_block`
- AND нет иных filter с `layer7-protocol=ECH`

#### Scenario: Сосед после снятия

- WHEN смотрят начало полного списка filter
- THEN сразу после бывшего блока ECH стоит
  Drop Invalid Connections на input (comment с PRIORITY/PRIORIRY
  до/после правки опечаток)
- AND цепочки LAN, ICMP, SSH, Winbox и docker не разрезаны

### Requirement: Нет сиротского layer7-protocol ECH

На anna нет записи `/ip firewall layer7-protocol` с `name=ECH`
(regexp `A\x01$`), если на неё больше не ссылаются filter.

#### Scenario: Matcher удалён

- WHEN проверяют layer7-protocol после снятия четырёх filter
- THEN записи `name=ECH` нет

### Requirement: MQTT/DPI cloudflare-ech не трогают этим требованием

DNS static `cloudflare-ech.com` и mangle/byedpi swing этим change
не изменяют.

#### Scenario: byedpi ECH-домен на месте

- WHEN снимают filter ECH
- THEN static `cloudflare-ech.com` в address-list byedpi остаётся
