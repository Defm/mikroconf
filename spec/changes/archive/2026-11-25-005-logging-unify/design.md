# 005-logging-unify: проектное решение

## Контекст

Источник — локальные снимки `src/config/anna.safe.rsc`,
`src/config/chr.safe.rsc` и `src/config/capxl.safe.rsc`. К устройствам
за этим описанием не подключались.

На всех трёх уже стоят одни и те же именованные actions экрана и диска,
`VictoriaRemoteLog` в формате CEF и почти тот же набор topics. Встроенный
action `remote` настроен и ни одним правилом не выбран.

Экспорт `anna` не содержит `/system logging set` для четырёх заводских
правил. Компактный export не показывает, остались ли они заводскими
или их удалили. На `chr` и `capxl` эти правила перенацелены: info, error
и warning на `OnScreenLog`, critical на `TerminalConsoleLog`. У info
на `capxl` нет `!debug`, на `chr` есть.

Отличия, которые шаблон снимает:

- `OnScreenLog` с `memory-lines=3000` есть только на `anna`;
- `ErrorDiskLog` и `AuthDiskLog` хранят 20 файлов на `capxl` и 5
  на `anna` и `chr`;
- у journal на `chr` задан `disk-lines-per-file=500`, на `anna` и `capxl`
  параметр в экспорте отсутствует;
- action диска перезагрузки на `chr` назван `REBOOTDoskLog`, и правила
  regex `reboot` нет. На `anna` и `capxl` имя `REBOOTDiskLog`, файл
  `REBOOTLog`, правило есть.

Сбор контейнеров в remote есть только на `anna`: action
`VictoriaRemoteSyslog` и правила `victoria-logs` и `netronome`.
Контейнер `byedpi` в этот action не входит. На `chr` семь контейнеров
с `logging=yes` и ни одного такого правила: `telemt`, `telemt-webui`,
`caddy`, `haproxy`, `hermes`, `glider`, `gitwatch`. Пакета `container`
на `capxl` нет. `DockerOnscreenLog` с `topics=container` есть на всех
трёх, включая `capxl`.

`src/scripts` не задаёт постоянный `/system logging`. `doFlushLogs`
только очищает actions с `target=memory`. `doPerfectRestore` поднимает
временный action `perfectrestore` и снимает его.

## Решение

Цель шагов до финального этапа — текст требований. Скрипты не меняются.
Запись на `capxl`, `chr` и `anna` идёт последним этапом и только после
отдельного подтверждения.

Общий шаблон идентифицирует встроенные actions по именам `memory`, `disk`
и `remote`, а правила — по action и topics или regex. Номера `set 0`–`3`
в цель не входят: на `anna` по снимку нельзя доказать, что под этими
номерами лежат заводские правила.

Четыре роли:

1. `OnScreenLog`, topics `info,!ipsec,!script,!dns,!debug`.
2. `OnScreenLog`, topics `error`.
3. `OnScreenLog`, topics `warning`.
4. `TerminalConsoleLog`, topics `critical`.

Остальной набор правил — пересечение трёх снимков плюс правило
`REBOOTDiskLog` с regex `reboot`, которого на `chr` сейчас нет.
Широкое правило `OnScreenLog` с исключением debug, packet, raw, dns, ssh
и firewall сохраняется рядом с ролевыми. Правило `topics=netwatch` остаётся
без имени action.

Глубина диска берётся с `capxl` только для `ErrorDiskLog` и `AuthDiskLog`:
20 файлов. `ScriptsDiskLog` остаётся на 5 файлах. `PKGInstallationLog`
и `REBOOTDiskLog` остаются на одном файле по 100 строк. Имя файла
перезагрузки остаётся `REBOOTLog`. Имя action — `REBOOTDiskLog`.

`memory-lines=3000` задаётся у встроенного `memory` и у `OnScreenLog`.
У journal `disk-lines-per-file` не задаётся.

Адрес встроенного `remote` и `VictoriaRemoteLog` — параметр устройства.
Это изменение его не переписывает. Формат встроенного `remote` остаётся
syslog с `add-topics-string=yes`. Формат `VictoriaRemoteLog` остаётся CEF
с пустым `cef-event-delimiter`.

Контейнерный сбор — один action `VictoriaRemoteSyslog` на устройство,
у которого есть что отправлять, и отдельное правило на контейнер:
`topics=container`, `prefix` равен согласованному префиксу. На `anna`
префиксы остаются `victoria` и `netronome`, regex — по `victoria-logs`
и `netronome`. На `chr` пять правил имеют префикс, равный имени контейнера:
`caddy`, `haproxy`, `hermes`, `glider`, `gitwatch`. Контейнеры `telemt`
и `telemt-webui` делят одно правило с prefix `telemt` и regex
`^.*telemt.*$`. `remote`, `remote-port` и `remote-log-format` action на `chr`
совпадают с уже заданными у того же action на `anna`. Литерал адреса
и порта в спецификацию не входит: это локальный параметр станции.
На `capxl` action и его правил нет.

```mermaid
flowchart TD
  line["строка topics=container"]
  screen["DockerOnscreenLog"]
  match{"есть правило этого контейнера"}
  remote["VictoriaRemoteSyslog"]
  line --> screen
  line --> match
  match -->|anna: victoria-logs или netronome| remote
  match -->|chr: пять имён или общий telemt| remote
```

На `capxl` ветки `VictoriaRemoteSyslog` нет. `DockerOnscreenLog` на `capxl`
остаётся. Временный `perfectrestore` в шаблон не входит.

Пара `telemt` и `telemt-webui` закрыта одним правилом. Имя `telemt` входит
в `telemt-webui`, поэтому отдельный regex `^.*telemt.*$` рядом со вторым
правилом отправил бы строку webui дважды. Оператор допустил один общий
аппендер: prefix `telemt`, regex `^.*telemt.*$`, topics `container`.
Отдельного правила `telemt-webui` нет.

## Финальный этап на устройствах

Запись `/system logging` входит в это изменение последним этапом.
«Утверждаю» разрешает править спецификацию и отмечать шаги текста.
Подключение и запись начинаются только после отдельной фразы оператора
в чате.

До первого подключения этап показывает сухой прогон: что именно
меняется в `/system logging`, порядок `capxl` → `chr` → `anna`
и полный перечень этих трёх целей. Другие устройства в перечень не входят.

Дальше запись строго по одному устройству. После каждого — чтение
`/system logging` и сверка с дельтой. Расхождение останавливает этап.
Откат расхождения — вернуть затронутые actions и правила к снимку
`src/config` этого устройства, снятому до записи. Снимки в Git этап
сам не правит.

Порядок выбран по риску. На `capxl` нет нового remote-action.
На `chr` добавляется `VictoriaRemoteSyslog`, пять именных правил
и одно общее правило `telemt`. На `anna` ролевые правила в снимке
не видны, поэтому их ищут по action и topics и правят последними.

## Отвергнутые альтернативы

- Новый скрипт в `src/scripts`. Каталог проверяется на 40 файлов,
  а оператор выбрал только спецификацию.
- Функция в `doEnvironmentSetup`. Этот файл — библиотека глобальных
  функций, не каталог `/system logging`.
- Встроить выравнивание в `doFlushLogs`. Скрипт по расписанию только
  чистит memory-actions.
- Оставить `chr` без контейнерного syslog. Оператор добавил семь
  контейнеров `chr` в цель.
- Скопировать на `chr` правила `victoria-logs` и `netronome`.
  На `chr` другие контейнеры.
- Сохранить `disk-lines-per-file=500` как особенность `chr`.
  Шаблон journal один.
- Опереться на номера правил 0–3. Снимок `anna` эти номера не показывает.
- Вынести запись на устройства в другое изменение. Оператор оставил её
  финальным этапом этого изменения, с отдельным подтверждением.

## Риски

- Запись по номерам 0–3 на `anna` попадёт не в те правила, если заводские
  записи удалены. Финальный этап ищет ролевые правила по action и topics.
  `anna` идёт последней, после двух сверок.
- Два правила `telemt` и `telemt-webui` с regex `^.*telemt.*$` задвоили
  бы строки webui. Общее правило отправляет обе строки один раз.
- Этап увеличит глубину диска на `anna` и `chr` и начнёт отправку
  контейнерных строк с `chr` в тот же syslog-action, что на `anna`.
  Объём логов на приёмнике вырастет. Откат — снимок устройства до записи.
