# firewall-vpn

Вход VPN на anna и chr: роли разные. На anna нет input-цепочки
`chain-vpn-rules`; живой туннель — L2TP-клиент `chr-tunnel`. На chr
L2TP-сервер включён, `chain-vpn-rules` остаётся.

## Requirements

### Requirement: Нет input chain-vpn-rules на anna

На anna нет цепочки `chain-vpn-rules` и jump в неё из `input`.
Нет accept UDP/1701, `ipsec-ah`, `ipsec-esp`, UDP/500 и UDP/4500,
которые стояли в этом теле. Блок снят из середины filter. Сразу перед
бывшим местом блока остаётся accept input comment `CAPsMAN`. Сразу
после него остаётся первый forward comment `VPN`. Между этими соседями
нет правил снятой цепочки. Цепочки `chain-router-services-lan`,
`chain-detect-icmp-flood`, `chain-ssh-staged-control` и
`chain-winbox-staged-control` не разрезаны.

#### Scenario: Цепочки нет

- WHEN проверяют filter на anna
- THEN нет правил с `chain=chain-vpn-rules`
- AND нет jump с `jump-target=chain-vpn-rules`

#### Scenario: Соседи блока

- WHEN смотрят полный список filter
- THEN сразу после accept CAPsMAN стоит первый forward comment `VPN`
- AND второй forward comment `VPN` стоит следом
- AND цепочки LAN, ICMP, SSH и Winbox идут непрерывно

#### Scenario: Входящий VPN на роутер

- WHEN новый UDP/1701, `ipsec-ah`, `ipsec-esp`, UDP/500 или UDP/4500
  приходит на anna и соединение ещё не established и не related
- THEN своего accept у пакета нет
- AND пакет доходит до `#DROP UNKNOWN (INPUT)`

#### Scenario: Ответ chr-tunnel

- WHEN ответ L2TP-клиента `chr-tunnel` приходит на anna
- THEN его принимает accept `connection-state=established,related`
- AND этот accept стоит после бывшего места блока VPN и до
  `#DROP UNKNOWN (INPUT)`

### Requirement: Подсетевой VPN-список остаётся

`alist-fw-vpn-server-addr` на anna снят. `alist-fw-vpn-subnets`
остаётся. Им пользуются оба forward comment `VPN` и nat туннеля.
Запись, которая была в обоих списках, остаётся в
`alist-fw-vpn-subnets`. Ранний drop invalid больше не исключает
назначение из этого списка: в `chain-drop-invalid` нет матчера
`dst-address-list` по `alist-fw-vpn-subnets`.

#### Scenario: Списка серверов нет

- WHEN проверяют address-list на anna
- THEN записей `alist-fw-vpn-server-addr` нет
- AND `alist-fw-vpn-subnets` на месте

#### Scenario: Forward и NAT

- WHEN смотрят filter и nat
- THEN оба forward comment `VPN` ссылаются на `alist-fw-vpn-subnets`
- AND nat туннеля ссылается на тот же список
- AND ни jump, ни drop `chain-drop-invalid` не ссылаются на
  `alist-fw-vpn-subnets`

### Requirement: Клиент туннеля и выключенный IPSec не меняются

`chr-tunnel` остаётся включённым L2TP-клиентом. IPSec peer и policy
остаются выключенными. Команды этого изменения их не редактируют.
На chr L2TP-сервер включён, цепочка `chain-vpn-rules` остаётся:
роли anna и chr разные, снятие на anna не копируется на chr.

#### Scenario: Туннель и IPSec

- WHEN смотрят interface и ipsec на anna
- THEN `chr-tunnel` включён
- AND IPSec peer выключены

#### Scenario: CHR не трогают

- WHEN проверяют filter на chr
- THEN jump и тело `chain-vpn-rules` на месте
- AND L2TP-сервер остаётся включённым
