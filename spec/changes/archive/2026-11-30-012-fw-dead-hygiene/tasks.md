# 012-fw-dead-hygiene: задачи

## 1. Disable и soak

- [x] 1.1 На anna выставить `disabled=yes` у двух filter с comment
  `Drop anyone in the LAN Port Scanner List` и у двух filter с comment
  `alist-fw-highload`. WAN Port Scanner drop, PSD, bogons, DUMMY и
  зонтики не трогать.
  Проверка: print filter: четыре правила `disabled=yes`; WAN drop
  enabled; соседи блоков на месте.
  Требует подтверждения: запись filter на anna.
- [x] 1.2 В той же сессии или сразу после 1.1 подтвердить soak: нет
  filter/nat/mangle, читающих `alist-fw-highload` или
  `alist-fw-telegram-servers`; WAN drop по `alist-fw-port-scanner-ban`
  enabled.
  Проверка: print where address-list / src-address-list /
  dst-address-list по именам списков; WAN drop `disabled=no`.
  Требует подтверждения: чтение на anna.

## 2. Remove

- [x] 2.1 На anna удалить четыре выключенных правила (LAN Port Scanner
  passthrough ×2, highload ×2). Удалить записи
  `alist-fw-highload` и `alist-fw-telegram-servers`. Не дописывать
  замену в конец filter. Соседей WAN↔bogons и DUMMY6↔DUMMY7 не
  двигать специально.
  Проверка: print filter вокруг бывших блоков; print address-list.
  После WAN drop сразу bogons; после DUMMY6 сразу DUMMY7. Цепочки
  LAN, ICMP, SSH, Winbox, docker не разрезаны. Списков highload и
  telegram нет.
  Требует подтверждения: запись filter и address-list на anna.

## 3. Приёмка по снимку

- [x] 3.1 После шага 2.1 запустить `doBackup` и сверить пришедший
  снимок с design: нет LAN Port Scanner passthrough, нет highload
  writers, нет `alist-fw-highload` и `alist-fw-telegram-servers`,
  соседи WAN↔bogons и DUMMY6↔DUMMY7, зонтики целы. Агент не правит
  `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config` не показывает правку
  `*.safe.rsc` от агента. В снимке критерии proposal выполнены.
  Требует подтверждения: `doBackup` на anna и чтение пришедшего снимка.

## 4. Локальная проверка spec

- [x] 4.1 `git diff --check` по файлам изменения в `spec/` и по прочим
  путям, которые правил агент. Trailing whitespace и CRLF пришедшего
  `src/config/*.safe.rsc` критерий не проваливают.
  Проверка: `git diff --check -- spec/changes/012-fw-dead-hygiene/`.
