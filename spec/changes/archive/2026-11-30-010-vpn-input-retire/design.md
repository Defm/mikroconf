# 010-vpn-input-retire: проектное решение

## Контекст

### Роли anna и chr

Один и тот же шаблон `chain-vpn-rules` стоит на обоих. На chr
`/interface l2tp-server server` включён, есть `tunnel-anna`, вход
UDP/1701 и IPSec осмыслен. На anna живой контур — клиент
`chr-tunnel` → `185.13.148.14`, user `vpn-remote-anna`. У
`/interface l2tp-server server` на anna в снимке только
`keepalive-timeout=disabled`, без `enabled=yes`. Peer и policy IPSec
выключены. Входной шаблон на anna — копия серверной роли, не путь
клиента.

### Блок filter на anna

Блок стоит в середине filter и идёт непрерывно. Сразу перед jump —
accept input comment `CAPsMAN`. Дальше jump `VPN Access` без порта и
интерфейса, пять accept и `return` с тем же comment. Сразу после
`return` два forward comment `VPN`: из локальных подсетей в
`alist-fw-vpn-subnets` и обратно.

Четыре accept тела, кроме UDP/1701, требуют
`src-address-list=alist-fw-vpn-server-addr`. Других ссылок на этот
список нет. `alist-fw-vpn-subnets` занят обоими forward, исключением
invalid на forward (`dst-address-list=!alist-fw-vpn-subnets`) и nat:
accept туннеля в srcnat и dstnat, masquerade на `wan A` с исключением
этого списка.

### Почему счётчики нулевые

Клиент шлёт на `dst-port=1701` сервера. Ответ приходит с порта 1701
на высокий локальный порт: у ответа `dst-port` уже не 1701. Accept
«L2TP tunnel» его не видит. IPSec-accept ждут источник из
`alist-fw-vpn-server-addr` при выключенных peer. Ответ клиента
забирает accept `connection-state=established,related`. Он стоит
далеко ниже: после SSH, loop, Winbox, PSD и highload, перед
финальными drop. Пока пакет до него доходит, он уже прошёл пустой
jump VPN.

Jump без матчера — налог на весь input. Established input тоже
заходит в цепочку и делает `return`, если его раньше не забрал
другой jump по порту.

### Что не путать с этим блоком

Два forward `VPN` и nat по `alist-fw-vpn-subnets` — путь данных через
туннель, не вход сервера. Их снимать вместе с input нельзя.

Перенос OSPF, MNDP и CAPsMAN в `chain-router-services-lan` не решает
эту проблему. Jump зонтика смотрит четыре моста. OSPF сидит на
`chr-tunnel`. Discovery смотрит `list-neighbors-lookup`, шире мостов.

`chain-detect-icmp-flood` — единственный accept ping, traceroute и
PMTU. Мёртвый только `return` после `drop protocol=icmp`.

Задержка списка Winbox с Wi-Fi PRIVATE идёт путём объявления capxl
через CAPsMAN forwarding, не из этого input-блока.

## Решение

1. Удалить jump, пять accept и `return`. Правило не выключать: выключенное
   остаётся в списке и держит имя цепочки.
2. Удалить обе записи `alist-fw-vpn-server-addr`. Подсетевой список
   не трогать.
3. Два forward `VPN` не сдвигать. После удаления они стоят сразу за
   accept CAPsMAN. Это соседство разных chain, разрыва чужого тела нет.
4. `chr-tunnel`, IPSec, nat и исключение invalid не менять.

Удаление из середины списка делается по этим правилам, без `add` в конец
filter.

### Путь трафика

До блока стоит accept CAPsMAN. После блока стоят два forward `VPN`.
После снятия они остаются соседями. Пакет input оба forward пропускает:
у них `chain=forward`.

- Обычный input, который раньше входил в `chain-vpn-rules` и делал
  `return`: DHCP, DNS, SSH, Winbox, established и прочие порты.
  После снятия jump нет, пакет идёт тем же следующим правилам input.
  Сосед до блока и сосед после него те же, только между ними больше
  нет тела VPN.
- Новый входящий UDP/1701, `ipsec-ah`, `ipsec-esp`, UDP/500 и UDP/4500.
  Раньше их принимало тело. После снятия своего accept нет. Пакет
  доходит до `#DROP UNKNOWN (INPUT)`, если к этому моменту он ещё
  не established и не related.
- Ответ `chr-tunnel`. Раньше и дальше его принимает established.
  В тело VPN он не попадал: `dst-port` ответа не 1701. Снятие блока
  этот путь не меняет.
- Forward между локальными подсетями и `alist-fw-vpn-subnets`. Оба
  accept остаются до чёрного списка, port-scanner и bogon. Исключение
  invalid для назначения из подсетевого списка остаётся.

## Отвергнутые альтернативы

- Снять ту же цепочку на chr. Там L2TP-сервер включён, вход нужен.
- Перенести OSPF, discovery и CAPsMAN в `chain-router-services-lan`.
  Jump зонтика смотрит четыре моста. OSPF сидит на `chr-tunnel`.
  Оператор этот перенос не взял.
- Снять `chain-detect-icmp-flood`. Это единственный accept ping,
  traceroute и PMTU на input.
- Ускорять список соседей Winbox. С Wi-Fi PRIVATE задержка идёт
  путём объявления capxl, не из drop anna. Оператор оставил этот путь
  как есть.
- Снять вместе с входом два forward `VPN`. Они раньше чёрного списка
  и bogon, а invalid на forward пускает назначение из
  `alist-fw-vpn-subnets`.
- Удалить выключенные IPSec peer. Оператор просил снять вход filter,
  не конфигурацию IPSec.
- Выключить правила вместо удаления. Выключенные строки остаются в
  списке и держат имя цепочки.

## Риски

- Включение IPSec или L2TP-сервера позже потребует вернуть accept.
  До этого новый входящий UDP/1701, UDP/500, UDP/4500, AH и ESP
  дойдёт до `#DROP UNKNOWN (INPUT)`. Проверка: в снимке peer
  по-прежнему выключены, сервер по-прежнему без отдельного включения.
- Ответ `chr-tunnel` зависит от accept established, который стоит
  ниже снятого блока. Проверка: это правило в снимке на прежнем месте,
  `chr-tunnel` включён.
- Приёмка без `doBackup` смотрит старый снимок. Шаг записи и шаг снимка
  разделены, оба с подтверждением.
