# 018-chr-3proxy-multiuser: несколько учёток HTTPS-прокси на CHR

Статус: archived

Имя `017-chr-3proxy-multiuser` из explore не использовано: номер
`017` уже занят изменением `017-chr-telemt-post-upgrade`.

## Зачем

На CHR работает HTTPS forward-прокси Glider за HAProxy
(`proxy.usetheforce.io:443`, SNI passthrough, сертификат Caddy).
Cursor и браузер ходят без локальных посредников. У HTTP-слушателя
Glider одна пара логин/пароль на listener: отдельные учётки для Cursor,
браузера и людей на том же `:443` он не даёт.

Нужен параллельный `3proxy` с несколькими Basic Auth, тем же внешним
входом и той же изоляцией от LAN, соседей и WAN-адреса CHR. Живой Glider
и рабочий Cursor на время выката не выключаем.

## Что меняется

- На CHR появляется контейнер `3proxy` (`3proxy/3proxy:1.0.5`, не
  `latest`): veth `172.17.0.8/28` на `docker-infrastructure-br`,
  TLS сам (`ssl_serv`), сертификат того же домена из каталога Caddy,
  несколько постоянных учёток в конфиге на устройстве.
- Новая непрерывная IP-цепочка `chain-3proxy-guard`: jump → тело →
  `return`. Адрес контейнера и DNS — в address-list. Исход
  только TCP/443 вне `glider-denied` и DNS `1.1.1.1`. L2-фильтр Glider
  не копируется. Хвост после `return` не должен попасть в поздние
  accept, в том числе `CADDY FWD` и `Accept New Connections`.
- Mangle: трафик 3proxy идёт в `main`, минуя VPN mark-routing. Это не
  копия comment-ов Glider, а то же требование к выходу.
- HAProxy: backend на `172.17.0.8:8443`. SNI `proxy.usetheforce.io`
  переключается с Glider на 3proxy только после проверки auth, изоляции
  и потокового ответа. Контейнер Glider в этом изменении не удаляется.
- Логи контейнера `3proxy` в `VictoriaRemoteSyslog` по тому же шаблону,
  что у `glider`.
- Дельта capability `chr-forward-proxy` и правка сценария контейнерных
  логов chr.
- На окно `/sdd-apply` оператор 2026-12-15 допустил не применять
  локальный хук-лаг CHR: флаг
  `/tmp/mikroconf-chr-ssh-stage-bypass` (или
  `MIKROCONF_CHR_SSH_STAGE_BYPASS=1`). Стадия
  `chain-ssh-staged-control` на устройстве не отменяется. Несколько
  SSH в одной команде по-прежнему запрещены. После снимка флаг снять.

## Вне рамок

- Снос контейнера Glider, его L2/L3, mangle и `BACK_glider`.
  До шага 4.3 не менять контейнер `glider`, `veth-glider`,
  `glider-guard`, L2 Glider, mangle `GLIDER` и публичный SNI на Glider.
- Xray/VLESS, Proxium, PostgreSQL, Redis, GOST, Squid.
- TCP/80 в исходящих правилах.
- Саморегистрация, веб-панель 3proxy, `ssl_mitm`.
- Локальные прокси-посредники на клиентах.
- Отключение `http.proxyStrictSSL`.
- Починка Chat/Agent в Cursor на Windows (Kaspersky).
- anna, capxl и прочие устройства.
- Пароли, ключи и полный `3proxy.cfg` в Git и в чат.
- Коммит и `push`.
- Исключение `chain-ssh-staged-control` на CHR и правило firewall,
  чтобы обойти стадию SSH.

## Затрагиваемые capabilities

- `chr-forward-proxy` — см.
  [`specs/chr-forward-proxy/spec.md`](specs/chr-forward-proxy/spec.md).
- `logging` — см. [`specs/logging/spec.md`](specs/logging/spec.md).

## Критерии приёмки

- [x] На CHR есть контейнер `3proxy`, `remote-image` с тегом `1.0.5`
  (не `latest`), veth `172.17.0.8/28` на `docker-infrastructure-br`,
  mounts конфига и каталога сертификата `proxy.usetheforce.io` только
  для этого домена. Проверка: снимок после `doBackup`.
  Требует подтверждения: запись контейнера на CHR.
- [x] В filter непрерывный блок `chain-3proxy-guard`: jump из `forward`
  по источнику, jump из `forward` по назначению, jump из `input` по
  источнику, тело, `return`. Между jump и телом нет чужой цепочки.
  Подсети в правилах тела не повторяются буквально. Проверка: полный
  список filter в снимке.
  Требует подтверждения: запись filter на CHR.
- [x] После `return` пакет 3proxy не забирают `CADDY FWD`,
  `Accept New Connections` и прочие accept служб роутера, которые
  иначе совпали бы с источником или назначением `alist-fw-3proxy`.
  Исход в `glider-denied`, на TCP/80 и на Caddy/Winbox/HTTP/NTP/WG не
  проходит. Jump `chain-ssh-staged-control` не сужают: new TCP на
  `:22`/`:2223` может принять `Accept remaining SSH` (принято
  оператором 2026-12-16). Вход на `:8443` только от HAProxy.
  Проверка: filter в снимке и пробы CONNECT к внутренним адресам.
  Требует подтверждения: запись filter и живые пробы.
- [x] Без пароля — `407`; с верным паролем — CONNECT `200` и оба TLS
  без `-k`. Неверный пароль отвергается. Потоковый ответ через прокси
  не буферизуется на стороне 3proxy (проверка `curl -N` с Mac).
  Проверка: команды с Mac после переключения SNI либо на внутреннем
  входе до него.
  Требует подтверждения: доступ к endpoint и пароль локально у
  оператора.
- [x] SNI `proxy.usetheforce.io` указывает на 3proxy только после
  предыдущих проверок. Glider до явного решения не удаляется.
  Проверка: фрагмент `haproxy.cfg` и `/container/print` в снимке.
  Требует подтверждения: запись HAProxy.
- [x] На chr есть правило `VictoriaRemoteSyslog` с prefix `3proxy` и
  regex `^.*3proxy.*$`, topics `container`. Проверка: снимок logging.
  Требует подтверждения: запись logging на CHR.
- [x] После снимка локальный флаг
  `/tmp/mikroconf-chr-ssh-stage-bypass` снят. Стадия SSH на CHR не
  менялась этим исключением. Проверка: файла флага нет; в filter нет
  нового allow ради хук-лага.
- [x] `git diff --check` без замечаний по файлам `spec/` этого
  изменения.

## Открытые вопросы

- Digest образа `1.0.5` после первого pull: в spec до pull только тег,
  не выдуманный digest.
- `user=0:0` подтверждается при старте, если чтение сертификатов Caddy
  без root даёт `permission denied` (как у Glider).
- Способ reload HAProxy на живом контейнере: только по факту образа,
  не из догадки.
- Свободен ли `172.17.0.8` в момент apply: перепроверить снимок до
  создания veth.
