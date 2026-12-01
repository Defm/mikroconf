# firewall-vpn: дельта

## MODIFIED Requirements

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
