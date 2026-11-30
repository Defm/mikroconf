# 011-ftp-brute-retire: задачи

## 1. Снятие FTP brute и службы

- [x] 1.1 На anna удалить три правила filter с comment
  `drop ftp brute forcers`. Удалить записи `alist-fw-ftp-block`.
  Выполнить `/ip service set ftp disabled=yes`. Соседей forward `VPN`
  и jump LAN не двигать. Правила не выключать и не дописывать замену
  в конец filter.
  Проверка: print filter вокруг бывшего блока, print address-list,
  print `/ip service` где name=ftp. Сосед до блока — второй forward
  comment `VPN`, сосед после — jump `Allow router services on the lan`.
  Цепочки LAN, ICMP, SSH и Winbox не разрезаны. ftp `disabled=yes`.
  Требует подтверждения: запись filter, address-list и `/ip service`
  на anna.

## 2. Приёмка по снимку

- [x] 2.1 После шага 1.1 запустить `doBackup` и сверить пришедший
  снимок с design: путь нового TCP/21, путь output `530`, соседи
  forward `VPN` и jump LAN, `ftp disabled=yes`, нет
  `alist-fw-ftp-block`. Агент не правит `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config` не показывает правку
  `*.safe.rsc` от агента. В снимке нет comment `drop ftp brute forcers`
  и нет `alist-fw-ftp-block`. Есть выключенный ftp. Jump LAN и оба
  forward `VPN` на месте.
  Требует подтверждения: `doBackup` на anna и чтение пришедшего снимка.

## 3. Локальная проверка spec

- [x] 3.1 `git diff --check` по файлам изменения в `spec/` и по прочим
  путям, которые правил агент. Trailing whitespace и CRLF пришедшего
  `src/config/*.safe.rsc` критерий не проваливают.
  Проверка: `git diff --check -- spec/changes/011-ftp-brute-retire/`.
