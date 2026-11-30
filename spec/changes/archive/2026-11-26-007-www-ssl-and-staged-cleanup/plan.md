---
name: 007 www-ssl cleanup
overview: "SDD 007 approved: записать на anna www-ssl tcp/4443 в зонтике без гостя, убрать лишние матчеры и снять цепочки telnet и RDP. Приёмка по снимку, который после этой записи приходит через прокси-репо."
todos:
  - id: 1-1-umbrella
    content: 1.1 Поправить матчеры зонтика, вставить tcp/4443 перед return, привести comment (запись anna)
    status: completed
  - id: 2-1-telnet
    content: "2.1 Снять telnet: jump, тело, списки и drop бана (запись anna)"
    status: completed
  - id: 2-2-rdp
    content: "2.2 Снять RDP: jump, тело и списки (запись anna)"
    status: completed
  - id: 3-1-snapshot
    content: 3.1 После записи на anna и doBackup сверить снимок прокси-репо и git diff --check
    status: completed
isProject: false
---

# 007-www-ssl-and-staged-cleanup

Статус `approved`. Запись на anna входит в задачу: шаги 1.1, 2.1 и 2.2 меняют filter, затем `doBackup`. Критерий приёмки закрывается снимком, который после этой записи приходит через прокси-репо. Без записи на anna снимок не меняется и принимать нечего. Агент сам не правит `src/config/*.safe.rsc`. Файлы черновика лежат в `spec/changes/007-www-ssl-and-staged-cleanup/`.

## Зачем

В `chain-router-services-lan` DHCP и NTP повторяют interface-list jump, а SNMP с `port=161` принимает и исходный порт. `www-ssl` на tcp/4443 включена, filter её не пускает. Telnet и RDP staged-цепочки снимаются.

## Что меняется

- У DHCP и NTP снять внутренний `in-interface-list`. У SNMP поставить `dst-port=161` и `in-interface=!guest-infrastructure-br`. Сужение до main не используется: jump уже оставляет четыре моста.
- tcp/443, tcp/445 и новый tcp/4443 матчить тем же `in-interface=!guest-infrastructure-br`, без адреса источника. `alist-fw-smb-allow` снять. Accept 4443 вставить перед `return` через `place-before`.
- Comment accept: `<service> clients to server`. У SNMP, reverse-proxy, SMB и www-ssl постфикс ` (w/o guest)`. Comment SNMP — `SNMP clients to server (w/o guest)`.
- Снять telnet: jump, тело, списки, drop бана на input и forward. Политики групп не трогать.
- Снять RDP: jump из forward, тело, списки, включая `192.168.168.160/28`.
- Сначала запись на anna, затем `doBackup`. Приёмка по пришедшему снимку прокси-репо. Блок не в конец списка и не разрезает SSH, Winbox, VPN, FTP, ICMP.

## Вне рамок

- Сертификат с IP. `available-from` www-ssl и reverse-proxy. `chain-router-services-local`. Комментарии других цепочек. `006-container-http-doors`, chr.

## Критерии приёмки

- Блок зонтика непрерывен, 4443 перед `return`.
- Матчеры и шесть comment как в proposal.
- Нет telnet и RDP цепочек, jump и их списков. Соседние цепочки целы.
- В design назван путь до и после, включая правила рядом с блоком.
- `git diff --check` чистый. Агент не правил `*.safe.rsc`.

## Открытые вопросы

- Нет.
