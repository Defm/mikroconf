# chr-telemt

Операторский telemt на CHR: пин образа 3.5.17, оверлей toml поверх
дефолта, сужение публикации metrics/web-ui, FakeTLS и WEB синхронно,
снимок края и приёмка WEB-режима.

## Requirements

### Requirement: Образ telemt на CHR с пином тега

Контейнер `telemt` на CHR использует образ
`ghcr.io/telemt/telemt:3.5.17`. Тег `latest` не является целевым.
Переменная `RUST_LOG` в `TELEMT_ENVS` равна `error`.

#### Scenario: Пин после записи

- WHEN смотрят контейнер `telemt` в снимке CHR
- THEN `remote-image` содержит тег `3.5.17`
- AND тега `latest` у этого контейнера нет
- AND `RUST_LOG` в `TELEMT_ENVS` равен `error`

### Requirement: Оверлей toml поверх дефолта 3.5.17

Действующий конфиг telemt — дефолт 3.5.17 плюс операторский оверлей:
режим `ee`/`tls`, свои пользователи, `public_host` и `public_port`,
свой mask на локальный Caddy `:1443`, `use_middle_proxy=false`,
`proxy_protocol=true` с trusted CIDR только фронта HAProxy.
До стадии WEB `[web] enabled=false`; на стадии WEB — `true` при
живом `tls`. `client_mss` нет. Synlimit выключен.
В metrics whitelist нет `0.0.0.0/0`. В API whitelist есть loopback
и сети панели/LAN, с которых ходят к API.

Секреты в Git и в spec не хранятся.

#### Scenario: Liveness на оверлее

- WHEN контейнер telemt работает с оверлеем
- THEN healthcheck `--mode liveness` даёт статус `good`
- AND API whitelist содержит loopback

#### Scenario: Middle proxy выключен до отказа Direct

- WHEN restore FakeTLS ещё не показал отказ Direct
- THEN `use_middle_proxy=false`

#### Scenario: WAN не скрейпит metrics

- WHEN смотрят `[server] metrics_whitelist` действующего toml
- THEN в списке нет `0.0.0.0/0`

### Requirement: Публикация 9090 и 8088 только из LAN/VPN/docker

Dst-nat портов metrics и web-ui telemt остаётся в теле цепочки
`port-rdr-docker-chain` на CHR. Новая nat-цепочка под эти порты не
создаётся. Назначение — `dst-address-list=alist-nat-external-ip`.
`in-interface-list` на этой цепочке RouterOS отвергает (jump из
`output`); на правилах 9090/8088 его нет. `src-address-list` на этих
правилах нет. East-west контейнер↔контейнер этот dst-nat не
использует. Блок jump → тело → `return` непрерывен. Правка двух
правил — `set`, не `add` копий. Чужие правила тела не разрезаны.
Приёмка — снимок после `doBackup`.

Правка соблюдает практики anna 006 и 010–015, где применимо: jump
CHR не сужаем (WAN `:443` HAProxy); второго jump с
`list-l2tp-tunnels` нет; гостя на CHR нет.

#### Scenario: Тело цепочки целое

- WHEN смотрят полный список nat CHR
- THEN dst-nat 9090 и 8088 стоят в `port-rdr-docker-chain`
- AND сразу после jump тела идёт непрерывный блок до `return`
- AND отдельной цепочки под telemt нет

#### Scenario: Назначение 9090/8088 сужено списком

- WHEN смотрят dst-nat 9090 и 8088 в теле `port-rdr-docker-chain`
- THEN у правил стоит `dst-address-list=alist-nat-external-ip`
- AND `in-interface-list` на этих правилах нет (цепочка прыгает из
  `output`; RouterOS отвергает такой set)
- AND WAN на публичный IP этих портов по-прежнему может совпадать с
  dst-nat — отдельная развилка, не цель сужения списка

### Requirement: FakeTLS и WEB работают синхронно

WEB — вторая схема, не замена FakeTLS. На стадии WEB оба транспорта
живы: `tls`/`ee` и `[web] enabled=true` на одном `:443` через
SNI-split. Секреты WEB — `plain` или `dd`, не `ee`. В парке есть iOS,
поэтому серверный `web.carrier` равен `https`, массив `carriers` не
включают. Кто ниже пола или не проверен остаётся на FakeTLS. Неполный
инвентарь Android не блокирует включение WEB и не снимает FakeTLS.

`web_trusted_proxy_cidrs` на WEB-listener содержит адреса, с которых
telemt **реально** принимает TCP от TLS-терминатора (Caddy), а не
только DNS/inventory IP контейнера. На CHR при `masq docker` на
`172.17.0.0/28` peer Caddy→telemt часто `172.17.0.1` (шлюз бриджа);
его включают рядом с `172.17.0.4/32`. Смена trust policy listener
требует restart telemt.

Пол (декабрь 2026): Telegram Desktop 7.1.2+ (Windows — не ниже 7.1.2),
Telegram для iOS 13.0+ (ОС iOS/iPadOS 15+), Telegram для Android
12.10.4+ с актуальным System WebView. Нативный Telegram for macOS
считается на полу, если в настройках виден тип WEB. Telegram X и
web.telegram.org WEB не умеют.

Край варианта A (HAP L7 для SNI WEB-хоста): loop `send-proxy-v2` /
`accept-proxy`, один `X-Forwarded-For` с `%[src]`, telemt
`web_client_ip_source = "x_forwarded_for"`, trusted с пиром HAP.
Из агента не stop `caddy`/`glider`.

#### Scenario: Шлюз версии

- WHEN оператор включает `[web] enabled=true`
- THEN FakeTLS с публичного 443 не снят
- AND `tls` остаётся включён
- AND устройства ниже пола или без проверки WEB остаются на `ee`

#### Scenario: Обе схемы после restore

- WHEN стадия WEB ещё не начата
- THEN `[web] enabled=false`
- AND FakeTLS — единственный клиентский транспорт
- AND это не отменяет согласование включить WEB позже рядом с FakeTLS

#### Scenario: iOS и carrier

- WHEN среди клиентов есть Telegram для iOS
- THEN `web.carrier = "https"`
- AND `https-lanes` не является единственным carrier

#### Scenario: Trusted peer WEB после docker masq

- WHEN Caddy шлёт plain HTTP на telemt WEB-listener, а srcnat
  `masq docker` переписывает источник на шлюз бриджа
- THEN `web_trusted_proxy_cidrs` содержит этот видимый peer
- AND валидный `GET /?bridge=…` получает HTML bridge, а не local
  `404` с `Cache-Control: no-store` и телом `not found`

### Requirement: Имена app-конфигов контейнеров совпадают с `*.live`

App-конфиг сервиса на диске именуют `<service>file.live`. Basename
локального снимка в `src/containers/` и файла на хосте CHR совпадают;
второго канонического имени на хосте нет. На CHR это касается caddy,
haproxy, glider, telemt и telemt-webui (`caddyfile.live`,
`haproxyfile.live`, `gliderfile.live`, `telemtfile.live`,
`telemt-webuifile.live`).

Маппинг хост → контейнер: предпочтительно dir-mount каталога конфига
и `cmd`/`entrypoint` на тот же basename внутри mount; если бинарь
ждёт фиксированное внутреннее имя — file-mount `src=…/*.live` →
`dst=/ожидаемый/путь`, при этом на хосте файл остаётся `*.live`.
Плейсхолдеры Caddy/HAP закрывают через `CADDY_ENVS` / `HAPROXY_ENVS`.
Контейнер Hermes упразднён: `hermesfile.live` и живой hermes в
приёмку не входят. Сервис без app-файла (gitwatch) фиксируют только
env-снимком. Карта путей — в `src/containers/README.md`.

#### Scenario: Basename на хосте после выката

- WHEN смотрят mounts и `cmd` контейнеров caddy, haproxy, glider,
  telemt и telemt-webui в снимке CHR
- THEN для каждого из этих app-конфигов на хосте есть файл с
  basename `*.live`
- AND контейнер читает его через dir-mount+`cmd` на тот же basename
  либо через file-mount на фиксированный внутренний путь
- AND README `src/containers/` согласован с этими путями
- AND отсутствие контейнера hermes не нарушает требование

#### Scenario: Env под плейсхолдеры Caddy и HAP

- WHEN на CHR заданы `CADDY_ENVS` и `HAPROXY_ENVS` для плейсхолдеров
  локальных `caddyfile.live` / `haproxyfile.live`
- THEN в списках есть `ACME_EMAIL`, `WEB_HOST`, `PROXY_HOST` и хосты
  SNI HAP (`WWW_HOST`, `WEBUI_HOST`, `HERMES_HOST`, `RELAY_HOST`)
- AND контейнеры caddy и haproxy в состоянии running без ошибки
  разбора конфига

### Requirement: Снимок конфигов края для приёмки

После стадии WEB оператор держит локальный снимок действующих
конфигов края в `src/containers/` (вне Git, кроме `README.md`):
минимум HAProxy, telemt, Caddy, glider как `*file.live`. Имена
локальных снимков совпадают с basename файлов на CHR (см. требование
«Имена app-конфигов контейнеров совпадают с `*.live`»). Вариант A
(HAP L7 для SNI WEB-хоста): в снимке HAP есть loop `send-proxy-v2` /
`accept-proxy` и backend telemt WEB; в telemt —
`web_client_ip_source = "x_forwarded_for"` и trusted с пиром HAP.
Сервис без app-конфига (gitwatch) фиксируют env-снимком, не
выдуманным файлом приложения. Секреты в Git и в чат не копируют.

#### Scenario: Локальный снимок края

- WHEN закрывают приёмку стадии WEB / варианта A
- THEN в `src/containers/` есть актуальные `haproxyfile.live`,
  `telemtfile.live`, `caddyfile.live`, `gliderfile.live`
- AND маркеры варианта A в HAP и telemt снимках совпадают с
  действующим краем
- AND basename каждого из этих файлов совпадает с файлом на CHR

### Requirement: Наблюдение и приёмка WEB-режима

Приёмка WEB включает измеримые пробы (TLS, XFF/client IP после
доверенного peer, decoy vs private not-found, liveness, `RUST_LOG`,
снимок конфигов) и субъективные наблюдения оператора (сессия
`tg://webproxy`, медиа/reconnect, параллельный FakeTLS, UX). Критерии
и сценарии фиксируются в design изменения. Рекомендации применения:
`web.carrier=https` при iOS без `carriers`; один XFF; trusted только
непосредственные peers; весь vhost в telemt; decoy как anti-probe;
`/web-status` и захват debug — точечно, в штате debug выключен;
метрики `telemt_web_*` и `/v1/runtime/web/status` — с LAN whitelist.

#### Scenario: Измеримая приёмка края

- WHEN выполняют сценарии M-проб из design
- THEN публичный TLS WEB-хоста жив
- AND client IP в XFF после фронта — адрес клиента, не loopback/HAP
- AND decoy/bridge не дают private `no-store` 404 при верном trust

#### Scenario: Субъективная приёмка клиента

- WHEN оператор держит WEB-сессию на целевом клиенте ≥5 минут
- THEN чат или медиа проходят без обрыва, неприемлемого для оператора
- AND параллельный FakeTLS `ee` остаётся живым
