# anna-config-hygiene: дельта

## ADDED Requirements

### Requirement: Опечатки comment из audit исправлены

На anna в comment исправлены согласованные опечатки: `PRIORIRY`→
`PRIORITY`, `OSFP`→`OSPF` (neighbour-ing→neighbouring), `wereless`→
`wireless`, `5Mhz`→`5GHz`, `Huavei`→`Huawei`, включая копии в
caps-man/wifi ACL, lease, arp и queue, где те же строки встречаются.
Логика правил и адреса не меняются.

#### Scenario: Формулировки

- WHEN ищут старые опечатки в comment снимка anna после change
- THEN перечисленных ошибочных форм нет в затронутых объектах
- AND MAC, address и action правил прежние

### Requirement: Netwatch cloud DNS anna с comment

Netwatch с `host=hcy086pz6xz.sn.mynetname.net` и `type=dns` имеет
осмысленный comment (проверка cloud DNS имени anna).

#### Scenario: Comment есть

- WHEN смотрят этот netwatch в снимке
- THEN поле comment непустое и отражает назначение

### Requirement: Static WAN ARP — решение до изменения

Disabled `/ip arp` comment `static WAN` (`10.20.225.166` на `wan A`)
не изменяют и не удаляют, пока в design нет согласованного решения
оператора.

#### Scenario: Исследование без записи

- WHEN выполняют расследование ARP в change
- THEN вывод записан в design
- AND запись ARP не менялась без решения оператора
