# 011-ftp-brute-retire: снятие FTP brute и службы ftp

Статус: archived

## Зачем

На anna лежит шаблон «ftp brute forcers»: drop input TCP/21 по
`alist-fw-ftp-block`, затем на output — accept с `dst-limit` и
`add-dst-to-address-list` по content `530 Login incorrect`. Шаблон
имеет смысл, только если демон FTP отвечает на вход. После
`002-remove-common-ports` отдельного accept :21 нет: новый TCP/21
доходит до `#DROP UNKNOWN (INPUT)` и до службы не попадает. Output-правила
по `530` почти не наполняют список. В `002` зафиксирован follow-up:
служба ftp была enabled — выключить, если не нужна. В снимке anna по‑прежнему
нет `ip service set ftp disabled=yes`. Бэкапы и dump идут по SFTP на CHR,
не через `/ip service ftp` на anna.

## Что меняется

- Только anna: `/ip firewall filter` и `/ip service`.
- Удаляются три правила comment `drop ftp brute forcers` (input drop,
  output accept, output add-dst). Правила не выключать и не дописывать
  замену в конец filter.
- Удаляются записи `alist-fw-ftp-block`, если список ещё есть.
- Выключается `/ip service ftp` (`disabled=yes`).
- Запись на anna входит в шаги. После неё `doBackup` отдаёт снимок
  в прокси-репо, приёмка — по этому снимку. Агент сам
  `src/config/*.safe.rsc` не правит.

## Вне рамок

- chr (там ftp уже `disabled=yes`; тройка filter на chr не снимается).
- `chain-detect-icmp-flood`, `alist-fw-highload`, DUMMY, LAN Port Scanner.
- SFTP бэкапов, `policy=ftp` у скриптов, DNS `ftpserver.org`.
- Hotspot service-port ftp, TFTP.

## Затрагиваемые capabilities

- `firewall-ftp` — см. [`specs/firewall-ftp/spec.md`](specs/firewall-ftp/spec.md).

## Критерии приёмки

- [x] На anna нет правил filter с comment `drop ftp brute forcers`.
  Сразу перед бывшим блоком остаётся второй forward comment `VPN`,
  сразу после — jump `Allow router services on the lan` в
  `chain-router-services-lan`. Цепочки LAN, ICMP, SSH и Winbox
  не разрезаны.
  Проверка: полный список filter в снимке прокси-репо.
- [x] Записей `alist-fw-ftp-block` нет.
  Проверка: address-list в снимке.
- [x] Служба ftp выключена: в снимке есть
  `/ip service set ftp disabled=yes` (или эквивалент export).
  Проверка: `/ip service` в снимке.
- [x] В design назван путь до и после для нового TCP/21 на input
  и для output с content `530`. Названы соседи непосредственно до
  блока и после него.
  Проверка: сверка design со снимком.
- [x] Агент не менял `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config`. Снимок после `doBackup`
  может отличаться от HEAD — это приёмка через прокси-репо, не правка
  агента.
- [x] `git diff --check` без замечаний по файлам изменения в `spec/`
  и по прочим путям, которые правил агент. Trailing whitespace и CRLF
  в пришедшем `src/config/*.safe.rsc` критерий не проваливают: агент
  export не нормализует.

## Открытые вопросы

- Нет.
