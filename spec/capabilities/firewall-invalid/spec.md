# firewall-invalid

Ранний drop `connection-state=invalid` на anna: одна цепочка
`chain-drop-invalid` для input и forward с `wan A`.

## Requirements

### Requirement: Ранний invalid собран в chain-drop-invalid

На anna ранний drop `connection-state=invalid` живёт в цепочке
`chain-drop-invalid`. В начале `/ip firewall filter` четыре правила
подряд: jump из `input`, jump из `forward`, drop цепочки, `return`.
Оба jump имеют `connection-state=invalid`,
`in-interface-list=list-drop-invalid-connections` и
`jump-target=chain-drop-invalid`. Ни одно правило цепочки не ссылается
на `alist-fw-vpn-subnets`. Drop имеет `log=yes` и
`log-prefix="#DROP INVLD"`. `return` последний в цепочке. Сразу после
`return` стоит accept forward `connection-state=established,related`.
Старых drop с `log-prefix="#DROP INVLD(input)"` и
`log-prefix="#DROP INVLD(forward)"` нет. Цепочки
`chain-router-services-lan`, `chain-detect-icmp-flood`,
`chain-ssh-staged-control`, `chain-winbox-staged-control`,
`chain-docker-gw-transit` и `chain-containers-access` не разрезаны.

#### Scenario: Порядок блока

- WHEN смотрят полный список filter на anna
- THEN первые четыре правила — jump `input`, jump `forward`, drop
  `chain-drop-invalid`, `return`
- AND сразу после `return` стоит accept forward
  `connection-state=established,related`
- AND префиксов `#DROP INVLD(input)` и `#DROP INVLD(forward)` нет

#### Scenario: Матчеры

- WHEN смотрят оба jump в `chain-drop-invalid`
- THEN у каждого есть `connection-state=invalid` и
  `in-interface-list=list-drop-invalid-connections`
- AND ни jump, ни drop, ни `return` не содержат `alist-fw-vpn-subnets`
- AND drop имеет `log-prefix="#DROP INVLD"`

#### Scenario: Invalid с wan A

- WHEN пакет input или forward имеет `connection-state=invalid` и
  пришёл с интерфейса из `list-drop-invalid-connections`
- THEN его забирает drop `chain-drop-invalid`
- AND в логе префикс `#DROP INVLD`

#### Scenario: Invalid input не с wan A

- WHEN пакет input имеет `connection-state=invalid` и интерфейс не
  входит в `list-drop-invalid-connections`
- THEN jump `chain-drop-invalid` его не забирает

#### Scenario: Invalid forward с wan A в адрес VPN

- WHEN пакет forward имеет `connection-state=invalid`, пришёл с
  интерфейса из `list-drop-invalid-connections`, а назначение лежит
  в `alist-fw-vpn-subnets`
- THEN его забирает drop `chain-drop-invalid`
- AND accept comment `VPN` до него не доходит

#### Scenario: Invalid forward не с wan A в адрес VPN

- WHEN пакет forward имеет `connection-state=invalid`, интерфейс не
  входит в `list-drop-invalid-connections`, а пара источник/назначение
  совпадает с одним из accept comment `VPN`
- THEN jump `chain-drop-invalid` его не забирает
- AND пакет встречает этот accept `VPN`

#### Scenario: Invalid forward discovery

- WHEN пакет forward имеет `connection-state=invalid`, интерфейс не
  входит в `list-drop-invalid-connections`, протокол UDP, назначение
  broadcast, порт 5678
- THEN jump `chain-drop-invalid` его не забирает
- AND пакет встречает accept comment `Allow mikrotik neighbor-discovery`

#### Scenario: Прочий invalid forward не с wan A

- WHEN пакет forward имеет `connection-state=invalid`, интерфейс не
  входит в `list-drop-invalid-connections` и его не забрали accept
  `VPN` и discovery
- THEN пакет доходит до drop comment `Drop all other LAN Traffic`
  с префиксом `#DROP UNKNOWN (FWD)`

### Requirement: Состав list-drop-invalid-connections не меняется

В `list-drop-invalid-connections` на anna по-прежнему один член:
`wan A`. Это изменение членов не добавляет и не удаляет.

#### Scenario: Член списка

- WHEN смотрят interface list member на anna
- THEN в `list-drop-invalid-connections` входит `wan A`
- AND других членов у этого списка нет
