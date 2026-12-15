# 019-chr-containers-live-names: проектное решение

## Контекст

Сейчас на CHR:

| Контейнер | Хост (типично) | Как читает |
|---|---|---|
| caddy | `/docker/runs/caddy/caddy_setup/Caddyfile` | mount dir → `/etc/caddy`, дефолт `Caddyfile` |
| haproxy | `/docker/runs/haproxy/haproxy.cfg` | mount dir → `/usr/local/etc/haproxy` |
| glider | `/docker/runs/Glider/glider.conf` | `cmd="-config=/etc/glider/glider.conf"` |
| telemt | `/docker/runs/telemt/config.toml` | `cmd` + healthcheck на тот же путь |
| telemt-webui | `/docker/runs/telemt-webui/webui.toml` | file-mount → `/etc/telemt-panel/config.toml` |
| hermes | упразднён | вне приёмки 019 |
| gitwatch | нет app-файла | только `GITWATCH_ENVS` |

Локально уже есть одноимённые `*.live`. Caddy/HAP локально с
плейсхолдерами; telemt/glider/hermes/webui — as-is (секреты и DNS на
устройстве допустимы). 018 ждёт 019; HAP proxy остаётся на Glider.

## Решение

### Имена на диске

В тех же каталогах переименовать (или положить поверх) файлы в basename
локальных снимков. Старые имена не оставлять как единственный источник
истины после cutover.

### Mount / cmd (целевая карта)

| Локальный файл | Хост | В контейнере / cmd |
|---|---|---|
| `caddyfile.live` | `…/caddy_setup/caddyfile.live` | `cmd` с `--config /etc/caddy/caddyfile.live` (или эквивалент образа) |
| `haproxyfile.live` | `…/haproxy/haproxyfile.live` | `cmd`/`entrypoint` с `-f …/haproxyfile.live` |
| `gliderfile.live` | `…/Glider/gliderfile.live` | `cmd="-config=/etc/glider/gliderfile.live"` |
| `telemtfile.live` | `…/telemt/telemtfile.live` | `cmd` и healthcheck на `/etc/telemt/telemtfile.live` |
| `telemt-webuifile.live` | `…/telemt-webui/telemt-webuifile.live` | mount + `--config` на тот же basename, если панель принимает путь |
| `hermesfile.live` | вне приёмки | Hermes упразднён |
| `gitwatchenvs.live` | не файл приложения | сверка с `GITWATCH_ENVS` |

Если бинарь жёстко ждёт фиксированное имя внутри контейнера (например
только `config.toml`), допустим file-mount: `src=…/*.live` →
`dst=/ожидаемый/путь`, при этом **на хосте** файл всё равно `*.live`.
В README фиксируют оба пути.

### Env Caddy / HAP

Добавить в списки (значения = текущий прод на CHR, не из чата):

**CADDY_ENVS** (поверх уже существующих портов/`DOMAIN`/`INTERNAL_DOMAIN`):

- `ACME_EMAIL`
- `WEB_HOST`
- `PROXY_HOST`

**HAPROXY_ENVS** (поверх `HA_LOG_LEVEL`):

- `WEB_HOST`, `PROXY_HOST`, `WWW_HOST`, `WEBUI_HOST`, `HERMES_HOST`,
  `RELAY_HOST`

PEM для `FRONT_go_https`: файл
`/usr/local/etc/haproxy/certs/${WEB_HOST}.pem` должен существовать
(имя = значение `WEB_HOST`) или symlink на действующий PEM до рестарта
HAP.

Каталоги ACME с FQDN в пути mount certs для Glider в 019 не
переименовываем.

### Порядок выката и рестартов

1. Обход lag-hook (флаг оператора), одна SSH-сессия на шаг.
2. Залить/переименовать файлы на диск (кроме активного glider.conf до
   готовности cmd — см. ниже).
3. Добавить env Caddy/HAP.
4. Обновить mounts/`cmd` **без** немедленного stop Glider: caddy →
   haproxy → telemt → telemt-webui → hermes → gitwatch (только проверка
   envs).
5. Промежуточная проверка края и Victoria (`caddy`, `haproxy`,
   `telemt`, …).
6. Glider **последним**: сначала новый `gliderfile.live` рядом, смена
   `cmd`, короткий stop/start; сразу проверка канала агента. При сбое —
   откат `cmd` и файла на предыдущее имя/содержимое в той же сессии.
7. `doBackup` → pull `_autobranch` → сверка снимка.

### Логи

Приёмка и разбор ошибок — через Victoria (`victoria.home`,
`VictoriaRemoteSyslog`, prefix контейнера). Секреты и полный
Authorization в отчёт не копировать.

### 018

В 019 backend для `PROXY_HOST` остаётся Glider. Переключение на 3proxy
— только в 018 после verified 019.

## Отвергнутые альтернативы

- Симлинк `Caddyfile` → `caddyfile.live` без смены `cmd` — на хосте
  остаётся второе каноническое имя; отвергнуто (нужен один basename).
- Маскировка telemt/glider в том же изменении — отложено (explore 3‑A).
- Совместить с 018 в одном apply — отвергнуто (018 ждёт 019).

## Риски

- Ошибка Caddyfile snippet/`import` — Caddy не стартует; править по
  Victoria prefix `caddy`, не трогая Glider.
- HAP без `${WEB_HOST}.pem` — WEB go падает; заранее symlink/копия PEM.
- Рестарт Glider рвёт канал агента — последний шаг, быстрый откат,
  не менять firewall Glider.
- Несовпадение basename hermes/webui с ожиданием бинаря — file-mount
  dst на «внутреннее» имя при host `*.live`.
