# 004-fw-router-services-fold: сервисы input и Winbox на anna

Статус: archived

## Зачем

На anna два стиля input стоят рядом. Зонтик `chain-router-services-lan` /
`chain-router-services-wan` принимает или режет по интерфейсу на jump.
DHCP, NTP, reverse-proxy и SMB живут отдельными цепочками с ограничением
внутри. Winbox принят в LAN-цепочке раньше бана, с `wan A` жёстко
отбрасывается, а `chain-winbox-staged-control` только копит стадии и делает
return.

Веб-прокси `/ip proxy` на tcp/8888 выключен по умолчанию, filter пускает его
только с `main-infrastructure-br`. Имена grafana/influx и адреса
`172.16.0.16/30` ни одним NAT-правилом не читаются.

## Что меняется

- Только anna. Filter, `/ip proxy`, `/ip service www-ssl`, DNS,
  address-list, адреса и мост `ip-mapping-br`.
- Winbox собирается в `chain-winbox-staged-control` по схеме SSH anna:
  jump `tcp/8291`, accept `alist-fw-winbox-allow`, drop бана, стадии
  5 с / 40 с / 3 мин / бан 1w3d, accept оставшихся. Дубли accept/drop
  снаружи цепочки снимаются.
- Статический allow: `192.168.90.0/24`, `192.168.80.0/24`,
  `192.168.168.0/24`. Гостевая, WAN и VPN идут через стадии.
- DHCP, NTP, SMB, reverse-proxy :443 и SNMP переезжают в
  `chain-router-services-lan`. Вход в эту цепочку — пакеты с четырёх
  мостов списка `list-router-input-services`: main, guest, docker,
  netinstall. С `wan A` в цепочку не попасть. Сейчас туда пускает только
  main. Отдельные `chain-dhcp-server`,
  `chain-ntp-server`, `chain-reverse-proxy`, `chain-smb-control` снимаются.
  Источник каждого сервиса остаётся прежним.
- Оба прежних input accept с `port=80` снимаются. Новый accept :80
  есть только в `chain-router-services-local` и только с `in-interface=lo`.
  С мостов tcp/80 по-прежнему доходит до `#DROP UNKNOWN (INPUT)`.
- `chain-router-services-wan` и jump в неё снимаются: после ухода Winbox
  в цепочке не остаётся правил.
- WebFig: запись `/ip reverse-proxy` `sni=webfig.anna.home` на
  `192.168.90.1:80`, сертификат `C.anna.proxy@CHR`, comment
  `https://webfig.anna.home`. Клиенты идут
  существующим accept :443 с `192.168.90.0/24`. Внутренняя нога
  принимается только с `lo`. Прямой :4443 для LAN не открывается.
- Служба `/ip service www-ssl` включена, сертификат `C.anna.proxy@CHR`.
  Filter accept tcp/4443 не добавляется.
- Веб-прокси упраздняется: access-правила снимаются, `/ip proxy`
  выключается, filter tcp/8888 снимается. Вместе уходят связанные DNS,
  forwarder `Blackhole`, четыре пустых `alist-nat-grafana-*` /
  `alist-nat-influxdb-*`, адреса на `ip-mapping-br`, сам мост и запись
  `/30` в local-subnets. NAT-правил под эти имена нет.

## Вне рамок

- Filter, DNS и листы на chr, включая четыре таких же пустых листа и
  www/SCEP на порту 8888.
- Сравнение SSH anna/chr в design не меняет `chain-ssh-staged-control`.
- Port-knock chr `30004`/`30005`/`3006`.
- ICMP `chain-detect-icmp-flood`, DUMMY passthrough, telnet-staged, FTP.
- MAC Winbox и `list-winbox-allowed`.
- Выключение службы `/ip service www`.
- Новая DNS-запись: `anna.home` уже с `match-subdomain=yes`.
- `minialx.home`, `nas.home`, bogon `172.16.0.0/12`, адрес `172.16.0.10`
  в скрипте, сами листы `alist-fw-local-subnets` и
  `alist-nat-local-subnets` кроме одной записи `/30`.
- Правка `src/config/*.safe.rsc` агентом.
- Широкий accept tcp/4443 до отдельного наблюдения и согласия.

## Затрагиваемые capabilities

- `firewall-input-services` — см. [`specs/firewall-input-services/spec.md`](specs/firewall-input-services/spec.md).
- `firewall-smb` — см. [`specs/firewall-smb/spec.md`](specs/firewall-smb/spec.md).
- `firewall-winbox` — см. [`specs/firewall-winbox/spec.md`](specs/firewall-winbox/spec.md).
- `web-proxy` — см. [`specs/web-proxy/spec.md`](specs/web-proxy/spec.md).

## Критерии приёмки

- [x] Winbox input только через `chain-winbox-staged-control` со схемой SSH:
  allow, бан, стадии 5 с / 40 с / 3 мин / 1w3d, accept оставшихся.
  Проверка: полный `/ip firewall filter print` на anna.
- [x] В `alist-fw-winbox-allow` ровно три сети: `192.168.90.0/24`,
  `192.168.80.0/24`, `192.168.168.0/24`. Гостевой `192.168.98.0/24` нет.
  Проверка: `/ip firewall address-list print where list=alist-fw-winbox-allow`.
- [x] Нет accept/drop Winbox вне этой цепочки, включая
  `chain-router-services-lan`, `chain-router-services-wan` и drop по
  `alist-fw-winbox-ban` на input/forward.
  Проверка: `print where dst-port=8291` и `print where src-address-list=alist-fw-winbox-ban`.
- [x] DHCP, NTP, SMB :445, reverse-proxy :443 и SNMP приняты внутри
  `chain-router-services-lan`. Прежних четырёх цепочек и jump в них нет.
  Проверка: полный `print` filter.
- [x] Нет цепочки `chain-router-services-wan` и jump в неё. Accept
  tcp/80 есть только в `chain-router-services-local` при `in-interface=lo`.
  Проверка: `print where jump-target=chain-router-services-wan` и
  `print where dst-port=80`.
- [x] С `192.168.90.0/24` открываются прежние `https://*.anna.home` и
  `https://webfig.anna.home`. Запись reverse-proxy:
  `sni=webfig.anna.home`, `192.168.90.1:80`, сертификат
  `C.anna.proxy@CHR`, comment `https://webfig.anna.home`.
  Прямой `http://192.168.90.1` с моста не открывается.
  Проверка: `/ip reverse-proxy print` и разовый HTTPS с LAN.
- [x] Нет access-правил `/ip proxy`, прокси выключен, нет filter tcp/8888.
  Нет перечисленных DNS, forwarder `Blackhole`, четырёх address-list,
  адресов `172.16.0.16/30` и `172.16.0.17/30`, моста `ip-mapping-br`.
  `minialx.home` и `nas.home` на месте.
  Проверка: соответствующие `print` на anna.
- [x] Для каждого remove/modify filter есть строка traffic-destiny в design.
  Проверка: сверка design с выполненными шагами.
- [x] Агент не менял `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config`.
- [x] `git diff --check` без замечаний. `./tools/check-repository.sh`
  может сообщать только заранее принятое замечание: возможный секрет
  типа literal credential в `src/scripts/doPerfectRestore.rsc.txt`.
  Оператор принял его 2026-11-25, файл вне этого изменения.

## Открытые вопросы

- Живой сертификат `C.anna.proxy@CHR` в снимке не проверялся. Скрипт выпуска
  задаёт SAN `*.anna.home`. До записи reverse-proxy оператор подтверждает,
  что сертификат покрывает `webfig.anna.home`.
- Hairpin на :4443 закрыт переносом бэкенда на HTTP `www` и цепочкой
  `lo`. Узкий accept :4443 не добавляется.
