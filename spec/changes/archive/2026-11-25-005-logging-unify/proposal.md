# 005-logging-unify: единый шаблон логирования

Статус: archived

## Зачем

На `anna`, `chr` и `capxl` один и тот же каркас `/system logging`, но правила
info/error/warning, глубина диска, буфер `OnScreenLog` и сбор контейнеров
разошлись. Нужна одна цель, чтобы следующее выравнивание не собирало шаблон
заново из трёх снимков.

Снимок `chr` не содержит action для контейнерного syslog. На `anna` такой
action уже есть, и на `chr` его нужно описать тем же приёмом для своих
контейнеров.

## Что меняется

- В требованиях появляется capability `logging`: общий шаблон actions
  и правил для `anna`, `chr` и `capxl`.
- Расхождения, которые шаблон закрывает: info с `!debug` на `OnScreenLog`,
  error и warning на `OnScreenLog`, critical на `TerminalConsoleLog`,
  `memory-lines=3000` у `OnScreenLog`, `disk-file-count=20` у `ErrorDiskLog`
  и `AuthDiskLog`, имя `REBOOTDiskLog` и правило regex `reboot`.
  У action с `disk-file-name=journal` параметр `disk-lines-per-file`
  не задан.
- На `anna` остаются два контейнерных правила в `VictoriaRemoteSyslog`:
  `victoria-logs` и `netronome`. На `chr` тот же action получает правила
  `caddy`, `haproxy`, `hermes`, `glider`, `gitwatch` и одно общее правило
  `telemt` на контейнеры `telemt` и `telemt-webui`. На `capxl` action
  `VictoriaRemoteSyslog` отсутствует.
- Адрес и порт контейнерного syslog на `chr` совпадают с уже заданными
  у `VictoriaRemoteSyslog` на `anna`. Литерал адреса в спецификацию
  не копируется.
- Запись на устройства — финальный этап того же изменения. Порядок:
  `capxl`, затем `chr`, затем `anna`. «Утверждаю» этот этап не запускает.
  Нужно отдельное подтверждение в чате. До него показывается сухой прогон
  и подключения нет. После каждого устройства конфигурация сверяется
  с дельтой; при расхождении следующее не начинается.

## Вне рамок

- Новый скрипт и правка `src/scripts`, включая `doFlushLogs`
  и `doPerfectRestore`.
- Правка снимков `src/config/*.safe.rsc`.
- Устройства `capax`, `atl` и `mikrouter`.
- Переименование actions вида `OSPFOnscreenLog`, где регистр `Onscreen`
  уже расходится с `OnScreen`.
- Правило remote для контейнера `byedpi` на `anna`.
- Копирование правил `victoria-logs` и `netronome` на `chr`.
- Смена текущего `remote` у встроенного action `remote` и у `VictoriaRemoteLog`.
- Отдельное правило `VictoriaRemoteSyslog` с prefix `telemt-webui`.
  Оба контейнера `telemt` идут в одно правило prefix `telemt`.

## Затрагиваемые capabilities

- `logging` — см. [`specs/logging/spec.md`](specs/logging/spec.md).

## Критерии приёмки

- [x] В дельте `logging` перечислены встроенные actions `memory`, `disk`
  и `remote` и именованные actions общего шаблона, включая `OnScreenLog`
  с `memory-lines=3000`, `ErrorDiskLog` и `AuthDiskLog` с `disk-file-count=20`,
  `REBOOTDiskLog`. Проверка: сверка дельты с разделом «Решение»
  в `design.md`.
- [x] В дельте есть четыре ролевых правила: `OnScreenLog` для
  `info,!ipsec,!script,!dns,!debug`, `OnScreenLog` для `error`,
  `OnScreenLog` для `warning`, `TerminalConsoleLog` для `critical`.
  Проверка: те же четыре строки в дельте.
- [x] Контейнерный сбор описан раздельно: на `anna` два прежних правила,
  на `chr` пять именных правил и одно общее правило `telemt` для
  `telemt` и `telemt-webui`, action с тем же `remote`, `remote-port`
  и `remote-log-format`, что у `VictoriaRemoteSyslog` на `anna`,
  на `capxl` action `VictoriaRemoteSyslog` отсутствует.
  Проверка: сценарии дельты по этим трём устройствам.
- [x] Пара `telemt` и `telemt-webui` закрыта: оба контейнера пишет одно
  правило prefix `telemt`, regex `^.*telemt.*$`. Отдельного правила
  `telemt-webui` нет. Проверка: сценарий дельты и отсутствие пункта
  в «Открытые вопросы».
- [x] Diff этого изменения не содержит `src/scripts` и `src/config`.
  Проверка: `git diff --name-only` по каталогу изменения.
- [x] `git diff --check` без замечаний.
- [x] Финальный этап не начат, пока в чате нет отдельного подтверждения
  записи. «Утверждаю» таким подтверждением не считается.
  Проверка: до этой фразы подключений к устройствам по изменению не было.
- [x] После подтверждения запись шла по одному устройству в порядке
  `capxl`, `chr`, `anna`. После каждого чтение `/system logging` сошлось
  с дельтой, иначе переход к следующему не выполнялся.
  Проверка: отчёт этапа и чтение logging на каждом устройстве.
- [x] На `chr` одно правило `VictoriaRemoteSyslog` с prefix `telemt` и
  regex `^.*telemt.*$` принимает строки `telemt` и `telemt-webui`.
  Отдельного правила `telemt-webui` нет. Проверка: чтение правил
  `VictoriaRemoteSyslog` на `chr`.

## Открытые вопросы

Нет. Оператор допустил одно общее правило на оба контейнера `telemt`.
