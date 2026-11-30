# firewall-input-services: дельта

## ADDED Requirements

### Requirement: Нет chain-dns-amp-attack на anna

На anna нет цепочки `chain-dns-amp-attack`, jump в неё, бана
`alist-fw-dns-amp-ban` и списка `alist-fw-dns-allow`. На chr эта
цепочка и capability `dns-amp` не меняются.

#### Scenario: Amp снята

- WHEN проверяют filter и address-list на anna
- THEN нет правил `chain=chain-dns-amp-attack` и jump с
  `jump-target=chain-dns-amp-attack`
- AND нет записей списков `alist-fw-dns-allow` и `alist-fw-dns-amp-ban`
- AND цепочка amp на chr на месте

#### Scenario: Чужой UDP/53 без бана

- WHEN UDP/53 приходит на anna с `wan A`
- THEN источник не попадает в `alist-fw-dns-amp-ban`
- AND пакет не принимается зонтиком `chain-router-services-lan`

### Requirement: Redirect DNS с четырёх мостов

На anna UDP/53 и TCP/53 с интерфейсов `list-router-input-services`
переписываются на роутер цепочкой `chain-dns-redirect`. Jump один, без
порта и без исключения адреса назначения. `wan A` в jump не входит.
Блок непрерывен и стоит после правил ALICE и до jump
`masq-docker-chain`. Выключенных redirect с прежним comment нет.

#### Scenario: Чужой DNS с моста

- WHEN UDP/53 или TCP/53 приходит с main, guest, docker или netinstall
- THEN пакет входит в `chain-dns-redirect` и действие redirect
- AND правило совпадает и когда адрес назначения уже адрес anna, и
  когда это чужой DNS
- AND после redirect его принимает соответствующий accept
  `dst-port=53` в `chain-router-services-lan`

#### Scenario: ALICE раньше jump

- WHEN TCP/53 или UDP/53 идёт от `192.168.90.196`
- THEN его забирает прежний dst-nat ALICE
- AND в `chain-dns-redirect` этот пакет не входит

#### Scenario: Место блока

- WHEN смотрят полный список nat
- THEN сразу после правил ALICE идут jump, redirect UDP/53, redirect
  TCP/53 и `return` цепочки `chain-dns-redirect`
- AND сразу после `return` остаётся jump `masq-docker-chain`
- AND между jump и телом нет правила другой цепочки

## MODIFIED Requirements

### Requirement: Сервисы input в chain-router-services-lan

На anna DHCP, NTP, DNS UDP/53, DNS TCP/53, mDNS UDP/5353,
reverse-proxy :443, SMB :445, SNMP и www-ssl :4443 принимаются внутри
`chain-router-services-lan`. Jump из `input` ограничен
`in-interface-list=list-router-input-services`. Конец цепочки —
return. Отдельных jump-цепочек этих сервисов нет. У DNS и mDNS нет
`in-interface=!guest-infrastructure-br` и нет address-list.

#### Scenario: Jump с сервисных bridge

- WHEN пакет `input` приходит с интерфейса из `list-router-input-services`
- THEN срабатывает jump в `chain-router-services-lan`
- AND пакет с `wan A` в эту цепочку не входит

#### Scenario: Матчер сервиса

- WHEN пакет уже в `chain-router-services-lan`
- THEN DHCP и NTP принимаются без второго `in-interface-list`
- AND DNS принимается с `dst-port=53` по UDP и по TCP, mDNS
  принимается с `dst-port=5353` по UDP, без исключения гостя и без
  address-list
- AND SNMP принимается только с `dst-port=161` и
  `in-interface=!guest-infrastructure-br`
- AND tcp/443, tcp/445 и tcp/4443 принимаются только с
  `in-interface=!guest-infrastructure-br`
- AND пакет с `guest-infrastructure-br` совпадает с accept DNS и mDNS
- AND пакет с `guest-infrastructure-br` не совпадает с SNMP, tcp/443,
  tcp/445 и tcp/4443
- AND пакет без своего accept доходит до return

#### Scenario: Прежних цепочек нет

- WHEN проверяют filter на anna
- THEN нет правил и jump для `chain-dhcp-server`, `chain-ntp-server`,
  `chain-reverse-proxy` и `chain-smb-control`

### Requirement: Comment accept отражает клиентов к сервису

Comment у `action=accept` внутри `chain-router-services-lan` имеет вид
`<service> clients to server`. Если правило не принимает гостя, comment
заканчивается ` (w/o guest)`. Comment не говорит `Accept <service> server`.
У обоих accept порта 53 comment один и тот же, без постфикса гостя.
У mDNS постфикса гостя нет.

#### Scenario: Accept в зонтике

- WHEN смотрят accept этой цепочки
- THEN comment равны `DHCP clients to server`, `NTP clients to server`,
  `DNS clients to server` у UDP/53 и у TCP/53,
  `mDNS clients to server`,
  `SNMP clients to server (w/o guest)`,
  `reverse-proxy clients to server (w/o guest)`,
  `smb clients to server (w/o guest)` и
  `www-ssl clients to server (w/o guest)`

### Requirement: Бдительные и длительные тесты смежников после снятия каталога

После изменения input-сервисов anna обязательны разовый smoke и просмотр
drop-лога. Живы DHCP, NTP, DNS UDP/53 и TCP/53, mDNS UDP/5353, SSH,
Winbox, SMB, VPN, CAP/OSPF и HTTPS :443. Tcp/80 на роутер и tcp/8888
ожидаемо отбрасываются. UDP/53 с `wan A` не банится цепочкой amp.

#### Scenario: Smoke после выката

- WHEN завершён выкат этого изменения
- THEN проверяют DHCP, NTP, DNS, SSH, Winbox, SMB, VPN, CAP/OSPF,
  прежние SNI :443 и `https://webfig.anna.home`
- AND новый tcp/80 на роутер и tcp/8888 не принимаются
- AND UDP/53 и TCP/53 с четырёх мостов не отбрасываются
  `#DROP UNKNOWN (INPUT)`

#### Scenario: Длительное наблюдение

- WHEN оператор назначает контрольную точку после выката
- THEN повторно смотрят смежников из smoke
- AND в `#DROP UNKNOWN (INPUT)` нет массовых drop нужных LAN-сервисов
  DHCP, NTP, DNS, mDNS, SMB, :443 и Winbox с allow-list
