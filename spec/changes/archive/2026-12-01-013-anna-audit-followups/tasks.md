# 013-anna-audit-followups: задачи

## 1. Документация

- [x] 1.1 Обновить `doc/devices/inventory.md`: anna RouterOS 7.25.1
  (сверить с шапкой актуального `src/config/anna.safe.rsc`); поправить
  зависимые формулировки про версию anna в том же файле.
  Проверка: inventory и шапка снимка совпадают по версии anna.
- [x] 1.2 Добавить overview anna в `doc/devices/` по design; вычитать
  `ru-text`.
  Проверка: файл в репозитории; роль, сегменты, capxl/CHR/контейнеры,
  указатель на снимок; нет секретов и абсолютных путей станции.

## 2. Исследования (без записи dataplane)

- [x] 2.1 Зафиксировать в `design.md` обоснование снятия ECH (уже
  согласовано: remove четырёх filter + matcher). Без записи на
  устройство в этом шаге.
  Проверка: раздел Layer7 ECH в design описывает remove и соседей.
- [x] 2.2 Расследовать disabled static WAN ARP `10.20.225.166`; вывод
  в design. ARP не менять без отдельного решения.
  Проверка: раздел ARP в design; запись ARP в снимке без изменений
  агента.
- [x] 2.3 Построить матрицу policy для scheduler anna (канон
  `src/scripts` + снимок). В design или приложении: текущий → минимум
  → доказательство. Пометить строки, готовые к сужению.
  Проверка: матрица покрывает все scheduler из снимка anna.

## 3. Запись на anna (после исследований 2.x где нужно)

- [x] 3.1 Удалить шесть `/iot lora servers` (TTS/TTN). MQTT не трогать.
  Проверка: print `/iot lora servers` пуст; Mosquitto/will/subscriptions
  на месте.
  Требует подтверждения: запись на anna.
- [x] 3.2 Исправить опечатки comment по таблице design; добавить
  comment netwatch mynetname.
  Проверка: print/снимок — новые формулировки; логика правил/lease
  не менялась.
  Требует подтверждения: запись на anna.
- [x] 3.3 Сузить policy только у script/scheduler из матрицы со статусом
  «доказано». Остальные не трогать.
  Проверка: print policy совпадает с матрицей для затронутых имён.
  (В матрице нет «доказано» — запись policy не выполнялась.)
- [x] 3.4 Если оператор утвердил решение по ARP — выполнить его
  (оставить / удалить / иное) одной сессией. Если решения нет —
  шаг пропустить с пометкой в отчёте.
  Проверка: соответствие design и снимка.
  Требует подтверждения: запись ARP на anna (если меняем).
  (Выполнено: удалена запись comment `static WAN` /
  `10.20.225.166`. Live: ARP_AFTER=0. Приёмка снимком — в 4.1.)
- [x] 3.5 Снять четыре filter с `layer7-protocol=ECH` (SYSL + три
  ECH_block) и layer7-protocol `name=ECH`. Не дописывать замену в
  конец filter. Сосед снизу — Drop Invalid Connections (input).
  `cloudflare-ech.com` не трогать.
  Проверка: print filter — нет SYSL/ECH_block/layer7=ECH; нет
  layer7 name=ECH; после бывшего места сразу invalid-drop input;
  зонтики целы.
  Требует подтверждения: запись filter и layer7 на anna.

## 4. Приёмка снимком

- [x] 4.1 После любой записи на anna: `doBackup`, дождаться снимка
  прокси-репо, сверить критерии LoRa/MQTT/опечатки/netwatch/policy/ARP/
  ECH (что менялось). Агент не правит `*.safe.rsc`.
  Проверка: `git status` по `src/config`; снимок соответствует
  критериям.
  Требует подтверждения: `doBackup` и чтение пришедшего снимка.
  (Снимок `2026-12-01 10:34:40`: нет LoRa/ECH/опечаток/static WAN;
  netwatch comment и Huawei/PRIORITY/OSPF на месте; MQTT и
  cloudflare-ech.com сохранены. Агент `*.safe.rsc` не правил.)

## 5. Локальная проверка

- [x] 5.1 `git diff --check` по путям, которые правил агент (`spec/`,
  `doc/`, …). Trailing whitespace/CRLF пришедшего `*.safe.rsc`
  критерий не проваливают.
  Проверка: `git diff --check -- spec/changes/013-anna-audit-followups/
  doc/`.
  (После verify: убраны trailing spaces в `policy-matrix.md` стр. 5–6;
  `git diff --check` и check untracked матрицы — чисто.)
