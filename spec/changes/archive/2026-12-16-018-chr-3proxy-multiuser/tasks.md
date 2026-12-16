# 018-chr-3proxy-multiuser: задачи

## 1. Конфиг и образ

- [x] 1.1 Локально описать каркас `3proxyfile.live` без паролей: `auth strong`,
  несколько `users`, `ssl_serv`, `proxy -p8443`, без `ssl_mitm` и без
  админского listener в интернет. Пути сертификата совпадают с mount.
  Проверка: текст каркаса в `design.md` или в комментарии шага; секретов
  нет.

- [x] 1.2 Зафиксировать образ `3proxy/3proxy:1.0.5`, не `latest`. Digest
  после первого успешного pull дописать в `design.md`.
  Проверка: в spec нет тега `latest` для этого контейнера.

## 1a. Канал SSH

- [x] 1a.1 На окно apply 018 включить локальный обход хук-лага CHR:
  файл `/tmp/mikroconf-chr-ssh-stage-bypass`. Хуки не расширять, если
  `block-remote-shell.py` уже читает этот флаг. Стадию на CHR не
  снимать. В одной команде — одна сессия `ssh`.
  Проверка: флаг на месте; код хука без новой дыры под несколько SSH.
  Требует подтверждения: дано 2026-12-15 в этом чате.

## 2. Сеть и контейнер

- [x] 2.1 По снимку подтвердить, что `172.17.0.8` свободен. Создать
  `veth-3proxy` `172.17.0.8/28` gateway `172.17.0.1`, порт на
  `docker-infrastructure-br`, IPv6 не включать. Списки `alist-fw-3proxy`,
  `alist-fw-haproxy`, `alist-fw-3proxy-dns`.
  Проверка: снимок после `doBackup`: адрес, bridge port, три списка.
  Требует подтверждения: запись на CHR.

- [x] 2.2 Mounts: каталог конфига 3proxy и каталог сертификата только
  этого домена, оба `:ro`. Контейнер `name=3proxy`,
  `remote-image=3proxy/3proxy:1.0.5`, `dns=1.1.1.1`,
  `memory-high=64MiB`, `memory-max=128MiB`, `start-on-boot=no` до
  переключения SNI. Старт после чтения ключа; при `permission denied` —
  `user=0:0`.
  Проверка: снимок mounts и `/container/print`; лог без секретов.
  Требует подтверждения: запись контейнера и файлов на CHR.

## 3. Firewall и маршрутизация

- [x] 3.1 Вставить непрерывный блок `chain-3proxy-guard` перед
  `CADDY INP` / `CADDY FWD`: три jump, тело из design, `return`.
  `place-before`, чужие цепочки не разрезать. Пару jump Glider не
  разрывать. L2-правил 3proxy не добавлять.
  Проверка: полный filter: jump, тело и `return` подряд; соседи до и
  после блока названы.
  Требует подтверждения: запись filter на CHR.

- [x] 3.2 Сузить поздние accept, которые иначе заберут хвост 3proxy
  (`CADDY FWD`, `Accept New Connections`, `CADDY INP`, WINBOX, NTP, WG
  и прочие, найденные по полному списку). Матчер исключения —
  `alist-fw-3proxy`. Финальные drop не дублировать в теле цепочки.
  Проверка: полный filter; путь пакета 3proxy→`glider-denied`,
  3proxy→TCP/80, 3proxy→input роутера (не `:22`/`:2223`) доходит до
  финального drop. Jump SSH не сужают.
  Требует подтверждения: запись filter на CHR.
  Факт: CADDY/WINBOX/NTP/WG, `Self fetch`, jump LAN-сервисов и jump
  `chain-self-common-ports` сужены `!alist-fw-3proxy`. Отдельного drop
  `3proxy router services deny` нет. Хвост input доходит до
  `#DROP UNKNOWN (INPUT)`, кроме `:22`/`:2223` в
  `chain-ssh-staged-control`. Оператор 2026-12-16 принял этот нюанс.

- [x] 3.3 Два mangle prerouting `mark-routing` `main` `passthrough=no`
  по источнику и назначению `alist-fw-3proxy`, сразу перед первым
  существующим prerouting `mark-routing`.
  Проверка: порядок mangle в снимке; счётчики после проб.
  Требует подтверждения: запись mangle на CHR.

## 4. HAProxy и приёмка трафика

- [x] 4.1 Добавить backend на `172.17.0.8:8443` без `send-proxy`.
  Публичный `use_backend` для `proxy.usetheforce.io` пока оставить на
  Glider.
  Проверка: `haproxy -c` в контейнере; фрагмент конфига.
  Требует подтверждения: запись HAProxy на CHR.
  Факт: backend `BACK_3proxy`, `server 3proxy.chr.home:8443` без
  `send-proxy`; публичный SNI уже на 3proxy (шаг 4.3 сделан раньше 4.2).

- [x] 4.2 До переключения SNI: 407 без пароля, отказ неверному паролю,
  CONNECT 200 с верным, отказ на внутренние адреса из `glider-denied`
  и на TCP/80. Пароль в чат и Git не писать.
  Проверка: `curl` с Mac, без `--insecure` / `--proxy-insecure`.
  Требует подтверждения: живые запросы.
  Факт: 407 без пароля и с неверным; example.com — HTML 200; RFC1918 —
  CONNECT 403 ACL; `curl -N` stream/3 — три чанка без буфера.

- [x] 4.3 Переключить SNI `proxy.usetheforce.io` на 3proxy. Повторить
  auth и `curl -N` на потоковый URL с Mac. `start-on-boot=yes` только
  после этого. Glider не удалять.
  Проверка: диагности Cursor/curl с Mac; контейнеры в снимке.
  Требует подтверждения: запись HAProxy и контейнера.
  Факт: `use_backend BACK_3proxy`; контейнер `start-on-boot=yes`;
  Glider в снимке на месте.

## 5. Логи

- [x] 5.1 Правило `/system logging` action `VictoriaRemoteSyslog`,
  prefix `3proxy`, regex `^.*3proxy.*$`, topics `container`.
  Проверка: снимок logging; prefix `glider` на месте.
  Требует подтверждения: запись logging на CHR.

## 6. Снимок

- [x] 6.1 После записей на CHR — `/system script run doBackup`, дождаться
  снимка в `_autobranch`, забрать `git pull` или `git merge`, сверить
  `chr.safe.rsc` с критериями. Агент файл снимка сам не пишет.
  Проверка: diff снимка и критериев; `git diff --check` по `spec/`.
  Требует подтверждения: `doBackup` на CHR.

- [x] 6.2 Снять `/tmp/mikroconf-chr-ssh-stage-bypass`. Не оставлять
  обход хук-лага после приёмки записи.
  Проверка: файла флага нет.
