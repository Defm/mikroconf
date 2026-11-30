---
name: DNS LAN redirect
overview: "SDD 009 approved: на anna снять chain-dns-amp-attack, принять DNS и mDNS в chain-router-services-lan и включить redirect порта 53 с четырёх мостов отдельной цепочкой dstnat."
todos:
  - id: accept-dns
    content: 1.1 На anna принять UDP/53, TCP/53 и UDP/5353 в chain-router-services-lan перед return
    status: completed
  - id: remove-amp
    content: 2.1 Снять chain-dns-amp-attack и списки alist-fw-dns-allow и alist-fw-dns-amp-ban на anna
    status: completed
  - id: nat-redirect
    content: 3.1 Поставить chain-dns-redirect после ALICE и удалить выключенные redirect
    status: completed
  - id: dobackup
    content: 4.1 doBackup, снимок приходит через прокси-репо
    status: completed
  - id: check-path
    content: 5.1 Сверить путь из design.md со снимком и пройти git diff --check
    status: completed
isProject: false
---

# 009-dns-lan-redirect

Статус `verified`. Запись на anna входит в шаги 1–4 и требует отдельного подтверждения. Агент сам не правит `src/config/*.safe.rsc`. Файлы лежат в `spec/changes/009-dns-lan-redirect/`.

## Зачем

Гостевой DNS `77.88.8.7` не попадает на резолвер anna: два redirect порта 53 выключены. UDP/53 принимает `chain-dns-amp-attack`, TCP/53 доходит до `#DROP UNKNOWN (INPUT)`. Цепочка amp ещё и банит чужой источник на 10 часов.

## Что меняется

- Только anna. Снять `chain-dns-amp-attack`, `alist-fw-dns-allow` и `alist-fw-dns-amp-ban`. chr и capability `dns-amp` не трогать.
- В `chain-router-services-lan` перед `return` добавить UDP/53, TCP/53 и UDP/5353 по схеме DHCP: `dst-port`, без исключения гостя и без address-list. Comment `DNS clients to server` и `mDNS clients to server`.
- Сначала эти accept, потом снятие amp, потом redirect. Иначе TCP/53 снова падает в финальный drop.
- Удалить два выключенных redirect. Сразу после ALICE и до jump `masq-docker-chain` поставить `chain-dns-redirect`: один jump с `list-router-input-services`, redirect UDP/53, redirect TCP/53, `return`. Исключения адреса нет. `wan A` не входит.
- После записи `doBackup`. Снимок приходит через прокси-репо.

## Вне рамок

DHCP гостя не меняется. tcp/443, SMB, SNMP, www-ssl и бан на 10 часов не переносятся. ALICE остаётся выше jump. 008 и loop-блок не двигаются.

## Критерии приёмки

- В снимке нет amp на anna и нет двух её списков.
- Три новых accept стоят в теле зонтика перед `return`, блок непрерывен.
- Блок redirect непрерывен между ALICE и `masq-docker-chain`, старых выключенных redirect нет.
- Путь в `design.md` сходится со снимком. UDP/TCP 53 с четырёх мостов не доходят до `#DROP UNKNOWN (INPUT)`.
- Агент не правил `src/config/*.safe.rsc`.
- `git diff --check` без замечаний.
