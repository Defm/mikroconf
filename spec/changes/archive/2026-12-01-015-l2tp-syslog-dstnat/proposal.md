# 015-l2tp-syslog-dstnat: syslog CHR через dstnat

Статус: archived

## Зачем

CHR шлёт syslog на `victoria.home`, а это `192.168.90.1`. Маршрут
`192.168.90.0/24` на CHR уже есть: активный OSPF через `tunnel-anna`.
Пакет приходит на anna по `chr-tunnel`, UDP `514` и `5140`.

Jump в `port-rdr-docker-chain` пускает только
`list-router-input-services`. `chr-tunnel` в этом списке нет, поэтому
dst-nat на `192.168.80.160` не срабатывает. Позже в `dstnat` правило
`accept` с comment `accept tunnel traffic` совпадает с источником из
`alist-fw-vpn-subnets` и назначением из `alist-nat-local-subnets` и
обработку NAT останавливает.

## Что меняется

- Только anna, `/ip firewall nat`.
- Второй jump в `dstnat` на ту же `port-rdr-docker-chain`. Матчеры:
  `dst-address-list=alist-nat-192.168.90.1` и
  `in-interface-list=list-l2tp-tunnels`. Comment —
  `port-rdr-docker-chain-l2tp`.
- Jump стоит после `return` существующего блока и раньше dstnat-правила
  с comment `accept tunnel traffic`. Тело цепочки не копируется и не
  сдвигается: сразу после прежнего jump по-прежнему dst-nat UDP
  `514,5140` и `return`.
- `add` только с `place-before` на это dstnat-правило `accept`.
- Запись на anna входит в шаги. После неё `doBackup` отдаёт снимок
  в прокси-репо, и приёмка идёт по этому снимку. Агент сам
  `src/config/*.safe.rsc` не правит.

## Вне рамок

- OSPF, blackhole и маршруты на CHR и anna.
- Actions и правила `/system logging` на CHR, anna и capxl.
- Состав `list-router-input-services` и `list-containers-outer`.
  `chr-tunnel` туда не добавляется.
- `/ip firewall filter`, включая `Accept New Connections`,
  `chain-containers-access` и `chain-docker-gw-transit`.
- Тело `port-rdr-docker-chain`: адрес `192.168.80.160`, порты
  `514,5140`, исключение гостя.
- DNS `victoria.home`, контейнер `victoria-logs`, reverse-proxy.
- Гость и `wan A`.

## Затрагиваемые capabilities

- `container-publish` — см.
  [`specs/container-publish/spec.md`](specs/container-publish/spec.md).

## Критерии приёмки

- [x] В nat anna два jump в `port-rdr-docker-chain` с
  `dst-address-list=alist-nat-192.168.90.1`. У прежнего
  `in-interface-list=list-router-input-services` и comment
  `port-rdr-docker-chain`. У нового
  `in-interface-list=list-l2tp-tunnels` и comment
  `port-rdr-docker-chain-l2tp`.
  Проверка: полный список nat.
- [x] Сразу после прежнего jump идут dst-nat
  `port-rdr-docker-chain-victorialogs-syslog (w/o guest)` и `return`.
  Между ними нет чужих правил. Новый jump стоит раньше dstnat
  `accept tunnel traffic` и не вставлен между прежним jump и `return`.
  Проверка: тот же список, соседи до и после обоих jump.
- [x] `chr-tunnel` нет в `list-router-input-services` и в
  `list-containers-outer`.
  Проверка: `/interface list member print` по этим спискам.
- [x] UDP с `10.0.0.1` на `192.168.90.1:5140` после правки уходит на
  `192.168.80.160`. Правило `Accept New Connections` не менялось.
  Проверка: torch `chr-tunnel` в той же сессии, что и запись.
- [x] Снимок пришёл через `doBackup`, не ручной правкой
  `src/config/anna.safe.rsc`. В снимке те же два jump и тот же порядок.
  Проверка: `git status` и пришедший файл.
- [x] `git diff --check` без замечаний по файлам этого изменения.

## Открытые вопросы

- Нет.
