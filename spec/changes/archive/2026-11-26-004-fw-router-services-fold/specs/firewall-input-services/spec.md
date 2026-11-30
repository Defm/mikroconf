# firewall-input-services: дельта

## ADDED Requirements

### Requirement: Сервисы input в chain-router-services-lan

На anna DHCP, NTP, reverse-proxy :443, SMB :445 и SNMP принимаются
внутри `chain-router-services-lan`. Jump из `input` ограничен
`in-interface-list=list-router-input-services`. Конец цепочки — return.
Отдельных jump-цепочек этих сервисов нет.

#### Scenario: Jump с сервисных bridge

- WHEN пакет `input` приходит с интерфейса из `list-router-input-services`
- THEN срабатывает jump в `chain-router-services-lan`
- AND пакет с `wan A` в эту цепочку не входит

#### Scenario: Матчер сервиса сохранён

- WHEN пакет уже в `chain-router-services-lan`
- THEN DHCP и NTP принимаются только с `list-router-input-services`
- AND tcp/443 принимается только с `src-address=192.168.90.0/24`
- AND tcp/445 принимается только с `alist-fw-smb-allow`
- AND SNMP принимается только с `in-interface=main-infrastructure-br`
- AND пакет без своего accept доходит до return

#### Scenario: Прежних цепочек нет

- WHEN проверяют filter на anna
- THEN нет правил и jump для `chain-dhcp-server`, `chain-ntp-server`,
  `chain-reverse-proxy` и `chain-smb-control`

### Requirement: Порт 80 только с lo

На anna нет прежних accept «Self fetch requests» и WEB. Единственный
accept tcp/80 стоит в `chain-router-services-local` и требует
`in-interface=lo`. С мостов новый tcp/80 доходит до
`#DROP UNKNOWN (INPUT)`.

#### Scenario: Оба старых accept сняты

- WHEN смотрят filter input на anna
- THEN нет правила «Self fetch requests» и нет accept WEB с портом 80
- AND accept `dst-port=80` есть только в `chain-router-services-local`
- AND у этого accept `in-interface=lo`
- AND новый tcp/80 с моста доходит до `#DROP UNKNOWN (INPUT)`

### Requirement: Нет chain-router-services-wan

На anna нет цепочки `chain-router-services-wan` и jump в неё.

#### Scenario: WAN-зонтик снят

- WHEN проверяют filter на anna
- THEN правила с `chain=chain-router-services-wan` отсутствуют
- AND jump с `jump-target=chain-router-services-wan` отсутствует

### Requirement: WebFig через reverse-proxy

WebFig anna открывается как `https://webfig.anna.home` через
`/ip reverse-proxy` на бэкенд `192.168.90.1:80` с сертификатом
`C.anna.proxy@CHR`. Клиентский допуск :443 не шире
`192.168.90.0/24`. Внутренний HTTP принимается только с `lo`.
Прямой tcp/4443 для LAN не принимается.

#### Scenario: Запись SNI

- WHEN смотрят `/ip reverse-proxy` на anna
- THEN есть запись `sni=webfig.anna.home`, адрес `192.168.90.1`, порт 80
- AND сертификат записи — `C.anna.proxy@CHR`
- AND comment записи — `https://webfig.anna.home`

#### Scenario: Внутренняя нога

- WHEN reverse-proxy открывает `192.168.90.1:80`
- THEN пакет входит с `lo` и принимается в `chain-router-services-local`
- AND jump в эту цепочку не совпадает с мостами списка
  `list-router-input-services`

#### Scenario: Клиент с основной LAN

- WHEN клиент из `192.168.90.0/24` открывает `https://webfig.anna.home`
- THEN соединение не отбрасывается `#DROP UNKNOWN (INPUT)` на :443
- AND прежние SNI victoria, netro, metrics, wiren, sprut по-прежнему
  принимаются тем же accept :443

## MODIFIED Requirements

### Requirement: Comment accept отражает клиентов к сервису

Comment у `action=accept` сервисов внутри `chain-router-services-lan`
описывает приём обращений клиентов к сервису на роутере.
Имя цепочки может называть роль. Comment не подменяет субъект.

#### Scenario: Accept в зонтике

- WHEN смотрят accept DHCP, NTP, reverse-proxy и SMB в
  `chain-router-services-lan`
- THEN comment в духе `clients to <service>` / `<service> clients`
- AND comment не говорит `Accept <service> server`
- AND у DHCP и NTP comment остаются `DHCP clients to server` и
  `NTP clients to server`

### Requirement: Непрерывный блок правил одной цепочки

Правила одной custom-цепочки в `/ip firewall filter` размещаются
последовательно, без разрыва правилами другой цепочки. Канон:
`jump` из caller, тело цепочки, `return` либо конец цепочки,
если последнее правило принимает или отбрасывает всё оставшееся.
Непрерывность смотрят по полному `print`. Колонку `#` в
`print where` / `print stats` не используют как доказательство разрыва.

#### Scenario: Блок LAN-зонтика

- WHEN смотрят полный `print` filter на anna
- THEN все правила с `chain=chain-router-services-lan` идут подряд
- AND между ними нет правил с другим `chain=`
- AND из `input` есть jump в эту цепочку, тело завершается return

#### Scenario: Блок Winbox

- WHEN смотрят полный `print` filter на anna
- THEN все правила с `chain=chain-winbox-staged-control` идут подряд
- AND между ними нет правил с другим `chain=`
- AND jump из `input` ограничен `tcp` и `dst-port=8291`

### Requirement: Бдительные и длительные тесты смежников после снятия каталога

После изменения input-сервисов anna обязательны разовый smoke и просмотр
drop-лога. Живы DHCP, NTP, DNS, SSH, Winbox, SMB, VPN, CAP/OSPF и
HTTPS :443. Tcp/80 на роутер и tcp/8888 ожидаемо отбрасываются.

#### Scenario: Smoke после выката

- WHEN завершён выкат этого изменения
- THEN проверяют DHCP, NTP, DNS, SSH, Winbox, SMB, VPN, CAP/OSPF,
  прежние SNI :443 и `https://webfig.anna.home`
- AND новый tcp/80 на роутер и tcp/8888 не принимаются

#### Scenario: Длительное наблюдение

- WHEN оператор назначает контрольную точку после выката
- THEN повторно смотрят смежников из smoke
- AND в `#DROP UNKNOWN (INPUT)` нет массовых drop нужных LAN-сервисов
  DHCP, NTP, SMB, :443 и Winbox с allow-list

## REMOVED Requirements

### Requirement: DHCP через chain-dhcp-server

Причина: accept DHCP переехал в `chain-router-services-lan`.
Отдельная цепочка снимается.

### Requirement: NTP через chain-ntp-server

Причина: accept NTP переехал в `chain-router-services-lan`.
Отдельная цепочка снимается.

### Requirement: Reverse-proxy TCP/443 для контейнерных UI

Причина: accept :443 переехал в `chain-router-services-lan`
с тем же `src-address=192.168.90.0/24`. Имя `chain-reverse-proxy`
больше не канон. Сценарий UI по SNI перенесён в требование WebFig
и в сценарий клиента с основной LAN. Каталог common-ports не возвращается.
