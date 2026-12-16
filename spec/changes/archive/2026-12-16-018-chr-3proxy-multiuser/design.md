# 018-chr-3proxy-multiuser: проектное решение

## Контекст

Снимок chr `src/config/chr.safe.rsc` от 2026-12-10, RouterOS 7.25.1.
Публичный вход `proxy.usetheforce.io:443` уже идёт так:

```text
клиент HTTPS CONNECT + Basic
  → dst-nat на HAProxy 192.168.97.4:443 (mode tcp, SNI passthrough)
    → Glider 172.17.0.6:8443 (TLS сам, один user:pass)
      → WAN, только TCP/443 и DNS 1.1.1.1
```

HAProxy TLS для этого SNI не терминирует. Сертификат выпускает Caddy;
каталог домена смонтирован в Glider как `/certs`.

`docker-infrastructure-br` — `172.17.0.0/28`, шлюз `.1`. Заняты
`.2` telemt, `.3` telemt-webui, `.4` caddy, `.5` gitwatch, `.6` glider,
`.7` hermes. Свободны `.8`–`.14`. Новый контейнер берёт **`.8`**.

У Glider jump в `forward` стоят рано, а тело `glider-guard` — в конце
filter, после `Accept New Connections`. Это разрыв непрерывной цепочки.
L2 bridge filter Glider в это изменение не переносим: на мосту
`use-ip-firewall=yes`, изоляцию 3proxy закрываем IP filter.

В `forward` есть широкий accept `Accept New Connections` и
`CADDY FWD` (`port=443,4430,1443`). `port=` совпадает с источником
или назначением. Исход 3proxy на TCP/443 после `return` из цепочки
иначе заберёт `CADDY FWD`. В `input` ранние accept `CADDY INP`,
WINBOX, NTP, WG без списка, который исключал бы контейнер.

Список `alist-fw-local-subnets` подсеть docker не содержит: accept
`VPN` источник 3proxy сам не заберёт.

Список `glider-denied` уже держит RFC1918, bogon и публичный адрес CHR.
Второй такой же набор префиксов не заводим: цепочка 3proxy ссылается
на `glider-denied`. Переименование списка — вне рамок, пока жив Glider.

## Решение

### Контейнер и TLS

Один контейнер `3proxy`. Образ: `3proxy/3proxy:1.0.5`, не `latest`.
Digest до первого pull на CHR не выдумываем; после pull дописывается
сюда строкой `image-id` / digest.

TLS встроен с 0.9.7 при `WITH_SSL`; официальный full-образ это даёт.

Каркас `3proxyfile.live` (имена как у остальных контейнеров CHR:
`<service>file.live`). Пароли только на устройстве, в Git не копировать.
Host: `/docker/runs/3proxy/3proxyfile.live`. Каталог хоста монтируют в
`/etc/3proxy` `:ro`. `cmd="3proxy /etc/3proxy/3proxyfile.live"`.
Сертификаты: mount каталога домена Caddy в `/certs` `:ro`. Имена файлов
сертификата как у Glider, без копирования его каталога конфига.

База — `src/containers/3proxyfile.live` (пароли только на устройстве):

```text
nserver 1.1.1.1
nscache 65536
timeouts 1 5 30 60 180 1800 15 60
maxconn 200

log
logformat "L%d-%m-%Y %H:%M:%S %N.%p %E %U %C:%c %R:%r %O %I %h %T"
monitor /etc/3proxy/3proxyfile.live

users cursor:CL:REPLACE_LOCALLY browser:CL:REPLACE_LOCALLY

auth strong
authcache user 60

deny * * 127.0.0.0/8,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,169.254.0.0/16
deny * * * 80
allow cursor,browser * * 443
deny *

ssl_server_cert /certs/proxy.usetheforce.io.crt
ssl_server_key /certs/proxy.usetheforce.io.key
ssl_serv
proxy -p8443 -n
```

`ssl_mitm` нет. Админский listener и второй `proxy` на 80 нет.
ACL в файле дополнительно режет RFC1918 и TCP/80; filter
`chain-3proxy-guard` это не заменяет. `REPLACE_LOCALLY` оператор
подставляет на CHR, не в spec.

Сертификат: тот же каталог ACME Caddy для `proxy.usetheforce.io`.
Не весь `caddy_data`. После продления 3proxy может потребовать
рестарт: автоматизацию в это изменение не кладём.

Память: `memory-high=64MiB`, `memory-max=128MiB` (как Glider; 3proxy
в публичных замерах idle 2–23 MiB). DNS контейнера: `1.1.1.1`.
`start-on-boot=yes` только после успешных проб и переключения SNI.

UID: на старте тот же риск, что у Glider (`permission denied` на
ключах Caddy при uid образа). Если чтение ключа не удаётся —
`user=0:0`, не отключение проверки файлов.

### Сеть

```text
veth-3proxy  172.17.0.8/28  gw 172.17.0.1
bridge port  docker-infrastructure-br
```

Отдельную подсеть и новый bridge не создаём: это уже отвергнуто для
Glider в пользу общего моста. IPv6 на veth не включать.

Mangle prerouting: два правила `mark-routing` в `main` с
`passthrough=no` по источнику и назначению `alist-fw-3proxy`, сразу
перед первым существующим prerouting `mark-routing`, не в начало всей
mangle. Иначе destination-based VPN mark уведёт CONNECT в туннель.

NAT: отдельный masquerade для `.8` не нужен, пока жив
`masq docker` на `172.17.0.0/28`. Dst-nat на 8443 не добавлять:
вход только от HAProxy в L3.

### Firewall

Имена:

- список хоста контейнера: `alist-fw-3proxy` (`172.17.0.8`);
- список HAProxy: `alist-fw-haproxy` (`192.168.97.4`) — чтобы не писать
  адрес в правиле буквально;
- список резолвера: `alist-fw-3proxy-dns` (`1.1.1.1`);
- назначения «нельзя»: существующий `glider-denied`.

Цепочка `chain-3proxy-guard`. Блок непрерывен и стоит **перед**
`CADDY INP` / `CADDY FWD`, не в конце filter. `add` только с
`place-before`. Чужой jump и его тело не разрезать (в том числе пару
jump Glider).

Порядок блока:

1. jump `forward`, источник `alist-fw-3proxy` → `chain-3proxy-guard`;
2. jump `forward`, назначение `alist-fw-3proxy` → `chain-3proxy-guard`;
3. jump `input`, источник `alist-fw-3proxy` → `chain-3proxy-guard`;
4. тело цепочки;
5. `return` последним правилом цепочки.

> **Важно!** Три jump подряд и одно тело — то же согласованное
> исключение, что у `chain-drop-invalid`: входов несколько, тело одно.

Тело (только accept названного, без финального drop в цепочке):

- accept `established,related`;
- accept new TCP, источник `alist-fw-haproxy`, назначение
  `alist-fw-3proxy`, `dst-port=8443`;
- accept UDP/TCP 53 на `alist-fw-3proxy-dns` с источника
  `alist-fw-3proxy`;
- accept TCP 443 с источника `alist-fw-3proxy` и
  `dst-address-list=!glider-denied`.

Несовпавшее возвращается. Чтобы хвост не забрал поздний accept,
на apply сужают каждый такой accept матчером
`src-address-list=!alist-fw-3proxy` и при необходимости
`dst-address-list=!alist-fw-3proxy`. Уже известны из снимка 2026-12-10:

- `CADDY FWD` — исход на 443;
- `Accept New Connections` — любой new forward;
- `CADDY INP`, WINBOX `8291`, NTP `123`, WG `65114` — input со
  службами роутера.

Полный список accept сверяют по filter на apply: в design не
выдумывают правила, которых нет в снимке. Именованных CADDY/WINBOX/NTP/WG
недостаточно: `docker-infrastructure-br` входит в
`list-FW-allow-router-services-LAN`, дальше безусловные `Self fetch`
и jump в `chain-self-common-ports`. Их тоже сужают
`src-address-list=!alist-fw-3proxy`. Отдельный drop
`3proxy router services deny` не ставят. Хвост forward после `return`
доходит до `#DROP UNKNOWN (FWD)`. Хвост input доходит до
`#DROP UNKNOWN (INPUT)`, кроме `:22`/`:2223`: jump
`Jump to RFC SSH Chain` не сужают, первое new TCP может принять
`Accept remaining SSH`. Оператор 2026-12-16 оставил этот нюанс.

L2 bridge filter для 3proxy не добавляем.

### Граница Glider

Живой Glider не трогаем: не меняем контейнер `glider`, `veth-glider`,
mounts `GLIDER_VOLUMES`, `glider-guard`, L2-фильтр Glider, mangle с
comment `GLIDER`, `glider.conf` и публичный `use_backend BACK_glider`
до шага 4.3. Новые правила 3proxy вставляем рядом, не внутрь пары
jump Glider и не вместо тела `glider-guard`. Список `glider-denied`
только читаем.

```mermaid
flowchart TD
  client[Cursor_or_browser]
  haproxy[HAProxy_SNI_passthrough]
  glider[Glider_172_17_0_6]
  p3[ThreeProxy_172_17_0_8]
  wan[WAN_TCP_443]
  client -->|SNI proxy.usetheforce.io| haproxy
  haproxy -->|пока Glider| glider
  haproxy -->|после проб| p3
  glider --> wan
  p3 --> wan
```

### HAProxy

До переключения SNI: backend `BACK_3proxy` на `172.17.0.8:8443`,
без `send-proxy`. Временный тестовый вход (внутренний порт или
отдельный SNI) допустим, публичный `use_backend BACK_glider` до
проб не менять.

После 407 без пароля, CONNECT 200 с паролем, отказа внутренним
адресам и `curl -N` с Mac: заменить `use_backend` для
`proxy.usetheforce.io` на `BACK_3proxy`. Glider не удалять.

Клиенты Cursor: несколько логинов в `http.proxy`, URL без публикации
пароля в Git.

## Отвергнутые альтернативы

- Несколько listener Glider на одном `:443` — HAProxy в tcp-режиме не
  разведёт пользователей; у HTTP-слушателя Glider одна пара на listen.
- Proxium — панель и сроки, но Postgres 17, Redis 8 и в их бенчмарке
  ~409 MiB на процесс прокси; для нескольких учёток без саморегистрации
  не окупается. Новые среды без отдельной отмены запрета.
- Один Xray с HTTP+TLS inbound плюс будущий VLESS — технически возможно;
  общий процесс связывает апгрейд Cursor-прокси с экспериментами VLESS.
  Xray в этом изменении не ставим.
- Отдельный bridge / `172.18.50.0/30` — отвергнуто 2026-10-04 для Glider.
- TLS termination в HAProxy для этого SNI — ломает текущую схему
  сертификата в прокси; 3proxy сам делает `https://` proxy.
- Копия L2-правил и `glider-guard` как есть — разрыв цепочки, drop в
  конце тела, литералы адресов, обход канона «сузь accept».
- TCP/80 в allow — сознательно закрыт: HTTPS-сайты идут CONNECT на 443.

## Риски

- Свободный `.8` к apply могут занять. Проверка снимка до `veth add`;
  при занятости остановиться и выбрать другой адрес из `.9`–`.14`.
- Reload HAProxy рвёт соединения. Сначала внутренние пробы, SNI —
  отдельным шагом с подтверждением.
- Рестарт 3proxy при обновлении сертификата рвёт туннели Cursor.
  Автоматизацию не обещаем; оператор перезапускает после ACME.
- Сужение `CADDY FWD` не должно задеть Caddy: матчер исключения только
  `alist-fw-3proxy`, не весь docker `/28`.
- Потоки Chat/Agent на Windows остаются зоной Kaspersky, не 3proxy.
  Приёмка потоков — с Mac, где Cursor через Glider уже ходит.
- Хук-лаг. Оператор 2026-12-15 допустил на окно apply не применять
  локальную паузу 3 мин хука `block-remote-shell.py` к CHR (флаг
  `/tmp/mikroconf-chr-ssh-stage-bypass`). Это не исключение firewall и
  не несколько `ssh` в одной команде. После `doBackup` флаг удалить.
