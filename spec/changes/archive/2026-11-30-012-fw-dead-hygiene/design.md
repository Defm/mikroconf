# 012-fw-dead-hygiene: проектное решение

## Контекст

### LAN Port Scanner passthrough

Два правила подряд, comment
`Drop anyone in the LAN Port Scanner List`,
`src-address-list=alist-fw-port-scanner-ban`,
`action=passthrough` на input и forward. Comment обещает drop,
действие — noop: пакет проходит дальше. Сразу перед ними —
два drop comment `Drop anyone in the WAN Port Scanner List` по тому же
списку. Сразу после — два drop `Drop all Bogons`.

Адрес в `alist-fw-port-scanner-ban` уже отбрасывается WAN-правилами
выше. LAN-пара не меняет путь и только засоряет середину filter.

### alist-fw-highload

Два правила comment `alist-fw-highload`:
`add-src-to-address-list` при `connection-limit=100,32` protocol tcp
на input (timeout 1h) и forward (timeout 10h). Сразу перед блоком —
passthrough forward comment `DUMMY6`. Сразу после — `DUMMY7`, затем
accept established/related на input и `Accept New Connections` на
forward.

В filter, nat и mangle anna нет правил, которые читают
`alist-fw-highload` (нет drop/accept/jump по списку). Writers только
наполняют список без эффекта на политику.

### alist-fw-telegram-servers

Одна статическая запись `address=telegram.org`. Ни filter, ни nat,
ни mangle на anna на этот список не ссылаются.

### Что не трогаем рядом

- WAN Port Scanner drop и PSD `add-src-to-address-list` — живая
  защита; LAN-passthrough к ним не относится.
- DUMMY1–8 — якоря размещения в capabilities; в этом change не снимаем.
- На chr те же highload writers и telegram-список — вне рамок.

## Решение

Метод A в одном change, без дописывания замены в конец filter.

1. **Disable.** Выставить `disabled=yes` у двух LAN Port Scanner
   passthrough и у двух highload writers. Telegram-запись пока не
   трогать (нет runtime-эффекта; снимется на шаге remove).
2. **Soak в той же сессии apply.** Сверить:
   - counters выключенных правил не нужны для политики;
   - WAN Port Scanner drop по-прежнему матчит тот же список;
   - нет filter/nat/mangle с `src-address-list=alist-fw-highload` или
     `dst-address-list=alist-fw-highload`;
   - нет ссылок на `alist-fw-telegram-servers`.
   Отдельный многодневный простой не требуется: артефакты уже noop
   или write-only.
3. **Remove.** Удалить четыре выключенных filter-правила. Удалить
   записи `alist-fw-highload` и `alist-fw-telegram-servers`.
4. Соседей WAN drop ↔ bogons и `DUMMY6` ↔ `DUMMY7` не сдвигать
   специально: после снятия они становятся непосредственными соседями.
   Чужие цепочки не разрезать.

### Путь трафика

- Пакет с `src-address-list=alist-fw-port-scanner-ban` на input/forward.
  Раньше: WAN drop (если список совпал) — конец; LAN passthrough не
  менял исход. После снятия LAN-пары: тот же WAN drop, затем bogons
  и дальше. Путь принятого/отброшенного трафика не меняется.
- TCP с `connection-limit=100,32`, который раньше попадал в highload
  writers. Раньше: источник мог попасть в `alist-fw-highload`, но
  дальнейших правил по списку нет. После снятия: пакет идёт дальше
  по тем же цепочкам без записи в список; accept/drop не меняются.
- Ссылки на `telegram.org` через address-list. Раньше и после: filter
  не использует список; удаление записи не меняет путь пакетов.

## Отвергнутые альтернативы

- Только снятие без disable. Быстрее, но хуже наблюдаемость на живом
  устройстве; оператор выбрал вариант A.
- Два change (012 disable, 013 remove). Лишняя нумерация при уже
  доказанном noop/write-only.
- Свести blacklist/PSD/bogons в общую custom-цепочку. Это рефакторинг
  mid-path, не гигиена мёртвого; вне рамок.
- Трогать DUMMY или SYSL в том же change. Размывает фокус; DUMMY —
  якоря verify.
- Снимать highload/telegram на chr. Оператор ограничил объём anna.

## Риски

- Если позже понадобится политика по highload — сначала добавить
  читателя списка (drop/accept), потом writers; не возвращать
  write-only пару.
- Ошибочное удаление WAN Port Scanner drop вместо LAN passthrough.
  Проверка: в снимке WAN drop на месте, LAN comment отсутствует.
- Приёмка без `doBackup` смотрит старый снимок. Шаг записи и шаг
  снимка разделены, оба с подтверждением.
