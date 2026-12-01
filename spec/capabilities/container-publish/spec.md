# container-publish

Публикация HTTP-контейнеров anna через `/ip reverse-proxy` и закрытие
прямого `forward` цепочкой `chain-containers-access`. Чужой syslog на
адрес роутера остаётся dst-nat. Транзит через шлюз на docker-бридже
идёт отдельной цепочкой `chain-docker-gw-transit`.

## Requirements

### Requirement: HTTP контейнеров только через reverse-proxy

На anna HTTP-службы netro, Victoria и metrics публикуются записями
`/ip reverse-proxy`. TCP dst-nat тех же портов на `192.168.90.1` нет.
Новый `forward` с внешнего входа на контейнер проходит только через
цепочку `chain-containers-access`. Jump матчит
`in-interface-list=list-containers-outer` (main, guest, netinstall,
`wan A`, `docker-infrastructure-br`) и `out-interface=docker-infrastructure-br`. Address-list на
этом jump нет. `list-containers-veth` нет. В цепочке нет общего accept
и нет drop по списку входов. Пакет контейнер→контейнер (вход veth) в
jump не попадает. Новый veth на бридже в firewall не добавляется.

#### Scenario: SNI на месте

- WHEN смотрят `/ip reverse-proxy` на anna
- THEN есть SNI `netro.anna.home` и `victoria.anna.home` на прежние
  адреса контейнеров
- AND записи `metrics.anna.home` нет
- AND клиент с `192.168.90.0/24` открывает netro и Victoria по HTTPS

#### Scenario: TCP-NAT снят

- WHEN смотрят `/ip firewall nat` на anna
- THEN нет dst-nat `192.168.90.1:7575`, `:9428` и `:8428` на контейнеры

#### Scenario: Прямой адрес закрыт

- WHEN новый `forward` с `list-containers-outer` идёт в подсеть
  контейнеров и это не syslog после dst-nat
- THEN цепочка `chain-containers-access` его не принимает
- AND общий accept новых `forward` не меняется
- AND остаток цепочки отвечает `reject` `Prevent outer containers access`
  с `reject-with=icmp-admin-prohibited` и `in-interface-list=all`
- AND после этого `reject` стоит `return`
- AND соединение не устанавливается
- AND `output` роутера на `victoria.home` и netwatch `:9428` не режется

#### Scenario: Контейнер к контейнеру без второго accept

- WHEN новый `forward` идёт с veth на другой контейнер той же подсети
- THEN jump в `chain-containers-access` не срабатывает
- AND правила `Accept containers to containers` нет
- AND пакет доходит до `Accept New Connections`

#### Scenario: Новый veth без списка

- WHEN добавляют контейнер с новым veth на `docker-infrastructure-br`
- THEN отдельной записи этого veth в firewall нет
- AND новый `forward` с `list-containers-outer` на его адрес получает
  `reject` в `chain-containers-access`

#### Scenario: Syslog после dst-nat с main или netinstall

- WHEN UDP `514` или `5140` пришёл на адрес роутера с main или netinstall
  и dst-nat подменил назначение на Victoria
- THEN `forward` этого пакета принимает accept цепочки
  `chain-containers-access` с `connection-nat-state=dstnat`

#### Scenario: Syslog после dst-nat с docker

- WHEN такой UDP пришёл с `docker-infrastructure-br` и dst-nat подменил
  назначение
- THEN `forward` принимает accept цепочки `chain-containers-access`
  с `connection-nat-state=dstnat`
- AND прочий новый `forward` с этим входом и выходом в бридж получает
  `reject`

### Requirement: Syslog на адрес роутера без гостя

UDP `514` и `5140` на `192.168.90.1` уходит на `192.168.80.160` через
dst-nat. Вход в цепочку задают два jump из `dstnat`. Оба смотрят
`dst-address-list=alist-nat-192.168.90.1` и
`jump-target=port-rdr-docker-chain`.

Прежний jump смотрит `in-interface-list=list-router-input-services`.
Его comment — `port-rdr-docker-chain`. Так проходят main, docker и
netinstall. Guest этот NAT не получает: в теле стоит
`in-interface=!guest-infrastructure-br`. `wan A` нет ни в списке
служб, ни в `list-l2tp-tunnels`, поэтому тот jump его не берёт.

Второй jump смотрит `in-interface-list=list-l2tp-tunnels`. Его
comment — `port-rdr-docker-chain-l2tp`. Он стоит после `return`
прежнего блока и раньше правила `chain=dstnat` с comment
`accept tunnel traffic`. Между прежним jump и `return` этого второго
jump нет.

На правиле syslog списка интерфейсов нет, там только
`in-interface=!guest-infrastructure-br`. Comment тела —
`port-rdr-docker-chain-victorialogs-syslog (w/o guest)`. Comment у
`return` — `port-rdr-docker-chain`. `/ip reverse-proxy` эти порты не
публикует. Имя `victoria.home` на anna остаётся `192.168.80.160`.
На capxl статическая DNS `victoria.home` равна `192.168.90.1`, а
`remote` action остаётся именем `victoria.home`. Собственный
`remote=victoria.home` anna идёт из `output` на `192.168.80.160` и
этот dst-nat не использует.

`chr-tunnel` не входит в `list-router-input-services` и не входит в
`list-containers-outer`. После подмены адреса новый `forward` с
туннеля на `192.168.80.160` не попадает в `chain-docker-gw-transit`
и не попадает в `chain-containers-access`. Его принимает неизменённый
accept `Accept New Connections`.

#### Scenario: Журнал с main, docker или netinstall

- WHEN UDP на `192.168.90.1:514` или `:5140` приходит с
  `main-infrastructure-br`, `docker-infrastructure-br` или
  `adm-netinstall-br`
- THEN назначение становится `192.168.80.160`
- AND это делает dst-nat, не запись `/ip reverse-proxy`
- AND срабатывает прежний jump, не jump с comment
  `port-rdr-docker-chain-l2tp`

#### Scenario: Журнал с L2TP

- WHEN UDP на `192.168.90.1:514` или `:5140` приходит с интерфейса из
  `list-l2tp-tunnels`
- THEN назначение становится `192.168.80.160`
- AND это делает тот же dst-nat тела
  `port-rdr-docker-chain-victorialogs-syslog (w/o guest)`
- AND пакет доходит до этого тела через jump с comment
  `port-rdr-docker-chain-l2tp`, раньше dstnat `accept tunnel traffic`

#### Scenario: Журнал с гостя или wan

- WHEN такой UDP приходит с `guest-infrastructure-br` или `wan A`
- THEN NAT syslog его не переписывает

#### Scenario: Forward с туннеля после подмены

- WHEN dst-nat уже подменил такой UDP с `list-l2tp-tunnels` на
  `192.168.80.160`
- THEN `chain-docker-gw-transit` этот пакет не принимает
- AND `chain-containers-access` этот пакет не принимает
- AND его принимает accept comment `Accept New Connections`
- AND это accept не переписан этим изменением

#### Scenario: Имя и comment цепочки на месте

- WHEN смотрят `/ip firewall nat` на anna
- THEN есть прежний jump и `return` цепочки `port-rdr-docker-chain`
  с comment `port-rdr-docker-chain`
- AND есть второй jump с comment `port-rdr-docker-chain-l2tp`,
  `in-interface-list=list-l2tp-tunnels` и тем же
  `dst-address-list=alist-nat-192.168.90.1`
- AND правило UDP `514,5140` имеет chain `port-rdr-docker-chain` и
  comment `port-rdr-docker-chain-victorialogs-syslog (w/o guest)`
- AND в этой цепочке нет dst-nat `9428` и `8428`
- AND сразу после прежнего jump идут тело и `return`, без второго
  jump между ними

#### Scenario: Списки входа не шире

- WHEN смотрят членов `list-router-input-services` и
  `list-containers-outer`
- THEN `chr-tunnel` нет ни в одном из них

### Requirement: Непрерывный блок NAT-цепочки

Изменяемая custom-цепочка в `/ip firewall nat` соблюдает тот же порядок,
что custom-цепочка в `/ip firewall filter`. Сразу после `jump` из
вызывающей цепочки стоит тело, затем `return`. `return` стоит всегда,
последним правилом цепочки. Accept или drop в теле его не заменяет. Между `jump`
и телом и между правилами тела нет правил другой цепочки. Непрерывность
смотрят по полному списку правил. Колонку `#` в `print where` не
используют как доказательство разрыва. Соседства одних только правил тела
недостаточно. Команда `add` без `place-before` ставит правило последним
и этот порядок ломает.

#### Scenario: Jump и тело подряд

- WHEN изменение меняет состав `port-rdr-docker-chain`
- THEN в полном списке nat сразу после `jump` идут правила этой цепочки
- AND между `jump` и первым правилом тела нет правила другой цепочки
- AND между правилами тела нет правила другой цепочки
- AND тело заканчивается `return`

#### Scenario: Удаление не режет чужой блок

- WHEN снимают `comment=netro` и TCP dst-nat `9428` и `8428`
- THEN блок `masq-docker-chain` остаётся целым: его `jump`, тело и
  `return` идут подряд
- AND блок `port-rdr-docker-chain` остаётся целым
- AND названо, какое правило вело затронутый трафик до правки и какое
  ведёт после
- AND проверены правила непосредственно перед каждым изменённым блоком и
  сразу после него

### Requirement: Транзит через шлюз на docker-бридже

Новый `forward`, у которого выход `docker-infrastructure-br`, а
назначение не в `alist-fw-containers`, проходит цепочку
`chain-docker-gw-transit`. На jump нет `routing-mark` и нет
`in-interface-list`. Подсеть контейнеров записана один раз этим списком.
Имя контейнера-прокси стоит на accept внутри. Сейчас это
`comment=byedpi-tunnel` и `routing-mark=rmark-docker-redirect`.
`return` последний. Блок стоит сразу после `DUMMY2` и сразу перед jump
`chain-containers-access`. Прямой адрес контейнера в эту цепочку не
попадает.

#### Scenario: Jump общий

- WHEN смотрят jump `chain-docker-gw-transit`
- THEN у него `out-interface=docker-infrastructure-br`
- AND `dst-address-list=!alist-fw-containers`
- AND нет `routing-mark` и нет `in-interface-list`

#### Scenario: Byedpi назван в теле

- WHEN новый `forward` выходит в `docker-infrastructure-br`, назначение
  вне списка контейнеров и `routing-mark=rmark-docker-redirect`
- THEN его принимает accept с `comment=byedpi-tunnel`
- AND следующий прокси потребует отдельный accept перед `return`

#### Scenario: Адрес контейнера мимо цепочки

- WHEN новый `forward` идёт на адрес из `alist-fw-containers`
- THEN jump `chain-docker-gw-transit` не срабатывает

#### Scenario: Блок не режет соседей

- WHEN смотрят полный список filter
- THEN сразу перед jump стоит `DUMMY2`
- AND сразу после `return` стоит jump `chain-containers-access`
- AND между jump, accept и `return` нет правил другой цепочки
