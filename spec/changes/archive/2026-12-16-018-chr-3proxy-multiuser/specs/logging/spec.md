# logging: дельта

## MODIFIED Requirements

### Requirement: Сбор логов контейнеров

`DockerOnscreenLog` с topics `container` входит в общий шаблон, в том числе
на `capxl`.

Отдельный action `VictoriaRemoteSyslog` (`target=remote`,
`remote-log-format=syslog`, `remote-port=5140`) есть на `anna`, `chr` и
`capxl`. Его `remote` и `remote-port` на `chr` и на `capxl` совпадают
с уже заданными у этого action на `anna`. На `capxl` правил с этим action
нет: action есть, и в него никто не пишет.

На `anna` ровно два правила этого action, оба с topics `container`:

- prefix `victoria`, regex `^.*victoria-logs.*$`;
- prefix `netronome`, regex `^.*netronome.*$`.

Контейнер `byedpi` отдельного правила `VictoriaRemoteSyslog` не имеет.

На `chr` шесть правил этого action, все с topics `container`. У
`caddy`, `haproxy`, `glider`, `gitwatch` и `3proxy` prefix равен имени,
regex равен `^.*<имя>.*$`. Контейнеры `telemt` и `telemt-webui`
принимают одним правилом: prefix `telemt`, regex `^.*telemt.*$`.
Отдельного правила с prefix `telemt-webui` нет. Prefix `hermes` не
требуется: контейнер Hermes упразднён.

#### Scenario: Прежние контейнеры anna

- WHEN на `anna` читают правила `VictoriaRemoteSyslog`
- THEN их два: prefix `victoria` для `victoria-logs` и prefix `netronome`
  для `netronome`
- AND отдельного правила для `byedpi` нет

#### Scenario: Контейнеры chr

- WHEN на `chr` читают правила `VictoriaRemoteSyslog`
- THEN есть пять правил с prefix, равным имени: `caddy`, `haproxy`,
  `glider`, `gitwatch`, `3proxy`
- AND есть одно правило prefix `telemt`, regex `^.*telemt.*$`
- AND отдельного правила prefix `telemt-webui` нет
- AND `remote`, `remote-port` и `remote-log-format` action совпадают
  с action `VictoriaRemoteSyslog` на `anna`

#### Scenario: capxl с пустым контейнерным syslog

- WHEN на `capxl` ищут action `VictoriaRemoteSyslog`
- THEN action есть, `remote-log-format=syslog` и `remote-port=5140`
- AND `remote` совпадает с action `VictoriaRemoteSyslog` на `anna`
- AND правил с этим action нет
- AND `DockerOnscreenLog` с topics `container` есть
