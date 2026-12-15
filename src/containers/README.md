# Живые конфиги контейнеров CHR

Каталог `src/containers/` — рабочая зона оператора и агента. Сюда
снимают действующие файлы сервисов с устройства для сверки и приёмки.
Содержимое, кроме этого README, игнорируется Git: в файлах бывают
секреты.

## Именование

- `<service>file.live` — основной конфиг сервиса;
- `gitwatchenvs.live` — у gitwatch нет конфиг-файла, только env
  (`GITWATCH_ENVS` на CHR);
- `caddy-ca.crt.live` — публичный CA Caddy при необходимости сверки;
- приватные ключи и PEM с ключом сюда не класть без явной нужды.

## Снимок для приёмки 017 (край WEB / вариант A)

Обязательные файлы после стадии WEB:

| Файл | Источник на CHR |
|---|---|
| `haproxyfile.live` | `/docker/runs/haproxy/haproxy.cfg` |
| `telemtfile.live` | `/docker/runs/telemt/config.toml` |
| `caddyfile.live` | `/docker/runs/caddy/caddy_setup/Caddyfile` |
| `gliderfile.live` | `/docker/runs/Glider/glider.conf` |

Смежные (полный контур контейнеров, не секрет спецификации):

| Файл | Источник |
|---|---|
| `telemt-webuifile.live` | `/docker/runs/telemt-webui/webui.toml` |
| `hermesfile.live` | `/docker/runs/hermes1/config.yaml` |
| `gitwatchenvs.live` | `/container/envs` list=`GITWATCH_ENVS` |

Маркеры варианта A в снимке (без вывода секретов): в HAP —
`BACK_go_l4loop`, `accept-proxy`, `BACK_telemt_web`; в telemt —
`web_client_ip_source = "x_forwarded_for"`, peer HAP в
`web_trusted_proxy_cidrs`.
