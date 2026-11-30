# firewall-input-services

Входящие сервисы router input на anna: DHCP, NTP, DNS UDP/53, DNS TCP/53,
mDNS UDP/5353, reverse-proxy :443, SMB :445, SNMP и www-ssl :4443 внутри
`chain-router-services-lan`.
Каталога common-ports нет. Порт 80 принимается только с `lo`.

## Requirements

### Requirement: Нет каталога common-ports на anna

На `anna` во filter firewall нет цепочки-каталога `chain-self-common-ports`
и jump в неё из `input`.

#### Scenario: Каталог отсутствует

- WHEN проверяют filter на anna
- THEN правила с `chain=chain-self-common-ports` отсутствуют
- AND jump с `jump-target=chain-self-common-ports` отсутствует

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

### Requirement: Нет chain-router-services-wan

На anna нет цепочки `chain-router-services-wan` и jump в неё.

#### Scenario: WAN-зонтик снят

- WHEN проверяют filter на anna
- THEN правила с `chain=chain-router-services-wan` отсутствуют
- AND jump с `jump-target=chain-router-services-wan` отсутствует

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

### Requirement: Состав list-router-input-services

`list-router-input-services` содержит ровно bridge с dhcp-server anna:
`main-infrastructure-br`, `guest-infrastructure-br`,
`docker-infrastructure-br`, `adm-netinstall-br`.

#### Scenario: Члены списка

- WHEN смотрят members `list-router-input-services`
- THEN в списке эти четыре bridge
- AND `wan A` в списке отсутствует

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

### Requirement: Непрерывный блок правил одной цепочки

Каждая новая или изменяемая custom-цепочка в `/ip firewall filter`
соблюдает порядок и идёт непрерывно. Сразу после `jump` из вызывающей
цепочки стоит тело, затем `return`. `return` стоит всегда, последним
правилом цепочки. Accept или drop в теле, даже если он забирает всё
оставшееся, `return` не заменяет. Между `jump` и телом
и между правилами тела нет правил другой цепочки. Непрерывность смотрят
по полному списку правил. Колонку `#` в `print where` / `print stats`
не используют как доказательство разрыва. Соседства одних только правил
тела недостаточно.

#### Scenario: Jump и тело подряд

- WHEN цепочка новая или изменение меняет её состав
- THEN в полном списке filter сразу после `jump` идут правила этой цепочки
- AND между `jump` и первым правилом тела нет правила другой цепочки
- AND между правилами тела нет правила другой цепочки
- AND тело заканчивается `return`

#### Scenario: Вставка в середину списка

- WHEN добавляют новую цепочку
- THEN её `jump` и тело стоят в том месте списка, где этот трафик должен
  встретить `jump`
- AND блок не дописан в конец filter после финальных drop
- AND вставка не разрезает уже существующую цепочку: блок не стоит между
  чужим `jump` и его телом и не внутри чужого тела

#### Scenario: Путь до и после вставки

- WHEN цепочку вставили или изменили её состав
- THEN названо, какое правило принимало затронутый трафик до изменения и
  какое принимает после
- AND проверены правила непосредственно перед блоком и сразу после него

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
