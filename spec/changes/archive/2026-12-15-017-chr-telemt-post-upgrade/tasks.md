# 017-chr-telemt-post-upgrade: шаги

## 1. Планирование с проработкой

- [x] 1.1 Дописать таблицу оверлея в `design.md`, если при сверке
  `new.toml` и операторского `config.toml` всплыл ключ вне таблицы.
  Секреты в spec не копировать.
  Проверка: каждый спорный ключ есть в одной из трёх колонок таблицы.
- [x] 1.2 Перед записью nat написать в `design.md` соседей блока
  `port-rdr-docker-chain` и путь трафика 9090/8088 до и после сужения.
  Списки источника — уже существующие address-list CHR.
  Проверка: в design названы jump, правила тела, `return` и кто
  перестаёт попадать в dst-nat.
- [x] 1.3 Снять инвентарь клиентских приложений до стадии WEB:
  продукт (Desktop / нативный macOS / iOS / Android), версия, ОС.
  Сверить с полом из `design.md`. Устройства ниже пола остаются на
  FakeTLS. Секреты и имена хостов в spec не писать.
  Проверка: в design или отдельной пометке у каждого класса устройств
  есть «на полу / ниже пола / не проверено».

## 2. Реализация

- [x] 2.1 Собрать локальный слитый toml в `doc/internal/telemt-tg-ptoxy/`
  по таблице оверлея: база 3.5.17, операторские пользователи, `ee`,
  свой mask и `public_*`, PROXY с CIDR фронта, LAN metrics/API,
  loopback в API whitelist, `use_middle_proxy=false`, без `client_mss`
  и без включённого synlimit, `[web] enabled=false`.
  Проверка: в файле нет `0.0.0.0/0` в metrics, нет `client_mss`,
  `use_middle_proxy=false`, API whitelist содержит loopback. Значения
  секретов в чат и spec не выводить.
- [x] 2.2 В spec зафиксировать целевой `remote-image`
  `ghcr.io/telemt/telemt:3.5.17` и `RUST_LOG=error`.
  Проверка: строки есть в `proposal.md` / `design.md`.

## 3. Практика на устройствах

- [x] 3.1 На CHR записать слитый toml в mount `/etc/telemt` и пин
  образа `3.5.17`. Контейнер перезапустить штатно. `RUST_LOG` не
  менять. Liveness на оверлее `good`.
  Проверка: status контейнера, healthcheck-status `good`,
  `remote-image` с тегом `3.5.17`.
  Требует подтверждения: запись файлов и контейнера на CHR.
- [x] 3.2 Одной SSH-сессией сузить dst-nat 9090 и 8088 в теле
  `port-rdr-docker-chain`: `set` `dst-address-list=alist-nat-external-ip`.
  `in-interface-list` на этой цепочке RouterOS отвергает: она прыгает
  из `output`. Jump и `return` не сдвигать. Чужие правила тела не
  разрезать. Затем `/system script run doBackup`. Агент `chr.safe.rsc`
  не пишет.
  Проверка: полный print nat: блок непрерывен; 9090/8088 с
  `alist-nat-external-ip`; `in-interface-list` нет; соседи совпадают
  с design. WAN на публичный IP этих портов ещё в dst-nat — отдельная
  развилка.
  Требует подтверждения: запись `/ip firewall nat` и `doBackup` на CHR.
- [x] 3.3 Забрать снимок `git pull` или `git merge` `_autobranch`.
  Пока свежего снимка нет, приёмку не закрывать.
  Проверка: `git status` без правки `*.safe.rsc` от агента. В снимке
  пин `3.5.17`, `RUST_LOG=error`, суженные 9090/8088.
- [x] 3.4 Restore FakeTLS: операторская `ee`-ссылка, свой mask,
  PROXY с фронта. Пока клиент не поднимает сессию, ME не включать.
  На CHR в `proxy_protocol_trusted_cidrs` добавлен шлюз docker
  `172.17.0.1/32` рядом с HAProxy `192.168.97.4/32` (пир PROXY внутри
  контейнера). Оператор подтвердил: сессия жива.
  Проверка: живой клиент в сессии Telegram.
  Требует подтверждения: диагностика и чтение на CHR.
- [x] 3.5 Опыт MSS: снять mode HAProxy (stream и PROXY). Clamp MSS
  при необходимости на frontend HAProxy или mangle WAN, не
  `client_mss` в telemt. Synlimit в контейнере не включать.
  Живой HAProxy: `FRONT_tls`/`BACK_telemt` — `mode tcp`,
  `send-proxy-v2`, без `tcp-mss`. Mangle MSS только L2TP. FakeTLS
  жив — clamp на фронте и WAN не писали.
  Проверка: запись в design, что за hop режет сегменты; клиентский
  FakeTLS после опыта жив.
  Требует подтверждения: чтение HAProxy/CHR и возможная запись MSS
  на фронте.
- [x] 3.6 ME включать только если шаг 3.4 показал отказ Direct.
  Иначе оставить `use_middle_proxy=false`.
  Direct после 3.4 жив — запись ME не нужна.
  Проверка: в действующем toml значение совпадает с решением после
  restore.
  Требует подтверждения: запись toml на CHR, если ME включают.

## 4. WEB (конечная стадия, после согласования края)

- [x] 4.1 Стадия WEB после края: SNI-split FakeTLS+WEB в `design.md`,
  затем `[web] enabled=true` при живом `tls`. iOS —
  `web.carrier = "https"`, `carriers` не включать. FakeTLS не снимать.
  Android без проверки остаётся на `ee`.
  Край записан и контейнеры перезапущены (telemt healthy, doBackup
  ok). 2026-12-14: `send-proxy-v2` снят только с WEB-backend
  HAProxy; на WEB-хосте снят `Alt-Svc`. Мост: валидный `bridge=`
  давал local `404`/`no-store` (10B) при верном HMAC — telemt видел
  peer `172.17.0.1` из-за `masq docker` (srcnat `172.17.0.0/28`), а
  `web_trusted_proxy_cidrs` держал только `172.17.0.4/32`. В trusted
  добавлен `172.17.0.1/32`, restart telemt. Проба bridge: HTTP 200,
  HTML. Оператор подтвердил: iPhone `tg://webproxy` подключился;
  FakeTLS/`ee` жив.
  Проверка: край в design; клиент `ee` жив; клиент WEB поднимает
  сессию; в toml trusted содержит фактический peer Caddy→`:18080`.
  Требует подтверждения: согласие на стадию WEB и выбор края.
- [x] 4.2 Схема B (инфра): `CADDY_WEB_PORT=2443`, `go` только там,
  filter `2443`, NAT preserve `172.17.0.0/28` (HAP→docker без SNAT).
  `send-proxy` на WEB→Caddy не включать: TLS EOF на Caddy 2.11.3.
  Проба 2026-12-15: go/apex 200, тела равны 33195 B; FakeTLS жив.
  Реальный client IP — отдельно (C или смена Caddy).
  Проверка: design §B; curl go=apex; без send-proxy на BACK_caddy_web.
- [x] 4.3 Вариант A: HAP L7 только для SNI `go` (TLS + loop
  `send-proxy-v2`/`accept-proxy` + один XFF → telemt `:9443`);
  stream FakeTLS/Caddy/glider без изменений; не stop `caddy`/`glider`.
  Trusted WEB: `192.168.97.4/32` + `/28`. Откат: bak `haproxy.cfg` +
  restart HAP.
  Проверка 2026-12-15: go TLS OK; HAP `%[src]` после PROXY = egress
  клиента (не HAP/`127.0.0.1`); caddy+glider+telemt running; www TLS
  жив. Decoy `/` по-прежнему Caddy upstream.

## 5. Локальная проверка spec и снимок конфигов

- [x] 5.1 `git diff --check` по файлам изменения. Запустить
  `./tools/check-repository.sh`.
  Проверка: обе команды без замечаний к
  `spec/changes/017-chr-telemt-post-upgrade/`.
- [x] 5.2 Снимок живых конфигов края в `src/containers/` (часть
  задачи и приёмки, не Git): `haproxyfile.live`, `telemtfile.live`,
  `caddyfile.live`, `gliderfile.live`; смежные —
  `telemt-webuifile.live`, `hermesfile.live`, `gitwatchenvs.live`
  (у gitwatch нет app-конфига). `README.md` в каталоге описывает
  имена и маркеры. Секреты/PEM с ключом не коммитить.
  Проверка 2026-12-15: файлы на месте; HAP/telemt маркеры варианта A;
  `./tools/check-repository.sh` OK.

## 6. Наблюдение WEB и хвост приёмки

- [x] 6.1 Пакет наблюдения WEB (часть приёмки): `web-observation.md` —
  ST-01…ST-10, Score на интервале, тюнинг; `design.md` — M/S + ссылка;
  evidence. Upstream `WEB_PROXY` + `PROXY_PING` 3.5.17.
  Проверка: файл `web-observation.md` с тремя разделами; ссылка из
  design/proposal.
- [x] 6.2 Хвост отладки: `RUST_LOG=error`; `[web.debug] enabled=false`;
  снять временный CHR SSH stage-bypass из hooks; restart только
  `telemt` при смене env. Не stop `caddy`/`glider`.
  Проверка: envs `RUST_LOG=error`; toml debug false; hooks без
  `MIKROCONF_CHR_SSH_STAGE_BYPASS`; telemt healthy.
  Требует подтверждения: запись env/контейнера и hooks.
- [x] 6.3 Измеримые пробы M3–M6/M9 после 6.2; обновить снимок
  `src/containers/` при изменении toml/HAP. Субъективные S1–S5 —
  оператор (см. критерии proposal).
  Проверка: evidence + маркеры; оператор отмечает S*.
- [x] 6.4 `doBackup` на CHR → дождаться gitwatch → `git pull`/`merge`
  `_autobranch`. Агент `*.safe.rsc` не пишет.
  Проверка: свежий снимок в worktree; `RUST_LOG=error` в envs снимка.
  Требует подтверждения: `doBackup` на CHR.
- [x] 6.5 Canary WEB: ST-01/10; Score ≥2 ч (≥85); оператор S1–S4
  (Desktop S2; LTE iPhone); S5 не блокер без «можно рестарт telemt».
  Долговременный loop decoy продолжает работать.
  Проверка: evidence score/observation; loop PID жив.
- [x] 6.6 После команды стоп-телеметрии: остановить loop; снять
  bypass-флаг хук-лага; `/sdd-verify` → при pass `/sdd-archive`.
  Проверка 2026-12-15: loop off; флага нет; verified → archive.
