# 012-fw-dead-hygiene: снятие мёртвых артефактов filter на anna

Статус: archived

## Зачем

После серии 001–011 зонтик `chain-router-services-lan` уже собран,
а в середине filter anna остаются артефакты без эффекта: пара
LAN Port Scanner с comment «Drop», но `action=passthrough`; writers
в `alist-fw-highload` без какого‑либо drop/accept по этому списку;
orphan-запись `alist-fw-telegram-servers` без ссылок из filter, nat
и mangle. В 011 они вынесены во «вне рамок». Сейчас — точечная гигиена
без смены политики зонтика и без сужения forward.

## Что меняется

- Только anna: `/ip firewall filter` и `/ip firewall address-list`.
- Метод A в одном change: сначала `disabled=yes` у кандидатов filter,
  сверка counters и списков, затем снятие. Замена в конец filter
  не дописывается.
- Снимаются два правила comment `Drop anyone in the LAN Port Scanner List`
  (`action=passthrough`, input и forward). WAN Port Scanner drop и
  PSD `add-src-to-address-list` остаются.
- Снимаются два правила comment `alist-fw-highload`
  (`add-src-to-address-list`). Удаляются динамические и статические
  записи списка `alist-fw-highload`, если остались.
- Удаляется запись `address=telegram.org` списка
  `alist-fw-telegram-servers` (и пустой список, если после этого
  записей нет).
- Запись на anna входит в шаги. После неё `doBackup` отдаёт снимок
  в прокси-репо; приёмка — по этому снимку. Агент сам
  `src/config/*.safe.rsc` не правит.

## Вне рамок

- chr (там те же highload writers и telegram-список не трогаем).
- DUMMY1–8, `chain-detect-icmp-flood`, SYSL+ECH, layer7 `resolve local`.
- `chain-router-services-lan`, `chain-router-services-loop`, SSH/Winbox
  staged, docker-цепочки.
- Сужение `Accept New Connections` и любая новая forward-политика.
- WAN Port Scanner drop, PSD detectors, `alist-fw-port-scanner-ban`,
  `alist-fw-port-scanner-allow`.

## Затрагиваемые capabilities

- `firewall-hygiene` — см. [`specs/firewall-hygiene/spec.md`](specs/firewall-hygiene/spec.md)
  (новая capability после архивации).

## Критерии приёмки

- [x] На anna нет filter с comment
  `Drop anyone in the LAN Port Scanner List`. Сразу перед бывшим
  местом остаются WAN Port Scanner drop (input и forward). Сразу
  после — Drop all Bogons (input и forward). Цепочки LAN, ICMP,
  SSH, Winbox и docker не разрезаны.
  Проверка: полный список filter в снимке прокси-репо.
- [x] На anna нет filter с comment `alist-fw-highload`. Сразу перед
  бывшим местом — `DUMMY6`, сразу после — `DUMMY7`.
  Проверка: полный список filter в снимке.
- [x] Записей `alist-fw-highload` и `alist-fw-telegram-servers` нет.
  Проверка: address-list в снимке.
- [x] В design названы пути до/после для трафика из
  `alist-fw-port-scanner-ban` и для пакетов, которые раньше только
  наполняли `alist-fw-highload`. Названы соседи блоков.
  Проверка: сверка design со снимком.
- [x] Агент не менял `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config`. Снимок после `doBackup`
  может отличаться от HEAD — это приёмка через прокси-репо.
- [x] `git diff --check` без замечаний по файлам изменения в `spec/`
  и по прочим путям, которые правил агент. Trailing whitespace и CRLF
  в пришедшем `src/config/*.safe.rsc` критерий не проваливают.

## Открытые вопросы

- Нет.
