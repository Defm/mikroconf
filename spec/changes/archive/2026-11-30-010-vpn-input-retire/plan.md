---
name: VPN input retire
overview: "SDD 010 draft: на anna снять input chain-vpn-rules и alist-fw-vpn-server-addr. На chr цепочка остаётся. Forward, NAT, chr-tunnel и выключенный IPSec на anna не трогать."
todos:
  - id: remove-vpn-input
    content: 1.1 На anna удалить chain-vpn-rules и alist-fw-vpn-server-addr. Forward и NAT не двигать
    status: completed
  - id: dobackup
    content: 2.1 doBackup и сверка снимка с design
    status: completed
  - id: check-criterion
    content: 3.1 Уточнить критерий git diff --check для export RouterOS
    status: completed
isProject: false
---

# 010-vpn-input-retire

Статус `verified`. Запись на anna выполнена; приёмка по снимку прокси-репо. Агент сам не правит `src/config/*.safe.rsc`. Файлы лежат в [`spec/changes/010-vpn-input-retire/`](spec/changes/010-vpn-input-retire/).

## Проблематика (повторный разбор)

| Кандидат | Вердикт |
| --- | --- |
| Input `chain-vpn-rules` на anna | Мёртвый серверный шаблон на клиенте. Jump без матчера — налог на весь input. Это 010. |
| Та же цепочка на chr | Живая: L2TP-сервер `enabled=yes`. Вне рамок. |
| Forward/NAT `alist-fw-vpn-subnets` | Путь данных туннеля. Не снимать вместе с input. |
| Перенос OSPF/MNDP/CAPsMAN в LAN-зонтик | Не подходит: jump зонтика только на четыре моста, OSPF на `chr-tunnel`. |
| `chain-detect-icmp-flood` | Нужна; мёртв только `return` после drop. |
| Соседи Winbox с Wi-Fi PRIVATE | Путь объявления capxl / CAPsMAN forwarding, не этот блок. |

Почему нулевые счётчики: accept ждут `dst-port=1701` и IPSec с address-list; ответ клиента идёт на высокий локальный порт и попадает в late established. IPSec peer выключены.

## Что меняется

- Только anna. Удалить jump `VPN Access`, пять accept и `return`. Не выключать, не дописывать в конец.
- Удалить `alist-fw-vpn-server-addr`. `alist-fw-vpn-subnets` оставить.
- Forward comment `VPN` и nat не двигать. Соседи после снятия: CAPsMAN, затем forward `VPN`.
- После записи `doBackup` через прокси-репо.

## Критерии

- Нет `chain-vpn-rules` и jump на anna; на chr цепочка на месте.
- Нет `alist-fw-vpn-server-addr`; подсетевой список и forward/NAT живы.
- `chr-tunnel` включён, IPSec peer выключены.
- Design называет путь обычного input, входящего серверного VPN и ответа клиента.
- Агент не правил `src/config/*.safe.rsc`. `git diff --check` чист.
