---
name: 004 router services fold
overview: "Черновик SDD 004: на anna собрать input-сервисы в chain-router-services-lan, Winbox перевести на схему SSH, снять порт 80 и веб-прокси со висячими связями, опубликовать WebFig на webfig.anna.home."
todos:
  - id: 1-1-winbox-allow
    content: 1.1 Создать alist-fw-winbox-allow с тремя сетями (запись anna)
    status: completed
  - id: 1-2-winbox-chain
    content: 1.2 Переписать chain-winbox-staged-control по схеме SSH (запись anna)
    status: completed
  - id: 1-3-winbox-dupes
    content: 1.3 Снять дубли accept/drop Winbox вне цепочки (запись anna)
    status: completed
  - id: 2-1-fold-services
    content: 2.1 Перенести DHCP, NTP, SMB, :443 и SNMP в LAN-зонтик (запись anna)
    status: completed
  - id: 2-2-drop-port-80
    content: 2.2 Снять оба accept port=80 (запись anna)
    status: completed
  - id: 2-3-drop-wan-chain
    content: 2.3 Снять пустую chain-router-services-wan (запись anna)
    status: completed
  - id: 3-1-cert
    content: 3.1 Подтвердить SAN webfig.anna.home до записи
    status: completed
  - id: 3-2-webfig
    content: 3.2 Добавить reverse-proxy webfig.anna.home с comment https://webfig.anna.home (запись anna)
    status: completed
  - id: 3-3-webfig-smoke
    content: 3.3 Проверить HTTPS WebFig и не открывать :4443 вслепую
    status: completed
  - id: 3-4-webfig-www
    content: 3.4 Цепочка lo и бэкенд webfig на www:80 (запись anna)
    status: completed
  - id: 4-1-disable-proxy
    content: 4.1 Выключить /ip proxy и снять filter :8888 (запись anna)
    status: completed
  - id: 4-2-proxy-links
    content: 4.2 Снять DNS, листы, адреса и ip-mapping-br (запись anna)
    status: completed
  - id: 5-1-repo-check
    content: 5.1 git diff --check чистый; check-repository только с принятым замечанием в doPerfectRestore.rsc.txt
    status: completed
isProject: false
---

# 004-fw-router-services-fold

Статус spec: **verified** в [`spec/changes/004-fw-router-services-fold/`](spec/changes/004-fw-router-services-fold/). Запись на anna только после отдельного «да» на шаг.

## Зачем

Два стиля input на anna расходятся. Зонтик `chain-router-services-lan` / `wan` режет по интерфейсу на jump, а DHCP, NTP, reverse-proxy и SMB живут отдельными цепочками. Winbox принят в LAN-цепочке раньше бана, с `wan A` жёстко отбрасывается, staged-цепочка только копит стадии. Веб-прокси :8888 выключен, а имена grafana/influx и `172.16.0.16/30` ни одним NAT не читаются.

## Что меняется

Только anna.

- Winbox только в `chain-winbox-staged-control` по схеме SSH: jump `tcp/8291`, accept `alist-fw-winbox-allow`, drop бана, стадии 5 с / 40 с / 3 мин / бан 1w3d, accept оставшихся. Allow: `192.168.90.0/24`, `192.168.80.0/24`, `192.168.168.0/24`. Гостевая, WAN и VPN идут через стадии.
- DHCP, NTP, SMB :445, reverse-proxy :443 и SNMP переезжают в `chain-router-services-lan`. Вход в эту цепочку — пакеты с четырёх мостов списка `list-router-input-services`: main, guest, docker, netinstall. С `wan A` в цепочку не попасть. Сейчас туда пускает только main, поэтому после переноса DHCP с guest пропал бы. Старые четыре цепочки снимаются. У каждого сервиса внутри остаётся свой прежний фильтр источника. Если ни одно правило не подошло, пакет возвращается в input.
- Оба прежних accept `port=80` снимаются. Новый accept tcp/80 есть только в `chain-router-services-local` и только с `in-interface=lo`. `chain-router-services-wan` снимается как пустая.
- WebFig: `/ip reverse-proxy` `sni=webfig.anna.home` → `192.168.90.1:80`, сертификат `C.anna.proxy@CHR`, comment `https://webfig.anna.home`. Внутренний HTTP принимает только `chain-router-services-local` с `lo`. Прямой :4443 для LAN не открывать.
- Служба `/ip service www-ssl` включена, сертификат `C.anna.proxy@CHR`. Filter accept tcp/4443 не добавляется.
- Веб-прокси: access снять, `/ip proxy` выключить, filter :8888 снять. Снять DNS grafana/influx, forwarder `Blackhole`, четыре пустых листа, адреса `.16`/`.17`, мост `ip-mapping-br` и запись `/30` в local-subnets. `minialx.home` и `nas.home` не трогать.

## Вне рамок

chr целиком, включая www:8888 и пустые листы grafana/influx. SSH-цепочку не менять. ICMP, DUMMY, telnet-staged, FTP, MAC Winbox, выключение службы `www`. Агент не правит `src/config/*.safe.rsc`.

## Критерии приёмки

- Winbox только через staged-цепочку схемы SSH, в allow ровно три сети.
- Сервисы внутри LAN-зонтика, прежних четырёх цепочек нет. Accept tcp/80 есть только в `chain-router-services-local` при `in-interface=lo`. WAN-зонтика нет.
- `https://webfig.anna.home` и прежние SNI с `192.168.90.0/24` открываются.
- Прокси выключен, связи сняты, чужие DNS-имена целы.
- `git diff --check` чистый. `check-repository` падает только на замечании в `src/scripts/doPerfectRestore.rsc.txt`, которое оператор принял 2026-11-25. Судьба бана Winbox в design: tcp/8291 отбрасывается внутри цепочки, прежние drop без порта сняты.

## Открытые вопросы

- Оператор подтверждает, что сертификат `C.anna.proxy@CHR` покрывает `webfig.anna.home`, до шага 3.2.
- Узкий accept :4443 не добавлять, пока лог не покажет src hairpin и не будет отдельного «да».

## Дальше

Spec утверждена. Запись на anna начинается в Agent mode командой `/sdd-apply` и только на шагах с пометкой «Требует подтверждения».
