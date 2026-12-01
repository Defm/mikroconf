# 014-fw-invalid-chain: шаги

## 1. Замена ранних drop invalid

- [x] 1.1 На anna снять два drop comment
  `Drop Invalid Connections (HIGH PRIORITY RULE)`. На их месте, в начале
  `/ip firewall filter`, поставить блок `chain-drop-invalid` в порядке
  из design: jump `input`, jump `forward`, drop с
  `log-prefix="#DROP INVLD"`, `return`. Оба jump смотрят
  `connection-state=invalid` и
  `in-interface-list=list-drop-invalid-connections`. Матчера
  `alist-fw-vpn-subnets` в блоке нет. Состав списка не менять. Accept
  discovery, forward `VPN`, CAPsMAN, bogon и остальные цепочки не
  двигать. Правила не выключать. `add` без `place-before` не делать:
  якорь — accept forward established/related, который должен стоять
  сразу после `return`.
  Проверка: print filter от начала до accept established/related.
  Четыре правила блока подряд, старых префиксов
  `#DROP INVLD(input)` и `#DROP INVLD(forward)` нет, в списке
  интерфейсов только `wan A`.
  Требует подтверждения: запись `/ip firewall filter` на anna.

## 2. Приёмка по снимку

- [x] 2.1 После шага 1.1 запустить `doBackup` и сверить пришедший снимок
  с design: порядок блока, матчеры jump, префикс `#DROP INVLD`, сосед
  сразу после `return`, путь invalid с `wan A` и не с `wan A`, оба
  forward `VPN` и nat по `alist-fw-vpn-subnets`, целые цепочки LAN,
  ICMP, SSH, Winbox и docker. Без этой записи снимок нечего принимать.
  Агент не правит `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config` не показывает правку
  `*.safe.rsc` от агента. В снимке критерии proposal выполнены.
  Требует подтверждения: `doBackup` на anna и чтение пришедшего снимка.

## 3. Локальная проверка spec

- [x] 3.1 `git diff --check` по файлам изменения в `spec/` и по прочим
  путям, которые правил агент. Запустить `./tools/check-repository.sh`.
  Trailing whitespace и CRLF пришедшего `src/config/*.safe.rsc`
  критерий не проваливают.
  Проверка: `git diff --check -- spec/changes/014-fw-invalid-chain/`
  без замечаний. `./tools/check-repository.sh` без ошибок по файлам
  этого изменения.
