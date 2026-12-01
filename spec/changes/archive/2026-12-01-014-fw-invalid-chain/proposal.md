# 014-fw-invalid-chain: цепочка drop invalid

Статус: archived

## Зачем

На anna два ранних drop `connection-state=invalid` стоят отдельными
правилами и режут разный трафик. Input смотрит только
`in-interface-list=list-drop-invalid-connections` (в списке один член,
`wan A`). Forward режет invalid со всех интерфейсов, кроме назначения
из `alist-fw-vpn-subnets`.

Оба входа собираются в одну цепочку с одним drop и одним префиксом
лога. Условие входа одно: invalid с интерфейса из
`list-drop-invalid-connections`. Исключение по VPN-списку снимается.
Состав списка не меняется.

## Что меняется

- Только anna, `/ip firewall filter`.
- Два drop comment `Drop Invalid Connections (HIGH PRIORITY RULE)`
  снимаются. На их месте, в начале filter, встаёт блок
  `chain-drop-invalid`: jump из `input`, jump из `forward`, drop,
  `return`.
- Оба jump: `connection-state=invalid` и
  `in-interface-list=list-drop-invalid-connections`. Матчера
  `dst-address-list` по `alist-fw-vpn-subnets` нет.
- Drop в теле: `log=yes`, `log-prefix="#DROP INVLD"`. Старых префиксов
  `#DROP INVLD(input)` и `#DROP INVLD(forward)` нет.
- Сразу после `return` остаётся accept forward comment
  `Accept Related or Established Connections (HIGH PRIORITY RULE)`.
- Запись на anna входит в шаги. После неё `doBackup` отдаёт снимок
  в прокси-репо, и приёмка идёт по этому снимку. Агент сам
  `src/config/*.safe.rsc` не правит.

## Вне рамок

- Состав `list-drop-invalid-connections`: член по-прежнему только
  `wan A`.
- Accept discovery UDP/5678, оба forward comment `VPN`, CAPsMAN,
  bogon, blacklist, port-scan, DUMMY, `Accept New Connections`.
- `chain-router-services-lan`, `chain-detect-icmp-flood`,
  `chain-ssh-staged-control`, `chain-winbox-staged-control`,
  `chain-docker-gw-transit`, `chain-containers-access`.
- NAT, mangle, address-list кроме чтения состава
  `list-drop-invalid-connections`.
- chr и остальные устройства.

## Затрагиваемые capabilities

- `firewall-invalid` — см. [`specs/firewall-invalid/spec.md`](specs/firewall-invalid/spec.md).
- `firewall-vpn` — см. [`specs/firewall-vpn/spec.md`](specs/firewall-vpn/spec.md).

## Критерии приёмки

- [x] В начале filter anna четыре правила подряд: jump `input`
  в `chain-drop-invalid`, jump `forward` в ту же цепочку, drop этой
  цепочки, `return`. Сразу после `return` стоит accept forward
  `connection-state=established,related`. Старых drop с префиксами
  `#DROP INVLD(input)` и `#DROP INVLD(forward)` нет.
  Проверка: полный список filter в снимке после `doBackup`.
- [x] Оба jump имеют `connection-state=invalid` и
  `in-interface-list=list-drop-invalid-connections` и не ссылаются на
  `alist-fw-vpn-subnets`. Drop имеет `log=yes` и
  `log-prefix="#DROP INVLD"`. `return` последний в цепочке. В списке
  интерфейсов по-прежнему только `wan A`.
  Проверка: filter и interface list member в снимке.
- [x] В design назван путь до и после для invalid input с `wan A`,
  invalid input не с `wan A`, invalid forward с `wan A` (включая
  назначение из `alist-fw-vpn-subnets`) и invalid forward не с `wan A`.
  Названы правила непосредственно до блока и сразу после него.
  Проверка: сверка design со снимком.
- [x] Оба forward comment `VPN` и nat туннеля по-прежнему ссылаются на
  `alist-fw-vpn-subnets`. Цепочки LAN, ICMP, SSH, Winbox и docker
  не разрезаны.
  Проверка: filter и nat в снимке.
- [x] Агент не менял `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config`. Снимок после `doBackup`
  может отличаться от HEAD: это приёмка через прокси-репо, не правка
  агента.
- [x] `git diff --check` без замечаний по файлам изменения в `spec/`
  и по прочим путям, которые правил агент. Trailing whitespace и CRLF
  в пришедшем `src/config/*.safe.rsc` критерий не проваливают: агент
  export не нормализует.

## Открытые вопросы

- Нет.
