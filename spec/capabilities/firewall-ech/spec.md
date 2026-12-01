# firewall-ech

На anna нет layer7-блокировки ECH в filter; DNS static для byedpi
`cloudflare-ech.com` сохраняется отдельно от снятого filter.

## Requirements

### Requirement: Нет filter с layer7 ECH на anna

На anna нет правил `/ip firewall filter` с `layer7-protocol=ECH`:
ни accept comment `SYSL` на UDP 514/5140, ни drop comment `ECH_block`
на DNS UDP :53 в input, forward и output. Первым правилом filter
остаётся Drop Invalid Connections на input. Цепочки
`chain-router-services-lan`, `chain-detect-icmp-flood`,
`chain-ssh-staged-control`, `chain-winbox-staged-control`,
`chain-docker-gw-transit` и `chain-containers-access` не разрезаны.

#### Scenario: Правил ECH нет

- WHEN проверяют filter на anna
- THEN нет правил с comment `SYSL` и `layer7-protocol=ECH`
- AND нет правил с comment `ECH_block`
- AND нет иных filter с `layer7-protocol=ECH`

#### Scenario: Сосед после бывшего блока

- WHEN смотрят начало полного списка filter
- THEN первым стоит Drop Invalid Connections на input
- AND цепочки LAN, ICMP, SSH, Winbox и docker не разрезаны

### Requirement: Нет сиротского layer7-protocol ECH

На anna нет записи `/ip firewall layer7-protocol` с `name=ECH`.

#### Scenario: Matcher удалён

- WHEN проверяют layer7-protocol
- THEN записи `name=ECH` нет

### Requirement: DNS static cloudflare-ech.com для byedpi сохранён

DNS static `cloudflare-ech.com` (address-list byedpi) на anna не
снимают вместе с filter ECH.

#### Scenario: byedpi ECH-домен на месте

- WHEN проверяют DNS static anna
- THEN запись `cloudflare-ech.com` в address-list byedpi на месте
