# 019-chr-containers-live-names: задачи

## 1. Документация и карта путей

- [x] 1.1 Обновить [`src/containers/README.md`](../../../../src/containers/README.md):
  таблица локальный `*.live` → путь на CHR и путь/`cmd` в контейнере
  по design; убрать устаревшие `Caddyfile` / `haproxy.cfg` как
  канон на хосте.
  Проверка: README согласован с design; без секретов и без лишних
  абсолютных путей станции агента.

## 2. Канал SSH

- [x] 2.1 На окно apply 019 включить локальный обход хук-лага CHR
  (`/tmp/mikroconf-chr-ssh-stage-bypass` или принятый флаг хука).
  Стадию на CHR не снимать. В одном шаге — одна сессия `ssh`.
  Проверка: флаг на месте до первой записи; без пачки SSH.
  Требует подтверждения: обход lag-hook (дано в explore; «выполняй до конца»).

## 3. Файлы и env на CHR

- [x] 3.1 Залить локальные `caddyfile.live` и `haproxyfile.live` на
  целевые пути; обеспечить PEM/symlink
  `certs/${WEB_HOST}.pem` для HAP.
  Проверка: файлы на месте; имена совпадают с локальными basename.
  Требует подтверждения: запись файлов на CHR.

- [x] 3.2 Добавить ключи `CADDY_ENVS` / `HAPROXY_ENVS` из design со
  значениями текущего прода (не из чата в лог).
  Проверка: `/container/envs print` в сессии или снимок после
  backup — ключи есть; значения оператору в чат не дублировать.
  Требует подтверждения: запись envs на CHR.

- [x] 3.3 Залить/переименовать `telemtfile.live`,
  `telemt-webuifile.live`, `hermesfile.live` (as-is).
  Проверка: basename на хосте совпадает с локальным.
  Требует подтверждения: запись файлов на CHR.
  Примечание: контейнера `hermes` на CHR в момент apply не было;
  файлы на диске залиты (`hermesfile.live` + `config.yaml`).

- [x] 3.4 Подготовить `gliderfile.live` на диске **рядом** со старым
  `glider.conf` без stop контейнера.
  Проверка: оба файла читаемы; Glider ещё на старом `cmd`.
  Требует подтверждения: запись файла на CHR.

## 4. Mounts и cmd (без Glider cutover)

- [x] 4.1 Caddy: mount/`cmd` → `caddyfile.live`; stop/start caddy;
  проверка по Victoria `caddy` и HTTP/HTTPS краю.
  Проверка: контейнер running; нет fatal parse в Victoria.
  Требует подтверждения: запись контейнера и рестарт.
  Примечание: первый старт упал из‑за `import` snippet внутри
  global/`tls`; Caddyfile поправлен (proxy/acme inline), повторный
  upload — RUNNING.

- [x] 4.2 HAProxy: mount/`cmd` → `haproxyfile.live`; stop/start HAP;
  SNI go/webui/hermes/www/relay; proxy всё ещё на Glider.
  Проверка: Victoria `haproxy`; backend proxy = Glider.
  Требует подтверждения: запись контейнера и рестарт.

- [x] 4.3 telemt: `cmd` + healthcheck → `telemtfile.live`; рестарт;
  liveness / FakeTLS без регресса WEB-маркеров варианта A.
  Проверка: healthcheck good; Victoria `telemt`.
  Требует подтверждения: запись контейнера и рестарт.

- [x] 4.4 telemt-webui: mount/`cmd` → `telemt-webuifile.live`; рестарт;
  панель отвечает.
  Проверка: контейнер running; доступ к UI/API без утечки секретов в
  отчёт.
  Требует подтверждения: запись контейнера и рестарт.

- [x] 4.5 hermes: **снято с приёмки** (оператор 2026-12-15: Hermes
  упразднён и удалён). Файлы на диске могли остаться; контейнер и
  ответ сервиса не требуются.
  Проверка: не применимо.

## 5. Glider (последним)

- [x] 5.1 Сменить `cmd` Glider на `gliderfile.live`, короткий
  stop/start; сразу проверить канал агента и Victoria `glider`.
  При сбое — откат `cmd`/файла в той же сессии.
  Проверка: Glider running; агентский hop жив; firewall Glider не
  меняли.
  Требует подтверждения: рестарт Glider.

## 6. Gitwatch и снимок

- [x] 6.1 Сверить `GITWATCH_ENVS` с локальным `gitwatchenvs.live`
  (ключи/смысл); контейнер не ломать без нужды.
  Проверка: список envs совпадает по ключам с локальным снимком.

- [x] 6.2 `/system script run doBackup` на CHR; дождаться коммита
  gitwatch; `git pull`/`merge` `_autobranch`; сверить mounts/`cmd`/envs
  в `chr.safe.rsc` с criteria.
  Проверка: свежий снимок в worktree; ручной правки `*.safe.rsc` нет.
  Требует подтверждения: doBackup на CHR.

## 7. Репозиторий

- [x] 7.1 `./tools/check-repository.sh` и `git diff --check` по
  затронутым путям spec/README.
  Проверка: обе команды без ошибок.
