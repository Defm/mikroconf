# 019-chr-containers-live-names: имена `*.live` на CHR и выкат конфигов

Статус: archived

## Зачем

Локальные снимки в `src/containers/` уже называются `*file.live`, а на
CHR контейнеры читают исторические имена (`Caddyfile`, `haproxy.cfg`,
`glider.conf`, `config.toml`, `webui.toml`, `config.yaml`). Расхождение
ломает сверку «файл в репо ↔ файл на устройстве» и усложняет выкат.
Параллельно Caddy и HAProxy уже переведены на env-плейсхолдеры хостов и
`ACME_EMAIL`: без синхронных `CADDY_ENVS` / `HAPROXY_ENVS` на CHR край не
поднимется. Изменение 018 (3proxy) ждёт завершения 019 и не
переключает SNI proxy в этом цикле.

## Что меняется

- На CHR файлы app-конфигов получают те же basename, что в
  `src/containers/` (`caddyfile.live`, `haproxyfile.live`,
  `gliderfile.live`, `telemtfile.live`, `telemt-webuifile.live`);
  содержимое берётся из локальных файлов as-is. Контейнер Hermes
  упразднён и в приёмку 019 не входит (`hermesfile.live` —
  опциональный артефакт на диске).
- Mounts и `cmd` / аргументы конфига контейнеров указывают на новые
  имена (где приложение принимает путь явно).
- В `CADDY_ENVS` и `HAPROXY_ENVS` добавляются ключи под плейсхолдеры
  локальных Caddy/HAP со значениями текущего прода.
- README `src/containers/` обновляет таблицу «локальный файл → путь на
  CHR» под `*.live`.
- Обязательная проверка работоспособности затронутых сервисов; логи —
  Victoria (`VictoriaRemoteSyslog` / `victoria.home`). Glider
  перезапускают последним и с осторожностью. Обход lag-hook SSH на окно
  apply допускается оператором.
- После записи — `doBackup` и приёмка по пришедшему `chr.safe.rsc` без
  ручного scrub снимка в 019.
- Capability `chr-telemt`: требование о снимке края и именах на хосте.

## Вне рамок

- Переключение HAP SNI `PROXY_HOST` на 3proxy и прочая работа 018.
- Восстановление или приёмка контейнера Hermes (упразднён).
- Маскировка публичных DNS/IP и секретов в telemt / glider / webui
  (выкат as-is).
- Отдельный scrub `chr.safe.rsc` от FQDN/env-значений после снимка.
- Переименование каталогов ACME-сертификатов на диске (пути LE с FQDN
  в mount certs остаются, если glider/3proxy их так читают).
- Commit/push без отдельной просьбы; правка `bin/` и секретов в чат.
- Удаление «хвоста» старого каталога 017, если он снова появится.

## Затрагиваемые capabilities

- `chr-telemt` — см. [`specs/chr-telemt/spec.md`](specs/chr-telemt/spec.md).

## Критерии приёмки

- [x] На CHR у контейнеров caddy, haproxy, glider, telemt, telemt-webui
  конфиг-файл на хосте и в `cmd`/mount совпадает с basename
  локального `*.live` из README. Hermes в этот список не входит.
  Проверка: снимок mounts/`cmd` после `doBackup`; сверка с
  `src/containers/README.md`.
- [x] В `CADDY_ENVS` / `HAPROXY_ENVS` есть ключи из design (в т.ч.
  `ACME_EMAIL`, `WEB_HOST`, `PROXY_HOST`, `WWW_HOST`, `WEBUI_HOST`,
  `HERMES_HOST`, `RELAY_HOST`); Caddy и HAP стартуют без ошибки разбора
  конфига. Ключ `HERMES_HOST` — SNI в HAP, не требование живого
  контейнера Hermes.
  Проверка: `/container/envs` в снимке; логи Victoria prefix `caddy` /
  `haproxy` без fatal parse; контейнеры running.
- [x] Сервисы края отвечают: telemt (FakeTLS/API liveness), Caddy,
  HAProxy SNI-маршруты, telemt-webui, gitwatch (envs), Glider
  (проверка без обрыва канала агента — порядок из design). Hermes
  не проверяют.
  Проверка: health/print + Victoria; для Glider — короткий пробный
  запрос после остальных, канал агента жив.
- [x] 018 не получает в этом изменении переключения proxy-backend на
  3proxy; HAP `PROXY_HOST` остаётся на Glider.
  Проверка: `haproxyfile.live` / снимок HAP — backend Glider для proxy.
- [x] `git diff --check` без замечаний по затронутым файлам репо
  (README, spec).

## Открытые вопросы

- Нет (закрыты в `/sdd-explore`).
