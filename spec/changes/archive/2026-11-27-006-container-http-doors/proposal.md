# 006-container-http-doors: публикация контейнеров anna

Статус: archived

## Зачем

У контейнерных HTTP-служб на anna три двери в один порт: SNI на `:443`,
TCP dst-nat на `192.168.90.1` и прямой `forward` на `192.168.80.0/24`.
Reverse-proxy открывает контейнер по его адресу сам, поэтому NAT ему не
нужен. Прямой HTTP обходит допуск `192.168.90.0/24` и сертификат.

UDP `514` и `5140` на адрес роутера — другая дверь. Reverse-proxy её не
закрывает: у него нет приёма UDP-журнала. Без dst-nat чужой syslog на
адрес роутера не попадает в Victoria. Сейчас у этого NAT нет ограничения
источника.

## Что меняется

- С anna снимаются TCP dst-nat, которые повторяют reverse-proxy:
  `comment=netro` (`192.168.90.1:7575` → `192.168.80.166:7575`) и правила
  `port-rdr-docker-chain` `9428` → `192.168.80.160`, `8428` →
  `192.168.80.162`. Записи `/ip reverse-proxy` для netro и Victoria
  остаются. Запись `metrics.anna.home` → `192.168.80.162:8428` снимается:
  контейнера по этому адресу нет. Вместе с ней уходят ARP, DHCP-lease
  и simple queue на `192.168.80.162`. Запись `/app` `victoria-metrics`
  встроенная: `remove` и снятие `network` не проходят. Её выключают,
  свойство `network` остаётся.
- UDP `514,5140` → `192.168.80.160` остаётся dst-nat в цепочке
  `port-rdr-docker-chain`. `in-interface-list=list-router-input-services`
  стоит на jump в `dstnat`, не на правиле syslog. На правиле syslog
  остаётся `in-interface=!guest-infrastructure-br`: из списка проходят
  main, docker и netinstall, гость нет, `wan A` в список не входит.
  Comment правила заканчивается на ` (w/o guest)`. Имя цепочки, comment
  jump и return не меняются.
  Новая цепочка для журнала не создаётся. Веб-правила `9428` и `8428`
  из этой цепочки уходят, comment удаляемых правил уходит вместе с ними.
- Правка этой NAT-цепочки соблюдает те же требования, что custom-цепочка
  filter. Блок непрерывен. Команда `add` без `place-before` не ставит
  его в конец списка и не разрезает чужой блок. Проверка смотрит полный
  список nat и правила непосредственно до блока и сразу после него.
- Прямой проход к контейнерам идёт custom-цепочкой
  `chain-containers-access`. Jump матчит `list-containers-outer` (main,
  guest, netinstall, `wan A`, `docker-infrastructure-br`) на входе и
  `out-interface=docker-infrastructure-br` на выходе. Address-list и
  `list-containers-veth` на этом jump нет, список veth снят. В цепочке
  один accept: чужой syslog после dst-nat (`connection-nat-state=dstnat`,
  UDP `514,5140`). Пакет контейнер→контейнер (вход veth) в jump не
  попадает и доходит до `Accept New Connections`. Новый veth на бридже
  отдельно в firewall не добавляется. Дальше `reject`
  `Prevent outer containers access` с `reject-with=icmp-admin-prohibited`
  и `in-interface-list=all`, затем
  `return`. Jump этой цепочки стоит в середине filter, сразу перед
  `Jump to RFC SSH Chain` и сразу после `chain-docker-gw-transit`, далеко до
  `Accept New Connections` и финальных drop. Правило
  `Accept New Connections` не меняется. Собственный syslog роутера идёт
  в `victoria.home` (`192.168.80.160`) из `output`. На capxl
  `remote` остаётся `victoria.home`, а статическая DNS `victoria.home`
  указывает на `192.168.90.1`, чтобы журнал попал в этот dst-nat.
  DNS-запись `victoria.home` на anna не переписывается. Четыре правила
  `drop new forward to 192.168.80.0/24` снимаются. Netwatch
  `192.168.80.160:9428` и socksify `192.168.80.2` не меняются.
  Транзит через шлюз на docker-бридже, с назначением вне сети
  контейнеров, принимает отдельная цепочка `chain-docker-gw-transit`.
  Она стоит сразу после `DUMMY2` и перед jump
  `chain-containers-access`. Jump общий: выход
  `docker-infrastructure-br` и `dst-address-list=!alist-fw-containers`.
  Подсеть один раз в `alist-fw-containers`. В теле сейчас один accept,
  `comment=byedpi-tunnel`, `routing-mark=rmark-docker-redirect`, затем
  `return`. Mark и входной список на jump не стоят.
- DNS `victoria.home` → `192.168.80.160` остаётся.

## Вне рамок

- `004-fw-router-services-fold` и уже записанное на anna по WebFig,
  Winbox и `/ip proxy`.
- Обмен контейнеров друг с другом внутри docker-сети.
- Сертификаты, имена SNI, `www-ssl`, chr.
- Правка `src/config/*.safe.rsc` агентом. Снимок приходит бэкапом.

## Затрагиваемые capabilities

- `container-publish` — см. [`specs/container-publish/spec.md`](specs/container-publish/spec.md).

## Критерии приёмки

- [x] `https://netro.anna.home` и `https://victoria.anna.home` с
  `192.168.90.0/24` открываются после снятия TCP-NAT. Записи
  `metrics.anna.home` в `/ip reverse-proxy` нет. Проверка: разовый HTTPS
  с main и `/ip reverse-proxy print`.
- [x] `http://192.168.90.1:7575`, `:9428` и `:8428` больше не ведут в
  контейнеры. Проверка: `/ip firewall nat print` без этих dst-nat.
- [x] Новый `forward` с `list-containers-outer` и выходом
  `docker-infrastructure-br` не устанавливается, кроме syslog после
  dst-nat. Вход veth в этот jump не попадает. `list-containers-veth`
  нет. `output` на `victoria.home` и netwatch `:9428` живы. Проверка:
  полный filter print цепочки `chain-containers-access` и правил до и
  после её jump. Правил `drop new forward to 192.168.80.0/24` нет.
- [x] UDP на `192.168.90.1:514` и `:5140` с main уходит на
  `192.168.80.160` через dst-nat, не через `/ip reverse-proxy`. С guest
  и `wan A` этот NAT не срабатывает. Проверка: `/ip firewall nat print`
  по портам `514` и `5140` и `/ip reverse-proxy print`.
- [x] Имя `port-rdr-docker-chain`, comment jump и comment return те же,
  что до правки. Comment правила syslog —
  `port-rdr-docker-chain-victorialogs-syslog (w/o guest)`. В полном списке nat jump,
  оставшееся тело и return идут подряд. Удаление `comment=netro` и
  веб-правил не разрезает `masq-docker-chain` и этот блок. Проверка:
  `/ip firewall nat print` целиком, правила непосредственно до блока и
  сразу после него.
- [x] Новый `forward` с выходом `docker-infrastructure-br`, назначением
  вне `alist-fw-containers` и `routing-mark=rmark-docker-redirect`
  принимает `chain-docker-gw-transit`. На jump нет `routing-mark` и нет
  `in-interface-list`. В теле accept `comment=byedpi-tunnel`, затем
  `return`. Блок сразу после `DUMMY2` и сразу перед jump
  `chain-containers-access`. Проверка: полный filter print этих соседей.
- [x] `./tools/check-repository.sh` и `git diff --check` без замечаний.
  Агент не менял `src/config/*.safe.rsc`.
  Проверка: обе команды и `git status` по `src/config`.

## Открытые вопросы

- Прямой HTTP с main закрывается этой же целью. Если к apply найдётся
  живая закладка на `192.168.80.x` или `victoria.home:9428`, шаг
  `forward` останавливается до отдельного «да».
