# firewall-hygiene

Гигиена мёртвых артефактов `/ip firewall` на anna: нет noop
LAN Port Scanner passthrough, нет write-only `alist-fw-highload` и нет
orphan `alist-fw-telegram-servers`. Chr и живые WAN Port Scanner / PSD
не входят в эту capability.

## Requirements

### Requirement: Нет LAN Port Scanner passthrough на anna

На anna нет правил `/ip firewall filter` с comment
`Drop anyone in the LAN Port Scanner List`. Снят из середины filter
noop-passthrough по `alist-fw-port-scanner-ban`. Сразу перед бывшим
местом остаются drop comment `Drop anyone in the WAN Port Scanner List`
на input и forward. Сразу после — drop comment `Drop all Bogons` на
input и forward. WAN Port Scanner drop, PSD detectors и списки
`alist-fw-port-scanner-ban` / `alist-fw-port-scanner-allow` сохраняются.
Цепочки `chain-router-services-lan`, `chain-detect-icmp-flood`,
`chain-ssh-staged-control`, `chain-winbox-staged-control`,
`chain-docker-gw-transit` и `chain-containers-access` не разрезаны.

#### Scenario: Правил passthrough нет

- WHEN проверяют filter на anna
- THEN нет правил с comment `Drop anyone in the LAN Port Scanner List`

#### Scenario: Соседи бывшего блока

- WHEN смотрят полный список filter
- THEN сразу после пары WAN Port Scanner drop стоят Drop all Bogons
  на input и forward
- AND цепочки LAN, ICMP, SSH, Winbox и docker идут непрерывно

#### Scenario: Адрес в port-scanner-ban

- WHEN пакет на input или forward имеет
  `src-address-list=alist-fw-port-scanner-ban`
- THEN он по-прежнему встречает WAN Port Scanner drop
- AND отдельного LAN passthrough по тому же списку нет

### Requirement: Нет write-only alist-fw-highload на anna

На anna нет правил `/ip firewall filter` с comment `alist-fw-highload`
и нет записей address-list `alist-fw-highload`. Writers
`add-src-to-address-list` сняты из середины filter. Сразу перед бывшим
местом остаётся passthrough forward comment `DUMMY6`. Сразу после —
passthrough forward comment `DUMMY7`.

#### Scenario: Writers и список отсутствуют

- WHEN проверяют filter и address-list на anna
- THEN нет правил с comment `alist-fw-highload`
- AND нет записей `alist-fw-highload`

#### Scenario: Соседи бывшего блока highload

- WHEN смотрят полный список filter
- THEN сразу после `DUMMY6` стоит `DUMMY7`
- AND между ними нет highload writers

### Requirement: Нет orphan alist-fw-telegram-servers на anna

На anna нет записей address-list `alist-fw-telegram-servers`. Список
не использовался filter, nat и mangle.

#### Scenario: Списка нет

- WHEN проверяют address-list на anna
- THEN записей `alist-fw-telegram-servers` нет
