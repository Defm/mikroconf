# logging: дельта

Единый шаблон `/system logging` для `anna`, `chr` и `capxl`. Это описание
цели. Запись на устройства входит в изменение финальным этапом. Правки
`src/scripts` и ручная правка снимков `src/config` в него не входят.

## ADDED Requirements

### Requirement: Встроенные actions

У `memory` задано `memory-lines=3000`. У `disk` задано `disk-file-name=journal`,
а `disk-lines-per-file` не задан. У `remote` заданы `add-topics-string=yes`
и `remote-log-format=syslog`. Адрес `remote` — параметр устройства,
и это изменение его не переписывает. Action `echo` шаблон не меняет.
Ни одно правило не выбирает встроенный action `remote`.

#### Scenario: Буфер memory

- WHEN на `anna`, `chr` или `capxl` читают action `memory`
- THEN `memory-lines=3000`

#### Scenario: Journal

- WHEN на этих устройствах читают action `disk`
- THEN `disk-file-name=journal`
- AND параметр `disk-lines-per-file` не задан

#### Scenario: Встроенный remote без правил

- WHEN ищут правила с action `remote`
- THEN таких правил нет
- AND у самого action формат syslog и `add-topics-string=yes`

### Requirement: Именованные actions общего шаблона

На `anna`, `chr` и `capxl` есть один и тот же набор именованных actions.
Имена с уже сложившимся регистром `Onscreen` не переименовываются.

Экран, `target=memory`: `IpsecOnScreenLog`, `DHCPOnScreenLog`,
`DNSOnScreenLog`, `RouterControlLog`, `OSPFOnscreenLog`, `L2TPOnScreenLog`,
`CertificatesOnScreenLog`, `ParseMemoryLog`, `CAPSOnScreenLog`,
`FirewallOnScreenLog`, `SSHOnScreenLog`, `PoEOnscreenLog`,
`EmailOnScreenLog`, `TransfersOnscreenLog`, `DockerOnscreenLog`,
`NetinstallOnscreenLog`. У `OnScreenLog` дополнительно `memory-lines=3000`.
У остальных экранных actions этого списка `memory-lines` шаблон не задаёт.

`TerminalConsoleLog`: `target=echo`, `remember=no`.

Диск:

- `ScriptsDiskLog`: `disk-file-count=5`, `disk-file-name=ScriptsDiskLog`,
  `disk-lines-per-file=300`;
- `ErrorDiskLog`: `disk-file-count=20`, `disk-file-name=ErrorDiskLog`,
  `disk-lines-per-file=300`;
- `AuthDiskLog`: `disk-file-count=20`, `disk-file-name=AuthDiskLog`,
  `disk-lines-per-file=300`;
- `PKGInstallationLog`: `disk-file-count=1`,
  `disk-file-name=PKGInstallationLog`, `disk-lines-per-file=100`;
- `REBOOTDiskLog`: `disk-file-count=1`, `disk-file-name=REBOOTLog`,
  `disk-lines-per-file=100`.

`VictoriaRemoteLog`: `target=remote`, `remote-log-format=cef`,
`cef-event-delimiter` пустой. Адрес `remote` — параметр устройства,
и это изменение его не переписывает.

Имени `REBOOTDoskLog` в цели нет.

#### Scenario: Буфер OnScreenLog

- WHEN читают action `OnScreenLog`
- THEN `target=memory` и `memory-lines=3000`

#### Scenario: Диск ошибок и учёта

- WHEN читают `ErrorDiskLog` и `AuthDiskLog`
- THEN у каждого `disk-file-count=20` и `disk-lines-per-file=300`

#### Scenario: Диск перезагрузки

- WHEN читают action с именем `REBOOTDiskLog`
- THEN `disk-file-name=REBOOTLog`, `disk-file-count=1`,
  `disk-lines-per-file=100`
- AND action с именем `REBOOTDoskLog` отсутствует

### Requirement: Общие правила

Правило ищется по action и по topics или regex, не по номеру записи.

На каждом из трёх устройств есть ровно такие ролевые правила:

- action `OnScreenLog`, topics `info,!ipsec,!script,!dns,!debug`;
- action `OnScreenLog`, topics `error`;
- action `OnScreenLog`, topics `warning`;
- action `TerminalConsoleLog`, topics `critical`.

И есть остальные правила общего набора:

- `IpsecOnScreenLog`, topics `ipsec,!debug`;
- `ErrorDiskLog`, topics `critical`;
- `ErrorDiskLog`, topics `error`;
- `ScriptsDiskLog`, topics `script`;
- `DHCPOnScreenLog`, topics `dhcp`;
- `DNSOnScreenLog`, topics `dns,!packet`;
- `OSPFOnscreenLog`, topics `ospf,!raw`;
- `L2TPOnScreenLog`, topics `l2tp`;
- `AuthDiskLog`, topics `account`;
- `CertificatesOnScreenLog`, topics `certificate`;
- `AuthDiskLog`, topics `manager`;
- `ParseMemoryLog`, topics `warning`;
- `CAPSOnScreenLog`, topics `caps`;
- `FirewallOnScreenLog`, topics `firewall`;
- `CAPSOnScreenLog`, topics `wireless`;
- `ParseMemoryLog`, topics `system`;
- `SSHOnScreenLog`, topics `ssh,!packet,!debug`;
- `PoEOnscreenLog`, topics `poe-out`;
- `EmailOnScreenLog`, topics `e-mail`;
- `ParseMemoryLog`, topics `error`;
- `ParseMemoryLog`, topics `account`;
- `ParseMemoryLog`, topics `critical`;
- `TransfersOnscreenLog`, topics `fetch,!raw`;
- `PKGInstallationLog`, regex `^.*install.*$`;
- `VictoriaRemoteLog`, prefix `WARN`, regex `^.*reboot.*$`, topics `!dhcp`;
- `PKGInstallationLog`, regex `^.*package.*$`;
- `DockerOnscreenLog`, topics `container`;
- `VictoriaRemoteLog`, topics `!packet,!debug,!raw,!dns,!firewall,!ssh,!l2tp,!ipsec`;
- `REBOOTDiskLog`, regex `^.*reboot.*$`;
- `OnScreenLog`, topics `!debug,!packet,!raw,!dns,!ssh,!firewall`;
- `AuthDiskLog`, regex `^.*login.*$`;
- `VictoriaRemoteLog`, topics `error,!ipsec`;
- `VictoriaRemoteLog`, prefix `AUTH`, regex `^.*login.*$`;
- topics `netwatch`, action не назван;
- `VictoriaRemoteLog`, topics `l2tp,!packet,!debug,!raw,!info`;
- `NetinstallOnscreenLog`, topics `netinstall`;
- `VictoriaRemoteLog`, topics `caps`.

#### Scenario: Роли info, error, warning и critical

- WHEN на устройстве ищут ролевые правила
- THEN info с исключениями `ipsec`, `script`, `dns` и `debug` идёт
  в `OnScreenLog`
- AND error и warning идут в `OnScreenLog`
- AND critical идёт в `TerminalConsoleLog`

#### Scenario: Перезагрузка на диске

- WHEN сообщение подходит под regex `^.*reboot.*$`
- THEN его принимает правило action `REBOOTDiskLog`
- AND отдельное правило `VictoriaRemoteLog` с prefix `WARN` и topics `!dhcp`
  для того же regex тоже есть

### Requirement: Сбор логов контейнеров

`DockerOnscreenLog` с topics `container` входит в общий шаблон, в том числе
на `capxl`.

Отдельный action `VictoriaRemoteSyslog` (`target=remote`,
`remote-log-format=syslog`) есть на `anna` и в цели появляется на `chr`.
Его `remote` и `remote-port` на `chr` совпадают с уже заданными у этого
action на `anna`. На `capxl` action `VictoriaRemoteSyslog` отсутствует,
и правил с этим action нет.

На `anna` ровно два правила этого action, оба с topics `container`:

- prefix `victoria`, regex `^.*victoria-logs.*$`;
- prefix `netronome`, regex `^.*netronome.*$`.

Контейнер `byedpi` отдельного правила `VictoriaRemoteSyslog` не имеет.

На `chr` шесть правил этого action, все с topics `container`. У `caddy`,
`haproxy`, `hermes`, `glider` и `gitwatch` prefix равен имени, regex
равен `^.*<имя>.*$`. Контейнеры `telemt` и `telemt-webui` принимают
одним правилом: prefix `telemt`, regex `^.*telemt.*$`. Отдельного
правила с prefix `telemt-webui` нет.

#### Scenario: Прежние контейнеры anna

- WHEN на `anna` читают правила `VictoriaRemoteSyslog`
- THEN их два: prefix `victoria` для `victoria-logs` и prefix `netronome`
  для `netronome`
- AND отдельного правила для `byedpi` нет

#### Scenario: Контейнеры chr

- WHEN на `chr` читают правила `VictoriaRemoteSyslog`
- THEN есть пять правил с prefix, равным имени: `caddy`, `haproxy`,
  `hermes`, `glider`, `gitwatch`
- AND есть одно правило prefix `telemt`, regex `^.*telemt.*$`
- AND отдельного правила prefix `telemt-webui` нет
- AND `remote`, `remote-port` и `remote-log-format` action совпадают
  с action `VictoriaRemoteSyslog` на `anna`

#### Scenario: capxl без контейнерного syslog

- WHEN на `capxl` ищут action `VictoriaRemoteSyslog`
- THEN такого action нет
- AND `DockerOnscreenLog` с topics `container` есть

### Requirement: Граница изменения

Изменение не добавляет и не меняет файлы в `src/scripts` и не правит
снимки `src/config` вручную.

Запись `/system logging` на `capxl`, затем на `chr`, затем на `anna` —
финальный этап того же изменения. «Утверждаю» его не запускает. Нужно
отдельное подтверждение в чате. До первого подключения показывается
сухой прогон: операция, порядок и перечень этих трёх целей. После каждого
устройства чтение `/system logging` сверяется с дельтой. Расхождение
останавливает этап.

На `chr` финальный этап создаёт одно правило prefix `telemt` для обоих
контейнеров `telemt` и `telemt-webui` и не создаёт правило prefix
`telemt-webui`.

#### Scenario: Нет скрипта и нет ручной правки снимка

- WHEN смотрят файлы изменения
- THEN среди них нет путей `src/scripts` и `src/config`

#### Scenario: Утверждение не открывает устройства

- WHEN спецификация переведена в `approved`
- THEN запись на устройства ещё не разрешена
- AND для старта финального этапа нужно отдельное подтверждение в чате

#### Scenario: Порядок устройств

- WHEN финальный этап подтверждён
- THEN первое устройство — `capxl`, второе — `chr`, третье — `anna`
- AND следующее не начинается, пока чтение текущего не сошлось с дельтой

#### Scenario: Общее правило telemt

- WHEN финальный этап пишет контейнерные правила `chr`
- THEN появляется одно правило prefix `telemt`, regex `^.*telemt.*$`
- AND правило prefix `telemt-webui` не появляется

## MODIFIED Requirements

Нет.

## REMOVED Requirements

Нет.
