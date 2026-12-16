# Живые конфиги контейнеров CHR

Каталог `src/containers/` — рабочая зона оператора и агента. Сюда
снимают действующие файлы сервисов с устройства для сверки и приёмки.
Содержимое, кроме этого README, игнорируется Git: в файлах бывают
секреты.

## Принцип имён

1. App-конфиг сервиса на диске называется `<service>file.live`
   (например `caddyfile.live`, `haproxyfile.live`, `gliderfile.live`,
   `telemtfile.live`). Панель telemt — исключение: файл `panel.live`.
2. Basename локального снимка в `src/containers/` и файла на хосте CHR
   совпадают один в один. Второго «канонического» имени на хосте нет
   (`Caddyfile`, `haproxy.cfg`, `config.toml` как единственный источник
   истины не оставляют).
3. Исключения:
   - `gitwatchenvs.live` — у gitwatch нет app-файла; снимок сверки с
     `GITWATCH_ENVS`;
   - `caddy-ca.crt.live` — публичный CA при необходимости сверки, не
     app-конфиг контейнера;
   - приватные ключи и PEM с ключом сюда не класть без явной нужды.
4. Контейнер Hermes упразднён: `hermesfile.live` может лежать на диске,
   но в приёмку края не входит.

## Принцип маппинга CHR → контейнер

Один файл на хосте CHR с basename `*.live` доходит до процесса так:

1. Предпочтительно: каталог хоста монтируют в каталог конфига внутри
   контейнера, а `cmd`/`entrypoint` указывает на тот же basename
   (например хост `…/caddy_setup/caddyfile.live` → mount →
   `/etc/caddy/caddyfile.live` и `--config` на этот путь).
2. Если бинарь жёстко ждёт фиксированное внутреннее имя, допустим
   **file-mount**: `src` на хосте — `*.live`, `dst` — путь, который
   ждёт процесс. Для панели telemt внутренний путь совпадает с
   basename: `/etc/telemt-panel/panel.live`.
3. Значения, которые нельзя или не нужно держать в файле (FQDN, ACME
   email, SNI-хосты), задают через `…_ENVS` на CHR; в локальном снимке
   Caddy/HAP — плейсхолдеры `{$VAR}` / `${VAR}`.

Актуальная карта путей — ниже. Меняя mount или `cmd`, обновляй и карту,
и снимок `src/config/*.safe.rsc` после `doBackup`.

## Карта путей

| Локальный файл | Хост на CHR | В контейнере / cmd |
|---|---|---|
| `caddyfile.live` | `/docker/runs/caddy/caddy_setup/caddyfile.live` | `--config /etc/caddy/caddyfile.live` (dir mount → `/etc/caddy`) |
| `haproxyfile.live` | `/docker/runs/haproxy/haproxyfile.live` | `-f /usr/local/etc/haproxy/haproxyfile.live` |
| `gliderfile.live` | `/docker/runs/Glider/gliderfile.live` | `-config=/etc/glider/gliderfile.live` |
| `3proxyfile.live` | `/docker/runs/3proxy/3proxyfile.live` | `cmd="3proxy /etc/3proxy/3proxyfile.live"` (dir mount → `/etc/3proxy`) |
| `telemtfile.live` | `/docker/runs/telemt/telemtfile.live` | `cmd` и healthcheck: `/etc/telemt/telemtfile.live` |
| `panel.live` | `/docker/runs/telemt-webui/panel.live` | file-mount → `/etc/telemt-panel/panel.live`; `cmd="--config /etc/telemt-panel/panel.live"` |
| `hermesfile.live` | `/docker/runs/hermes1/hermesfile.live` | вне приёмки (Hermes упразднён) |
| `gitwatchenvs.live` | нет app-файла | сверка с `/container/envs` list=`GITWATCH_ENVS` |

Дополнительно при сверке CA: `caddy-ca.crt.live`.

## Env Caddy / HAP (плейсхолдеры в конфигах)

Помимо портов и `DOMAIN` / `INTERNAL_DOMAIN` / `HA_LOG_LEVEL`:

- `CADDY_ENVS`: `ACME_EMAIL`, порты, `DOMAIN`, `INTERNAL_DOMAIN`;
- `HAPROXY_ENVS`: `HA_LOG_LEVEL`;
- `CHR_SNI_ENVS` (Caddy и HAP): `CHR_WEB_HOST`, `CHR_PROXY_HOST`,
  `CHR_WWW_HOST`, `CHR_PANEL_HOST`, `CHR_RELAY_HOST`.

PEM для HAP L7 WEB: `…/haproxy/certs/<CHR_WEB_HOST>.pem` (имя = значение
env).

## Снимок для приёмки края (вариант A)

Обязательные файлы:

| Файл | Назначение |
|---|---|
| `haproxyfile.live` | HAP SNI / L7 WEB |
| `telemtfile.live` | telemt toml |
| `caddyfile.live` | Caddy |
| `gliderfile.live` | Glider |

Смежные:

| Файл | Назначение |
|---|---|
| `panel.live` | панель telemt |
| `hermesfile.live` | Hermes (вне приёмки) |
| `gitwatchenvs.live` | env gitwatch |

Маркеры варианта A в снимке (без вывода секретов): в HAP —
`BACK_go_l4loop`, `accept-proxy`, `BACK_telemt_web`; в telemt —
`web_client_ip_source = "x_forwarded_for"`, peer HAP в
`web_trusted_proxy_cidrs`. Backend SNI proxy в 019 остаётся Glider
(переключение на 3proxy — изменение 018).

## Сверка локального с CHR

После выката или правки на устройстве содержимое локального `*.live`
считают актуальным только после явной сверки (SFTP get + checksum) или
повторной заливки в одну сторону. Правки только на CHR без обратного
снимка в `src/containers/` — расхождение.
