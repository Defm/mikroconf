# firewall-ftp

Вход FTP на anna: нет brute-шаблона в filter, служба `/ip service ftp`
выключена. SFTP бэкапов на CHR и `policy=ftp` у скриптов не входят
в эту capability.

## Requirements

### Requirement: Нет FTP brute на anna

На anna нет правил `/ip firewall filter` с comment
`drop ftp brute forcers`. Нет записей address-list
`alist-fw-ftp-block`. Блок снят из середины filter. Сразу перед
бывшим местом блока остаётся второй forward comment `VPN`. Сразу
после него остаётся jump `Allow router services on the lan` в
`chain-router-services-lan`. Между этими соседями нет снятых FTP-правил.
Цепочки `chain-router-services-lan`, `chain-detect-icmp-flood`,
`chain-ssh-staged-control` и `chain-winbox-staged-control` не разрезаны.

#### Scenario: Правил и списка нет

- WHEN проверяют filter и address-list на anna
- THEN нет правил с comment `drop ftp brute forcers`
- AND нет записей `alist-fw-ftp-block`

#### Scenario: Соседи блока

- WHEN смотрят полный список filter
- THEN сразу после второго forward comment `VPN` стоит jump
  `Allow router services on the lan`
- AND тело `chain-router-services-lan` идёт непрерывно до своего return
- AND цепочки LAN, ICMP, SSH и Winbox идут непрерывно

#### Scenario: Новый TCP/21 на роутер

- WHEN новый TCP/21 приходит на input anna и соединение ещё не
  established и не related
- THEN раннего drop по `alist-fw-ftp-block` нет
- AND своего accept :21 нет
- AND пакет доходит до `#DROP UNKNOWN (INPUT)`

### Requirement: Служба ftp на anna выключена

На anna служба `/ip service ftp` выключена (`disabled=yes`). Это
закрывает follow-up из `002-remove-common-ports`. SFTP бэкапов на CHR,
`policy=ftp` у скриптов и DNS `ftpserver.org` этим требованием
не затрагиваются.

#### Scenario: ftp disabled

- WHEN смотрят `/ip service` на anna
- THEN у службы ftp стоит `disabled=yes`
