---
name: Logging unify spec
overview: Единый шаблон /system logging для anna, chr и capxl. Статус verified. Запись на устройства выполнена финальным этапом после отдельного подтверждения.
todos:
  - id: delta-template
    content: "Сверить дельту logging с разделом «Решение»: actions, ролевые правила и общий набор topics"
    status: completed
  - id: delta-containers
    content: "Сверить контейнерный сбор: anna сохраняет два правила, chr получает пять именных правил и одно общее telemt, capxl без VictoriaRemoteSyslog"
    status: completed
  - id: delta-boundary
    content: Проверить, что diff изменения не содержит src/scripts и src/config
    status: completed
  - id: diff-check
    content: git diff --check без замечаний
    status: completed
  - id: device-dry-run
    content: "Сухой прогон финального этапа: capxl, затем chr, затем anna. Без подключений, пока нет отдельного подтверждения"
    status: completed
  - id: device-capxl
    content: "После отдельного подтверждения записать шаблон на capxl и сверить /system logging"
    status: completed
  - id: device-chr
    content: "Записать шаблон на chr. telemt и telemt-webui идут в одно правило prefix telemt"
    status: completed
  - id: device-anna
    content: "Записать шаблон на anna. Ролевые правила искать по action и topics, не по номерам"
    status: completed
isProject: false
---

# 005-logging-unify: единый шаблон логирования

Статус: `verified`. «Утверждаю» само по себе устройства не открывало. Запись `/system logging` прошла финальным этапом после отдельного подтверждения в чате. Каталог: [proposal.md](spec/changes/005-logging-unify/proposal.md), [design.md](spec/changes/005-logging-unify/design.md), [tasks.md](spec/changes/005-logging-unify/tasks.md), [дельта logging](spec/changes/005-logging-unify/specs/logging/spec.md).

Имя `004-logging-unify` не использовано: номер 004 занят изменением `004-fw-router-services-fold`.

## Зачем

На `anna`, `chr` и `capxl` каркас `/system logging` общий, но разошлись ролевые правила, глубина диска, буфер `OnScreenLog` и сбор контейнеров. Спецификация фиксирует одну цель. Запись на устройства идёт последним этапом того же изменения.

## Что меняется

- Capability `logging`: общий шаблон actions и правил для трёх устройств.
- Info с `!debug`, error и warning идут в `OnScreenLog`. Critical идёт в `TerminalConsoleLog`. У `OnScreenLog` `memory-lines=3000`. У `ErrorDiskLog` и `AuthDiskLog` `disk-file-count=20`. Action перезагрузки называется `REBOOTDiskLog` и имеет правило regex `reboot`. У journal `disk-lines-per-file` не задан.
- `anna` сохраняет два правила `VictoriaRemoteSyslog`: `victoria-logs` и `netronome`. `chr` получает тот же action, пять именных правил и одно общее правило prefix `telemt` для `telemt` и `telemt-webui`. Адрес и порт action на `chr` совпадают с уже заданными на `anna`, литерал в спецификацию не копируется. На `capxl` action `VictoriaRemoteSyslog` отсутствует.
- Правила задаются по action и topics, не по номерам 0–3.
- Финальный этап пишет этот шаблон на устройства в порядке `capxl`, `chr`, `anna`. До отдельного подтверждения показывается только сухой прогон. После каждого устройства чтение сверяется с дельтой. Расхождение останавливает этап. На `chr` контейнеры `telemt` и `telemt-webui` пишет одно правило prefix `telemt`.

## Вне рамок

- `src/scripts`, включая `doFlushLogs` и `doPerfectRestore`, и ручная правка снимков `src/config`.
- `capax`, `atl`, `mikrouter`.
- Переименование `Onscreen` / `OnScreen`.
- Remote-правило для `byedpi`.
- Копирование правил `victoria-logs` и `netronome` на `chr`.
- Отдельное правило prefix `telemt-webui`. Оба контейнера `telemt` идут в одно правило.

## Критерии приёмки

- Дельта перечисляет встроенные и именованные actions, четыре ролевых правила и общий набор topics. Проверка: сверка с разделом «Решение» в `design.md`.
- Контейнерный сбор разделён по `anna`, `chr` и `capxl`. Проверка: сценарии дельты.
- На `chr` одно правило prefix `telemt`, regex `^.*telemt.*$`, принимает `telemt` и `telemt-webui`. Отдельного правила `telemt-webui` нет.
- Diff не содержит `src/scripts` и `src/config`. Проверка: `git diff --name-only`.
- `git diff --check` без замечаний.
- Финальный этап не начат без отдельного подтверждения в чате. «Утверждаю» им не считается.
- После подтверждения запись шла по одному устройству в порядке `capxl`, `chr`, `anna`, со сверкой после каждого.

## Открытый вопрос

Нет. Оператор допустил одно общее правило prefix `telemt` на контейнеры `telemt` и `telemt-webui`.
