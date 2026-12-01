---
name: L2TP syslog dstnat
overview: На anna второй jump в dstnat пустит syslog с L2TP в уже существующую цепочку port-rdr-docker-chain, не открывая службы роутера с туннеля.
todos:
  - id: write-session
    content: "Шаг 1.1. Одна SSH-сессия на anna: jump place-before dstnat accept tunnel traffic, print порядка, torch 5140, при успехе doBackup. Требует подтверждения."
    status: completed
  - id: snapshot
    content: Шаг 2.1. Забрать снимок git pull или git merge _autobranch и сверить jump, порядок и списки интерфейсов. Файл safe.rsc агент не правит.
    status: completed
  - id: local-check
    content: Шаг 3.1. git diff --check и ./tools/check-repository.sh по файлам изменения.
    status: completed
isProject: false
---

# 015-l2tp-syslog-dstnat: syslog CHR через dstnat

Статус: `verified`. Шаги 1.1–3.1 выполнены, критерии приёмки отмечены.

## Зачем

CHR шлёт syslog на `192.168.90.1`. OSPF-маршрут до этой сети уже активен, пакет приходит на `chr-tunnel`. Jump в `port-rdr-docker-chain` смотрит только `list-router-input-services`, поэтому dst-nat на `192.168.80.160` не срабатывает. Дальше dstnat `accept tunnel traffic` совпадает с `10.0.0.1` → `192.168.90.1` и NAT останавливает.

## Что меняется

- Только anna, `/ip firewall nat`.
- Второй jump: `dst-address-list=alist-nat-192.168.90.1`, `in-interface-list=list-l2tp-tunnels`, `jump-target=port-rdr-docker-chain`, comment `port-rdr-docker-chain-l2tp`.
- Место: `place-before` правила `chain=dstnat` comment `accept tunnel traffic`. Прежний блок jump + dst-nat UDP `514,5140` + `return` не режется.
- Тело цепочки, filter, оба interface list и логирование CHR не меняются. После подмены адреса пакет принимает уже существующий `Accept New Connections`.
- Одна SSH-сессия: запись, print, torch порта `5140`, при успехе `doBackup`. Нет `192.168.80.160` в torch — jump снимается, backup не запускается.
- Снимок агент не правит. Приёмка по файлу, который пришёл через `git pull` или `git merge` `_autobranch`.

## Вне рамок

OSPF, actions `/system logging`, состав `list-router-input-services` и `list-containers-outer`, весь filter, DNS и контейнер Victoria, гость и `wan A`.

## Критерии

- Два jump с одним адресным списком; у нового список `list-l2tp-tunnels`.
- Прежний jump, тело и `return` подряд; новый jump раньше dstnat `accept tunnel traffic`.
- `chr-tunnel` не в списках служб и внешнего входа контейнеров.
- Torch показывает `10.0.0.1` → `192.168.80.160:5140`.
- Снимок пришёл сам и содержит этот порядок.
- `git diff --check` чистый.
