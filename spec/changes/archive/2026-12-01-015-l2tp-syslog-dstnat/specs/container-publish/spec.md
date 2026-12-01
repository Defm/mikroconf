# container-publish: дельта

## MODIFIED Requirements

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
