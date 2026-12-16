# chr-forward-proxy

HTTPS forward-прокси на CHR: несколько Basic Auth учёток в контейнере
`3proxy` за HAProxy SNI `proxy.usetheforce.io`.

## Requirements

### Requirement: Несколько учёток HTTPS-прокси на CHR

На CHR контейнер `3proxy` принимает HTTPS CONNECT с Basic Auth на
внутреннем `172.17.0.8:8443`. Образ `3proxy/3proxy:1.0.5`, не `latest`.
Снаружи клиенты используют `https://proxy.usetheforce.io:443`. HAProxy
для этого SNI остаётся в режиме tcp passthrough и не терминирует TLS.
Сертификат домена выпускает Caddy; в контейнер смонтирован только
каталог этого домена. В конфиге 3proxy несколько постоянных пар
логин/пароль. `ssl_mitm` выключен. Админский listener 3proxy с WAN и
из интернета недоступен.

#### Scenario: Образ и адрес

- WHEN смотрят контейнер `3proxy` и его veth
- THEN `remote-image` содержит тег `1.0.5` и не содержит `latest`
- AND адрес veth `172.17.0.8/28`, gateway `172.17.0.1`
- AND порт на `docker-infrastructure-br`
- AND IPv6 на veth нет

#### Scenario: Несколько логинов

- WHEN клиент делает CONNECT на `https://proxy.usetheforce.io:443` без
  пароля
- THEN ответ прокси `407` и `Proxy-Authenticate: Basic`
- AND с верным логином одной из учёток CONNECT `200`
- AND с неверным паролем туннель не устанавливается
- AND проверка TLS прокси проходит без отключения проверки сертификата

#### Scenario: Сосед Glider жив

- WHEN 3proxy уже переключён на SNI `proxy.usetheforce.io`
- THEN контейнер `glider` на CHR ещё есть, пока его не снимут отдельным
  изменением

### Requirement: Изоляция 3proxy непрерывной IP-цепочкой

Трафик источника или назначения `alist-fw-3proxy` разбирает цепочка
`chain-3proxy-guard`. Блок в filter непрерывен: jump из `forward` по
источнику, jump из `forward` по назначению, jump из `input` по
источнику, тело, `return`. Тело сразу после jump-ов, `return` последний.
Префиксы живут в списках: хост контейнера `alist-fw-3proxy`, HAProxy
`alist-fw-haproxy`, DNS `alist-fw-3proxy-dns`, запретные назначения —
существующий `glider-denied`. L2 bridge filter для 3proxy нет.

Разрешены только: ответы `established,related`; new TCP от HAProxy на
`172.17.0.8:8443`; DNS контейнера на `1.1.1.1:53`; исходящий TCP/443
мимо `glider-denied`. Остальное возвращается и должно дойти до уже
существующего финального drop, кроме jump в
`chain-ssh-staged-control` на `:22`/`:2223`: эту цепочку не сужают.
Поздние accept служб роутера, которые иначе забрали бы хвост
(CADDY, WINBOX, NTP, WG, Self fetch, LAN-сервисы, common-ports),
сужены исключением `alist-fw-3proxy`. Финальный drop в теле цепочки
не ставят.

#### Scenario: Непрерывный блок

- WHEN читают полный `/ip firewall filter` на chr
- THEN три jump в `chain-3proxy-guard`, тело и `return` идут подряд
- AND между ними нет правил другой цепочки
- AND `return` — последнее правило `chain-3proxy-guard`

#### Scenario: Вход только от HAProxy

- WHEN new TCP на `172.17.0.8:8443` не от адреса из `alist-fw-haproxy`
- THEN цепочка его не принимает
- AND соединение с прокси не устанавливается

#### Scenario: Исход в частные сети и на порт 80 закрыт

- WHEN контейнер 3proxy открывает TCP на адрес из `glider-denied` или
  TCP/80 в интернет
- THEN accept цепочки не совпадает
- AND поздние accept forward, включая `CADDY FWD` и
  `Accept New Connections`, этот пакет не принимают
- AND пакет доходит до финального drop forward

#### Scenario: Службы роутера закрыты

- WHEN источник `alist-fw-3proxy` шлёт new в `input` не на
  `:22`/`:2223`
- THEN тело цепочки его не принимает
- AND поздние accept input, включая `CADDY INP` и WINBOX, его не
  принимают
- AND пакет доходит до финального drop input
- AND jump `Jump to RFC SSH Chain` и тело `chain-ssh-staged-control`
  для 3proxy не сужают: new TCP на `:22`/`:2223` может принять
  `Accept remaining SSH`

### Requirement: Прямой выход 3proxy в main

Пакеты с источником или назначением `alist-fw-3proxy` в prerouting
получают `new-routing-mark=main` и `passthrough=no` до первого
существующего prerouting `mark-routing`. Destination-based VPN mark на
этот трафик не действует.

#### Scenario: Mangle до VPN mark

- WHEN читают `/ip firewall mangle` prerouting на chr
- THEN два правила 3proxy `mark-routing` `main` стоят непосредственно
  перед первым прежним prerouting `mark-routing`
- AND чужие VPN-правила ниже не переписывают этот трафик

### Requirement: Переключение SNI только после проб

Пока 3proxy не прошёл 407, CONNECT 200, отказ внутренним адресам и
потоковый `curl -N` с Mac, HAProxy для `proxy.usetheforce.io` оставляет
backend Glider. Dst-nat публичного TCP/443 на HAProxy не меняется.
Отдельного dst-nat на 8443 нет.

#### Scenario: Публичный 443 без прямого 8443

- WHEN смотрят nat на chr
- THEN публичный TCP/443 по-прежнему dst-nat на HAProxy
- AND dst-nat на `172.17.0.8:8443` нет
