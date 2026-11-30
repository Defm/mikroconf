# 004-fw-router-services-fold: задачи

## 1. Winbox по схеме SSH

- [x] 1.1 Создать `alist-fw-winbox-allow` и три статические записи:
  `192.168.90.0/24`, `192.168.80.0/24`, `192.168.168.0/24`.
  Проверка: `print where list=alist-fw-winbox-allow` показывает ровно эти три адреса.
  Требует подтверждения: запись на anna.

- [x] 1.2 Переписать `chain-winbox-staged-control` по SSH и поставить на jump
  `protocol=tcp dst-port=8291`. Тело: accept allow, drop ban, стадии
  5 с / 40 с / 3 мин / бан 1w3d с `connection-state=new` и без `dst-port`,
  accept оставшихся. Старый return снять.
  Проверка: полный `print` filter, блок цепочки непрерывный.
  Требует подтверждения: запись на anna.

- [x] 1.3 Снять accept Winbox из `chain-router-services-lan`, drop Winbox из
  `chain-router-services-wan` и drop по `alist-fw-winbox-ban` на input и forward.
  Проверка: с main Winbox открывается. `print where dst-port=8291` не показывает
  accept/drop вне staged-цепочки.
  Требует подтверждения: запись на anna.

## 2. Зонтик сервисов

- [x] 2.1 Расширить jump `chain-router-services-lan` на
  `list-router-input-services` и перенести в неё accept DHCP, NTP,
  reverse-proxy :443, SMB :445 и SNMP с прежними матчерами и comment.
  Снять jump и тела `chain-dhcp-server`, `chain-ntp-server`,
  `chain-reverse-proxy`, `chain-smb-control`. Конец зонтика — return.
  Проверка: полный `print`. DHCP с guest и :443 с `192.168.90.0/24` живы.
  Требует подтверждения: запись на anna.

- [x] 2.2 Снять оба input accept с `port=80`: «Self fetch requests» и WEB
  в LAN-цепочке. Новое правило :80 не добавлять.
  Проверка: `print where port=80` пуст. Установленный fetch роутера,
  уже established, не обязателен к повтору в этом шаге.
  Требует подтверждения: запись на anna.

- [x] 2.3 Снять jump и остаток `chain-router-services-wan`.
  Проверка: `print where chain=chain-router-services-wan` и
  `jump-target=chain-router-services-wan` пусты.
  Требует подтверждения: запись на anna.

## 3. WebFig на :443

- [x] 3.1 До записи получить подтверждение, что сертификат
  `C.anna.proxy@CHR` покрывает `webfig.anna.home`.
  Проверка: явное «да» оператора в чате. Без него шаг 3.2 не начинать.
  Требует подтверждения: сертификат на anna.

- [x] 3.2 Добавить `/ip reverse-proxy`: `sni=webfig.anna.home`,
  адрес `192.168.90.1`, порт `4443`, сертификат `C.anna.proxy@CHR`,
  comment `https://webfig.anna.home` по образцу остальных SNI.
  Проверка: `print` записи. Отдельной DNS-записи нет.
  Требует подтверждения: запись на anna.

- [x] 3.3 Открыть `https://webfig.anna.home` и один прежний SNI
  с `192.168.90.0/24`. Если бэкенд :4443 падает в
  `#DROP UNKNOWN (INPUT)`, остановиться, записать src и не добавлять accept.
  Проверка: страница WebFig или запись лога с src. Секреты в чат не писать.
  Требует подтверждения: чтение anna и пробный HTTPS.

- [x] 3.4 Внутренний бэкенд WebFig перевести на HTTP `www`. Цепочка
  `chain-router-services-local`: jump из input только при
  `in-interface=lo`, перед `#DROP UNKNOWN (INPUT)`; внутри accept
  `tcp dst-port=80 in-interface=lo` и return. У записи
  `webfig.anna.home` порт `80`. Accept :80 с мостов не добавлять.
  Проверка: `https://webfig.anna.home` открывается. Прямой
  `http://192.168.90.1` с моста не открывается.
  Требует подтверждения: запись на anna.

## 4. Снятие веб-прокси

- [x] 4.1 Удалить оба `/ip proxy access`, выключить `/ip proxy`, снять
  filter accept и drop tcp/8888.
  Проверка: access пуст, `enabled=no`, `print where dst-port=8888` пуст.
  Требует подтверждения: запись на anna.

- [x] 4.2 Удалить DNS `grafana`, `grafana.home`, `grafanasvc.home`,
  `influxdb`, `influxdb.home`, `influxdbsvc.home`, forwarder `Blackhole`,
  четыре листа `alist-nat-grafana-*` и `alist-nat-influxdb-*`, запись
  `172.16.0.16/30` из `alist-fw-local-subnets` и `alist-nat-local-subnets`,
  адреса `.16` и `.17`, членство `ip-mapping-br` в `list-trusted` и сам мост.
  Проверка: перечисленные `print` пусты. `minialx.home` и `nas.home` на месте.
  NAT-правило под эти имена не удалялось, потому что его не было.
  Требует подтверждения: запись на anna.

## 5. Приёмка в репозитории

- [x] 5.1 Прогнать `./tools/check-repository.sh` и `git diff --check`.
  Проверка: `git diff --check` без замечаний. `git status` по `src/config`
  не показывает правку `*.safe.rsc` от агента. Единственная ошибка
  `./tools/check-repository.sh` — возможный секрет типа literal credential
  в `src/scripts/doPerfectRestore.rsc.txt`. Оператор 2026-11-25 принял
  этот пункт: файл вне изменения 004, строку не цитировать.
