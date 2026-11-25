# 005-logging-unify: шаги

## 1. Дельта шаблона

- [x] 1.1 Сверить дельту `logging` с разделом «Решение» в `design.md`:
  встроенные actions, именованные actions, четыре ролевых правила
  и общий набор topics.
  Проверка: каждый action и каждое правило из «Решения» есть в
  `specs/logging/spec.md`, лишних имён actions нет.
  Результат: сверка пройдена. В дельте есть `memory`, `disk`, `remote`,
  `echo` без изменений шаблона, `OnScreenLog` с `memory-lines=3000`,
  дисковые actions с согласованными `disk-file-count`, `REBOOTDiskLog`
  при отсутствии `REBOOTDoskLog`, четыре ролевых правила, широкий
  `OnScreenLog`, `topics=netwatch` без action и правило regex `reboot`.
  Имена экранных actions — пересечение трёх снимков, лишних нет.
- [x] 1.2 Сверить контейнерный сбор: `anna` сохраняет `victoria-logs`
  и `netronome`, `chr` получает пять именных правил и одно общее
  правило prefix `telemt` для `telemt` и `telemt-webui`, `capxl` не
  получает `VictoriaRemoteSyslog`. Отдельного правила `telemt-webui` нет.
  Проверка: сценарии дельты и раздел «Открытые вопросы» в `proposal.md`.
  Результат: сверка пройдена. Сценарии дельты фиксируют два правила
  `anna`, пять именных правил `chr` и одно общее правило prefix `telemt`
  с regex `^.*telemt.*$`, отсутствие `VictoriaRemoteSyslog` на `capxl`
  и отсутствие отдельного правила `telemt-webui`. В «Открытые вопросы»
  `proposal.md` открытых пунктов нет.
- [x] 1.3 Убедиться, что изменение не выходит за каталог `spec/`.
  Проверка: `git diff --name-only` не содержит `src/scripts` и `src/config`.
  Результат: `git diff --name-only` пуст. Неотслеживаемые файлы изменения:
  пять путей в `spec/changes/archive/2026-11-25-005-logging-unify/`. В `src/scripts` и
  `src/config` изменений нет.

## 2. Проверка

- [x] 2.1 `git diff --check` без замечаний.
  Проверка: команда завершается без вывода.
  Результат: `git diff --check` для отслеживаемых путей пуст.
  Та же проверка `--no-index` по пяти файлам
  `spec/changes/archive/2026-11-25-005-logging-unify/` тоже без вывода.

## 3. Запись на устройства

- [x] 3.1 Показать сухой прогон финального этапа и остановиться.
  В прогоне: операция над `/system logging`, порядок `capxl` → `chr` →
  `anna`, полный перечень целей, проверка после каждого устройства
  и откат к снимку `src/config` этого устройства. Подключений нет.
  Проверка: прогон записан в отчёте до любого подключения.
  Требует подтверждения: запись `/system logging` на `capxl`, `chr`
  и `anna`. «Утверждаю» этот шаг не запускает.
  Результат: оператор допустил прогон. Прогон показан в отчёте шага 3.1.
  Подключений не было. Запись не начата.
- [x] 3.2 После отдельного подтверждения записать шаблон на `capxl`
  и сверить `/system logging` с дельтой. При расхождении остановиться.
  Проверка: чтение logging на `capxl` совпадает с дельтой.
  Требует подтверждения: запись на RouterOS-устройстве `capxl`.
  Результат: оператор допустил запись. До правки живой `capxl` совпадал
  со снимком. Выставлено `OnScreenLog memory-lines=3000` и topics
  `info,!ipsec,!script,!dns,!debug`. Повторное чтение подтвердило обе
  правки. `VictoriaRemoteSyslog` не создавался. `chr` и `anna` не трогались.
- [x] 3.3 Записать шаблон на `chr`. Контейнеры `telemt` и `telemt-webui`
  пишутся одним правилом prefix `telemt`, regex `^.*telemt.*$`.
  Отдельного правила `telemt-webui` нет.
  Проверка: чтение logging на `chr` совпадает с дельтой, включая одно
  общее правило `telemt` и отсутствие prefix `telemt-webui`.
  Требует подтверждения: запись на RouterOS-устройстве `chr`.
  Результат: оператор допустил одно общее правило и велел дописать
  шаблон. Одна сессия. `remote`, `remote-port` и `remote-log-format`
  action `VictoriaRemoteSyslog` на `chr` совпали с тем же action на
  `anna`. Добавлено правило prefix `telemt`, regex `^.*telemt.*$`.
  Правил с prefix `telemt-webui` нет. Рядом уже были `caddy`,
  `haproxy`, `hermes`, `glider`, `gitwatch`. Выставлено
  `OnScreenLog memory-lines=3000`, `ErrorDiskLog` и `AuthDiskLog`
  `disk-file-count=20`. `REBOOTDoskLog` переименован в `REBOOTDiskLog`,
  правило regex `^.*reboot.*$` добавлено. У journal export показывает
  только `disk-file-name=journal`, без `disk-lines-per-file`. `anna`
  не трогалась.
- [x] 3.4 Записать шаблон на `anna`. Ролевые правила искать по action
  и topics, не по номерам 0–3.
  Проверка: чтение logging на `anna` совпадает с дельтой.
  Требует подтверждения: запись на RouterOS-устройстве `anna`.
  Результат: оператор велел продолжить. Одна сессия. Ролевые правила
  найдены по action и topics: info с `!ipsec,!script,!dns,!debug`
  на `OnScreenLog`, error и warning на `OnScreenLog`, critical на
  `TerminalConsoleLog`. У `ErrorDiskLog` и `AuthDiskLog`
  `disk-file-count=20`. `OnScreenLog` уже имел `memory-lines=3000`.
  Правила `VictoriaRemoteSyslog` остались двумя: `victoria` и
  `netronome`. Правила `byedpi` нет.
