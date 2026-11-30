# 006-container-http-doors: задачи

## 1. TCP-NAT HTTP

- [x] 1.1 Снять dst-nat `comment=netro` (`192.168.90.1:7575`) и в
  `port-rdr-docker-chain` правила `9428` и `8428`. Записи
  `/ip reverse-proxy` не менять. Имя цепочки и comment её jump и return
  не менять. Удаление не разрезает `masq-docker-chain` и оставшийся блок
  `port-rdr-docker-chain`.
  Проверка: `print` nat без этих трёх TCP-правил. SNI netro, victoria
  и metrics на месте. Jump и return `port-rdr-docker-chain` на месте,
  между ними нет чужой цепочки.
  Требует подтверждения: запись на anna.

## 2. Syslog NAT

- [x] 2.1 У существующего dst-nat
  `comment=port-rdr-docker-chain-victorialogs-syslog` оставить цепочку
  `port-rdr-docker-chain`, этот comment и перевод UDP `514,5140` на
  `192.168.80.160`. Добавить `in-interface=main-infrastructure-br`
  командой `set`. Новую цепочку не создавать и comment не менять.
  Проверка: nat print показывает этот матчер и прежний comment. С guest
  и `wan A` правила нет. Записи `/ip reverse-proxy` для `514` и `5140`
  нет. Jump, это правило и return идут подряд.
  Требует подтверждения: запись на anna.

- [x] 2.2 У того же dst-nat сменить вход с `in-interface=main-infrastructure-br`
  на `in-interface-list=list-router-input-services` и
  `in-interface=!guest-infrastructure-br`. Comment правила становится
  `port-rdr-docker-chain-victorialogs-syslog (w/o guest)`. Цепочку, jump
  и return не переименовывать.
  Проверка: nat print. С main, docker и netinstall правило совпадает.
  С guest и `wan A` нет.
  Требует подтверждения: запись на anna.

- [x] 2.3 Снять `in-interface-list` с правила syslog. Поставить
  `in-interface-list=list-router-input-services` на jump
  `port-rdr-docker-chain` в `dstnat`. На правиле syslog оставить
  `in-interface=!guest-infrastructure-br` и comment
  `port-rdr-docker-chain-victorialogs-syslog (w/o guest)`.
  Проверка: nat print. Список есть у jump и нет у правила syslog.
  Требует подтверждения: запись на anna.

## 3. Прямой forward

- [x] 3.1 Снять четыре filter-правила
  `drop new forward to 192.168.80.0/24`. Завести непрерывную цепочку
  `chain-containers-access`: jump нового `forward` в список
  `alist-fw-containers` (`192.168.80.0/24`, одна запись), затем accept UDP `514,5140` с
  `connection-nat-state=dstnat`, accept пакета, у которого источник и
  назначение в списке контейнеров, затем drop
  `Prevent outer containers access` с `in-interface-list=all`, затем
  `return`. Правило `Accept New Connections` не менять. Подсеть в правилах filter
  буквально не писать. Jump не матчить по
  `out-interface=docker-infrastructure-br`.
  `remote=victoria.home` не менять. Netwatch `:9428`, socksify
  `192.168.80.2` и транзит byedpi не менять. Если к шагу известна живая
  закладка на прямой HTTP с main, остановиться до отдельного «да».
  Проверка: полный filter print. Jump, тело и return идут подряд, чужая
  цепочка не разрезана. Четырёх drop нет. С main
  `http://192.168.80.166:7575` не открывается, `https://netro.anna.home`
  открывается. Журнал роутера по-прежнему уходит на `victoria.home`.
  Запись на anna выполнена: цепочка стоит, четырёх drop нет, повторный
  add не делать. Проба с main без прокси: `https://netro.anna.home`
  ответил 200, `http://192.168.80.166:7575` оборвался по таймауту.
  Требует подтверждения: запись на anna.

- [x] 3.2 На capxl у action `VictoriaRemoteLog` сменить `remote` на
  `192.168.90.1`. Формат остаётся `cef`, порт — значение по умолчанию
  `514`. Встроенный action `remote` не менять. К `VictoriaRemoteSyslog`
  правил не добавлять. Сам action на capxl может быть пустым:
  `remote=victoria.home`, `remote-port=5140`,
  `remote-log-format=syslog`. На anna `remote` обоих action остаётся
  `victoria.home`.
  Проверка: print action на capxl и на anna. У `VictoriaRemoteLog` на
  capxl `remote=192.168.90.1` и `remote-log-format=cef`. Правил с
  `VictoriaRemoteSyslog` на capxl нет.
  Исправлено шагом 3.4: адрес с action снят, вместо него статическая DNS.
  Требует подтверждения: запись на capxl.

- [x] 3.3 Перенести блок `chain-containers-access` целиком и поставить
  его сразу перед `Jump to RFC SSH Chain`, после `DUMMY2`. Не вставлять
  внутрь чужой цепочки. `Accept New Connections` не менять.
  Проверка: filter print соседей. Перед блоком `DUMMY2`, сразу после
  `return` — jump SSH. До `Accept New Connections` остаётся запас правил.
  Требует подтверждения: запись на anna.

- [x] 3.4 На capxl вернуть `VictoriaRemoteLog` `remote=victoria.home`.
  Добавить статическую DNS `victoria.home` → `192.168.90.1`.
  Встроенный `remote` не менять. `VictoriaRemoteSyslog` на capxl остаётся
  пустым: `remote=victoria.home`, `remote-port=5140`,
  `remote-log-format=syslog`, правил нет. DNS anna не менять.
  Проверка: print action и `/ip dns static`. Имя `remote` снова
  `victoria.home`, формат `cef`. Статическая запись одна, адрес
  `192.168.90.1`. У `VictoriaRemoteSyslog` правил нет.
  Требует подтверждения: запись на capxl.

- [x] 3.5 У правила `Prevent outer containers access` сменить `action`
  с `drop` на `reject` с `reject-with=icmp-admin-prohibited`.
  `in-interface-list=all`, comment и место перед `return` не менять.
  Проверка: filter print этого правила. С main
  `http://192.168.80.166:7575` обрывается сразу, без таймаута.
  `https://netro.anna.home` по-прежнему открывается.
  Требует подтверждения: запись на anna.

- [x] 3.6 Снять рудимент `192.168.80.162`: запись `/ip reverse-proxy`
  `metrics.anna.home`, ARP, DHCP-lease и simple queue на этот адрес.
  Встроенный `/app` `victoria-metrics` выключить. `remove` и снятие
  `network` для builtin не проходят, свойство `network` остаётся.
  netro и Victoria в reverse-proxy не трогать.
  Проверка: объектов по адресу `192.168.80.162` нет, app выключен.
  `https://netro.anna.home` открывается.
  Требует подтверждения: запись на anna.

- [x] 3.7 Вариант 4: снять `Accept containers to containers`. Jump только
  с `list-containers-outer` (main, guest, netinstall, `wan A`).
  Непрерывность jump→тело→return сохранить.
  Проверка: второго accept нет; у jump есть outer in-list.
  Требует подтверждения: запись на anna.

- [x] 3.8 Jump только на interface-list: `in=list-containers-outer`,
  `out=list-containers-veth` (`byedpi-tunnel`, `veth-netronome`,
  `veth-victoria-logs`). Снять `dst-address-list` и удалить
  `alist-fw-containers`. Непрерывность сохранить.
  Проверка: у jump нет address-list; оба interface-list на месте;
  alist пуст/отсутствует.
  Требует подтверждения: запись на anna.

- [x] 3.9 Цепочка `chain-docker-gw-transit` сразу после `DUMMY2` и перед
  jump `chain-containers-access`. Jump: `connection-state=new`,
  `out-interface=docker-infrastructure-br`,
  `dst-address-list=!alist-fw-containers`. Список
  `alist-fw-containers` — одна запись `192.168.80.0/24`. В теле accept
  `comment=byedpi-tunnel` с `routing-mark=rmark-docker-redirect`, затем
  `return`. Jump контейнеров не менять.
  Проверка: filter print. Перед блоком `DUMMY2`, сразу после `return` —
  jump `chain-containers-access`. На jump транзита нет mark и нет
  in-interface-list.
  Требует подтверждения: запись на anna.

- [x] 3.10 У jump `chain-containers-access` поставить
  `out-interface=docker-infrastructure-br` и снять `out-interface-list`.
  Удалить `list-containers-veth`. Вход `list-containers-outer` и тело
  цепочки не менять.
  Проверка: filter print. У jump есть выход в бридж и нет veth-list.
  Перед ним `return` цепочки `chain-docker-gw-transit`.
  Требует подтверждения: запись на anna.

- [x] 3.11 Добавить `docker-infrastructure-br` в `list-containers-outer`.
  Jump и тело `chain-containers-access` не менять.
  Проверка: в списке main, guest, netinstall, `wan A` и docker.
  Требует подтверждения: запись на anna.

## 4. Проверка репозитория

- [x] 4.1 Прогнать `./tools/check-repository.sh` и `git diff --check`.
  Проверка: обе команды без замечаний. `git status` по `src/config` не
  показывает правку `*.safe.rsc` от агента.

- [x] 4.2 На anna и затем на capxl запустить `/system script run doBackup`.
  Файлы `src/config/*.safe.rsc` не писать. Дождаться снимков в прокси-репо.
  Проверка: сообщение `doBackup` об успехе на каждом устройстве. Пришедшие
  `anna.safe.rsc` и `capxl.safe.rsc` новее записи этого изменения.
  Требует подтверждения: `doBackup` на anna и на capxl.
