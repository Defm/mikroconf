---
name: Invalid drop chain
overview: "На anna два ранних drop invalid собираются в цепочку chain-drop-invalid. Оба jump смотрят только list-drop-invalid-connections (wan A). Исключение alist-fw-vpn-subnets снимается. В теле один drop с префиксом #DROP INVLD."
todos:
  - id: replace-invalid-block
    content: 1.1 На anna заменить два drop invalid блоком chain-drop-invalid в начале filter
    status: completed
  - id: dobackup
    content: 2.1 doBackup и сверка снимка с design
    status: completed
  - id: spec-check
    content: 3.1 git diff --check и ./tools/check-repository.sh по файлам изменения
    status: completed
isProject: false
---

# 014-fw-invalid-chain

Статус `verified`. Запись на anna и `doBackup` выполнены, приёмка по снимку прокси-репо. Файлы лежат в [`spec/changes/014-fw-invalid-chain/`](spec/changes/014-fw-invalid-chain/). Агент сам не правит `src/config/*.safe.rsc`.

## Зачем

Два ранних drop `connection-state=invalid` режут разный трафик. Input смотрит только `list-drop-invalid-connections` (член `wan A`). Forward режет invalid со всех интерфейсов, кроме назначения из `alist-fw-vpn-subnets`.

Оба входа собираются в одну цепочку с одним drop и префиксом `#DROP INVLD`. Условие входа одно: invalid с интерфейса из этого списка. Состав списка не меняется.

## Что меняется

- Только anna, `/ip firewall filter`.
- Снять два drop comment `Drop Invalid Connections (HIGH PRIORITY RULE)`.
- В начале filter поставить блок: jump `input`, jump `forward`, drop `chain-drop-invalid` с `log-prefix="#DROP INVLD"`, `return`.
- Оба jump: `connection-state=invalid` и `in-interface-list=list-drop-invalid-connections`. Матчера `alist-fw-vpn-subnets` нет.
- Сразу после `return` остаётся accept forward established/related.
- `add` без `place-before` запрещён. Якорь — этот accept.
- Два jump стоят подряд, тело начинается после второго. Это согласованное исключение: входов два, тело одно. `return` последний.
- После записи `doBackup`, приёмка по снимку прокси-репо.

## Путь

- Invalid input или forward с `wan A`, включая назначение из VPN-списка, режется в цепочке с префиксом `#DROP INVLD`.
- Invalid input не с `wan A` цепочка не забирает.
- Invalid forward не с `wan A` доходит до accept `VPN`, до discovery UDP broadcast 5678 или до `#DROP UNKNOWN (FWD)`.

## Вне рамок

Состав списка интерфейсов, discovery, forward `VPN`, CAPsMAN, bogon, `Accept New Connections`, прочие цепочки, NAT, mangle, chr.

## Критерии

- Четыре правила блока в начале filter, сразу после `return` — established forward. Старых префиксов нет.
- Оба jump без `alist-fw-vpn-subnets`. В списке только `wan A`.
- Design и снимок сходятся по путям invalid с `wan A` и не с `wan A`.
- Оба forward `VPN` и nat туннеля по-прежнему на `alist-fw-vpn-subnets`. Цепочки LAN, ICMP, SSH, Winbox и docker целы.
- Агент не правил `src/config/*.safe.rsc`. `git diff --check` чист по файлам, которые правил агент.
