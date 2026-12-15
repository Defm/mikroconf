---
name: 019 containers live-names
overview: Выкат локальных `src/containers/*.live` на CHR с совпадением basename, правкой mounts/cmd и env Caddy/HAP; проверка сервисов через Victoria; Glider последним; 018 ждёт.
todos:
  - id: 1-1-readme
    content: 1.1 Обновить src/containers/README.md (карта *.live)
    status: completed
  - id: 2-1-ssh-bypass
    content: 2.1 Обход lag-hook SSH на окно apply
    status: completed
  - id: 3-1-caddy-hap-files
    content: 3.1 Залить caddyfile/haproxyfile.live + PEM WEB_HOST
    status: completed
  - id: 3-2-envs
    content: 3.2 CADDY_ENVS / HAPROXY_ENVS ключи прод-значений
    status: completed
  - id: 3-3-telemt-hermes
    content: 3.3 Залить telemt/webui/hermes *.live
    status: completed
  - id: 3-4-glider-prepare
    content: 3.4 Подготовить gliderfile.live рядом со старым
    status: completed
  - id: 4-1-caddy
    content: 4.1 Caddy cmd/mount + рестарт + Victoria
    status: completed
  - id: 4-2-haproxy
    content: 4.2 HAP cmd/mount + рестарт; proxy=Glider
    status: completed
  - id: 4-3-telemt
    content: 4.3 telemt cmd/healthcheck + рестарт
    status: completed
  - id: 4-4-webui
    content: 4.4 telemt-webui mount/cmd + рестарт
    status: completed
  - id: 4-5-hermes
    content: 4.5 hermesfile.live + рестарт
    status: completed
  - id: 5-1-glider
    content: 5.1 Glider cutover последним + откат при сбое
    status: completed
  - id: 6-1-gitwatch
    content: 6.1 Сверка GITWATCH_ENVS
    status: completed
  - id: 6-2-dobackup
    content: 6.2 doBackup + pull _autobranch + сверка снимка
    status: completed
  - id: 7-1-repo-check
    content: 7.1 check-repository.sh и git diff --check
    status: completed
isProject: false
---

# 019-chr-containers-live-names

Спека: [spec/changes/019-chr-containers-live-names/proposal.md](spec/changes/019-chr-containers-live-names/proposal.md), design, tasks, дельта `chr-telemt`.

## Зачем

Локальные снимки уже `*file.live`, на CHR — старые имена. Caddy/HAP с env-плейсхолдерами требуют синхронных `CADDY_ENVS`/`HAPROXY_ENVS`. 018 ждёт конца 019.

## Что меняется

- Файлы на CHR → basename как в `src/containers/`; mounts/`cmd` под новые имена (или file-mount host `*.live` → внутренний путь).
- Env: `ACME_EMAIL`, `WEB_HOST`, `PROXY_HOST`, SNI-хосты HAP; значения = текущий прод.
- README карта путей; дельта capability `chr-telemt`.
- Порядок рестартов: caddy → haproxy → telemt → webui → hermes → **glider последним**; Victoria для логов; lag-hook bypass; `doBackup` без scrub снимка.
- HAP `PROXY_HOST` остаётся на Glider (не 3proxy).

## Вне рамок

018/3proxy; scrub telemt/glider/hermes; rename каталогов ACME; commit/push без просьбы.

## Критерии (кратко)

Basename+cmd/mount совпадают с `*.live`; env на месте, caddy/hap running; все сервисы живы (Glider осторожно); proxy→Glider; `git diff --check` OK.

## Apply

Только после «утверждаю» и Agent mode; шаги с «Требует подтверждения» — по отдельному согласию / уже данному bypass.
