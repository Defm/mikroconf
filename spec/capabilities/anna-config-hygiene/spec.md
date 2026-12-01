# anna-config-hygiene

Гигиена comment и мёртвых ARP-артефактов на anna после audit follow-ups.

## Requirements

### Requirement: Опечатки comment из audit исправлены

На anna в comment нет согласованных опечаток audit: `PRIORIRY`,
`OSFP` (вместо OSPF neighbouring), `wereless`, `5Mhz`, `Huavei`,
включая копии в caps-man/wifi ACL, lease, arp и queue. Логика правил
и адреса не меняются ради правки comment.

#### Scenario: Формулировки

- WHEN ищут старые опечатки в comment снимка anna
- THEN перечисленных ошибочных форм нет в затронутых объектах

### Requirement: Netwatch cloud DNS anna с comment

Netwatch с `host=hcy086pz6xz.sn.mynetname.net` и `type=dns` имеет
осмысленный comment (проверка cloud DNS имени anna).

#### Scenario: Comment есть

- WHEN смотрят этот netwatch в снимке
- THEN поле comment непустое и отражает назначение

### Requirement: Нет static WAN ARP на anna

На anna нет `/ip arp` с comment `static WAN` для `10.20.225.166` на
`wan A` (хвост выключенного IPSEC CHR-external при DHCP akado).

#### Scenario: Записи нет

- WHEN проверяют arp в снимке anna
- THEN нет записи comment `static WAN` / address `10.20.225.166`
