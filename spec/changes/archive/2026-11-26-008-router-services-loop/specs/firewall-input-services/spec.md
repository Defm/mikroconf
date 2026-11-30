# firewall-input-services: дельта

## MODIFIED Requirements

### Requirement: Порт 80 только с lo

На anna нет прежних accept «Self fetch requests» и WEB. Единственный
accept tcp/80 стоит в `chain-router-services-loop` и требует
`in-interface=lo`. Jump в эту цепочку тоже только с `in-interface=lo`.
Comment accept — `Self-services over SNI via reverse-proxy`. Comment
jump — `Jump to router loop services`. Comment return —
`Return from chain-router-services-loop`. Имени
`chain-router-services-local` нет. С мостов новый tcp/80 доходит до
`#DROP UNKNOWN (INPUT)`. Блок непрерывен и стоит между цепочкой SSH
и цепочкой Winbox: сразу перед jump — passthrough forward comment
`DUMMY3`, сразу после return — passthrough forward comment `DUMMY4`.
Финальный drop input к блоку не примыкает.

#### Scenario: Оба старых accept сняты

- WHEN смотрят filter input на anna
- THEN нет правила «Self fetch requests» и нет accept WEB с портом 80
- AND accept `dst-port=80` есть только в `chain-router-services-loop`
- AND у этого accept `in-interface=lo`
- AND comment этого accept — `Self-services over SNI via reverse-proxy`
- AND новый tcp/80 с моста доходит до `#DROP UNKNOWN (INPUT)`

#### Scenario: Блок между SSH и Winbox

- WHEN смотрят полный список filter
- THEN сразу после jump в `chain-router-services-loop` идут accept
  и return этой цепочки
- AND между jump и телом нет правила другой цепочки
- AND сразу перед jump стоит passthrough forward comment `DUMMY3`
- AND сразу после return стоит passthrough forward comment `DUMMY4`
- AND следующее правило input после блока — jump Winbox
- AND финальный drop input к блоку не примыкает
- AND правил с именем `chain-router-services-local` нет

#### Scenario: Путь после переноса в середину

- WHEN сравнивают путь до переноса блока в середину и после
- THEN tcp/80 с `lo` принимает accept этой цепочки
- AND прочий input с `lo` после return попадает на jump Winbox
- AND input не с `lo` этот jump пропускает
- AND tcp/80 с моста доходит до `#DROP UNKNOWN (INPUT)`

### Requirement: WebFig через reverse-proxy

WebFig anna открывается как `https://webfig.anna.home` через
`/ip reverse-proxy` на бэкенд `192.168.90.1:80` с сертификатом
`C.anna.proxy@CHR`. Внутренний HTTP принимается только с `lo`.
Прямой tcp/4443 принимается в `chain-router-services-lan`, кроме
`guest-infrastructure-br`.

#### Scenario: Запись SNI

- WHEN смотрят `/ip reverse-proxy` на anna
- THEN есть запись `sni=webfig.anna.home`, адрес `192.168.90.1`, порт 80
- AND сертификат записи — `C.anna.proxy@CHR`
- AND comment записи — `https://webfig.anna.home`

#### Scenario: Внутренняя нога

- WHEN reverse-proxy открывает `192.168.90.1:80`
- THEN пакет входит с `lo` и принимается в `chain-router-services-loop`
- AND jump в эту цепочку не совпадает с мостами списка
  `list-router-input-services`

#### Scenario: Клиент с основной LAN

- WHEN клиент из `192.168.90.0/24` открывает `https://webfig.anna.home`
- THEN соединение не отбрасывается `#DROP UNKNOWN (INPUT)` на :443
- AND прежние SNI victoria, netro, metrics, wiren, sprut по-прежнему
  принимаются тем же accept :443

#### Scenario: Прямой www-ssl

- WHEN tcp/4443 приходит не с `guest-infrastructure-br` и уже в зонтике
- THEN его принимает accept www-ssl этой цепочки
