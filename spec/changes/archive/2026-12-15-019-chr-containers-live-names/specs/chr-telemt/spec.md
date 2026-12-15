# chr-telemt: дельта

## ADDED Requirements

### Requirement: Имена app-конфигов контейнеров совпадают с `*.live`

На CHR файлы app-конфигов caddy, haproxy, glider, telemt и
telemt-webui на хосте используют те же basename, что локальные
снимки в `src/containers/` (`caddyfile.live`, `haproxyfile.live`,
`gliderfile.live`, `telemtfile.live`, `telemt-webuifile.live`).
Mounts и `cmd`/аргументы конфига контейнера указывают на эти имена
либо делают file-mount с хостовым `*.live` на внутренний путь бинаря.
Контейнер Hermes упразднён: наличие `hermesfile.live` и живого
контейнера hermes не требуется. Сервис без app-файла (gitwatch)
по-прежнему фиксируют только через env-снимок. Каталог
`src/containers/README.md` описывает актуальную карту путей.

#### Scenario: Basename на хосте после выката

- WHEN смотрят mounts и `cmd` контейнеров caddy, haproxy, glider,
  telemt и telemt-webui в снимке CHR
- THEN для каждого из этих app-конфигов на хосте есть файл с
  basename `*.live`
- AND контейнер читает этот файл через `cmd` или file-mount
- AND README `src/containers/` согласован с этими путями
- AND отсутствие контейнера hermes не нарушает требование

#### Scenario: Env под плейсхолдеры Caddy и HAP

- WHEN на CHR заданы `CADDY_ENVS` и `HAPROXY_ENVS` для плейсхолдеров
  локальных `caddyfile.live` / `haproxyfile.live`
- THEN в списках есть `ACME_EMAIL`, `WEB_HOST`, `PROXY_HOST` и хосты
  SNI HAP (`WWW_HOST`, `WEBUI_HOST`, `HERMES_HOST`, `RELAY_HOST`)
- AND контейнеры caddy и haproxy в состоянии running без ошибки
  разбора конфига

## MODIFIED Requirements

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
