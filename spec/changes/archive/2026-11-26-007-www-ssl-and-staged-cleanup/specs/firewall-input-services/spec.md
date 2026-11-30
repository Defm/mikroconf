# firewall-input-services: дельта

## ADDED Requirements

### Requirement: www-ssl только не с гостя

На anna tcp/4443 принимается внутри `chain-router-services-lan`
правилом `in-interface=!guest-infrastructure-br`. Адреса источника у
правила нет. Comment — `www-ssl clients to server (w/o guest)`.
Правило стоит в теле цепочки перед `return`.

#### Scenario: Браузер не с гостя

- WHEN tcp/4443 приходит с main, docker или netinstall
- THEN срабатывает accept в `chain-router-services-lan`
- AND пакет с `guest-infrastructure-br` этим правилом не принимается

#### Scenario: Место в блоке

- WHEN смотрят полный список filter
- THEN accept tcp/4443 стоит после jump в `chain-router-services-lan`
  и перед `return` этой цепочки
- AND между jump и телом нет правила другой цепочки

### Requirement: Нет chain-telnet-staged-control

На anna нет цепочки `chain-telnet-staged-control`, jump в неё и drop
по `alist-fw-telnet-ban`.

#### Scenario: Telnet снят

- WHEN проверяют filter и address-list на anna
- THEN нет правил этой цепочки и jump в неё
- AND нет drop по `alist-fw-telnet-ban` на input и forward

### Requirement: Нет chain-rdp-staged-control

На anna нет цепочки `chain-rdp-staged-control`, jump в неё и списка
`alist-fw-rdp-allow`.

#### Scenario: RDP снят

- WHEN проверяют filter и address-list на anna
- THEN нет правил этой цепочки и jump в неё
- AND нет записи `192.168.168.160/28` в `alist-fw-rdp-allow`

## MODIFIED Requirements

### Requirement: Сервисы input в chain-router-services-lan

На anna DHCP, NTP, reverse-proxy :443, SMB :445, SNMP и www-ssl :4443
принимаются внутри `chain-router-services-lan`. Jump из `input`
ограничен `in-interface-list=list-router-input-services`. Конец цепочки
— return. Отдельных jump-цепочек этих сервисов нет.

#### Scenario: Jump с сервисных bridge

- WHEN пакет `input` приходит с интерфейса из `list-router-input-services`
- THEN срабатывает jump в `chain-router-services-lan`
- AND пакет с `wan A` в эту цепочку не входит

#### Scenario: Матчер сервиса

- WHEN пакет уже в `chain-router-services-lan`
- THEN DHCP и NTP принимаются без второго `in-interface-list`
- AND SNMP принимается только с `dst-port=161` и
  `in-interface=!guest-infrastructure-br`
- AND tcp/443, tcp/445 и tcp/4443 принимаются только с
  `in-interface=!guest-infrastructure-br`
- AND пакет с `guest-infrastructure-br` ни с одним из этих правил не совпадает
- AND пакет без своего accept доходит до return

#### Scenario: Прежних цепочек нет

- WHEN проверяют filter на anna
- THEN нет правил и jump для `chain-dhcp-server`, `chain-ntp-server`,
  `chain-reverse-proxy` и `chain-smb-control`

### Requirement: Comment accept отражает клиентов к сервису

Comment у `action=accept` внутри `chain-router-services-lan` имеет вид
`<service> clients to server`. Если правило не принимает гостя, comment
заканчивается ` (w/o guest)`. Comment не говорит `Accept <service> server`.

#### Scenario: Accept в зонтике

- WHEN смотрят accept этой цепочки
- THEN comment равны `DHCP clients to server`, `NTP clients to server`,
  `SNMP clients to server (w/o guest)`,
  `reverse-proxy clients to server (w/o guest)`,
  `smb clients to server (w/o guest)` и
  `www-ssl clients to server (w/o guest)`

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
- THEN пакет входит с `lo` и принимается в `chain-router-services-local`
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
