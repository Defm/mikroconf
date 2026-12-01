# 015-l2tp-syslog-dstnat: проектное решение

## Контекст

На anna цепочка `port-rdr-docker-chain` состоит из одного dst-nat:
UDP `514` и `5140`, вход не `guest-infrastructure-br`, назначение
`192.168.80.160`. В неё ведёт один jump из `dstnat`:
`dst-address-list=alist-nat-192.168.90.1` и
`in-interface-list=list-router-input-services`. Сразу за `return`
в списке идут правила `srcnat`, затем dstnat `accept` с comment
`accept tunnel traffic`. Этот accept совпадает с пакетом CHR:
источник `10.0.0.1` входит в `alist-fw-vpn-subnets`, назначение
`192.168.90.1` входит в `alist-nat-local-subnets`.

`list-l2tp-tunnels` собирает интерфейс из профиля
`l2tp-no-encrypt-site2site`, когда сессия поднята. Сейчас это
`chr-tunnel`.

После подмены адреса пакет становится новым `forward` на
`192.168.80.160`. Этот адрес есть в `alist-fw-containers`, поэтому
`chain-docker-gw-transit` его не берёт. `chr-tunnel` нет в
`list-containers-outer`, поэтому `chain-containers-access` его не
берёт. Дальше его принимает уже существующий accept
`Accept New Connections`.

Живой torch до правки показал UDP `10.0.0.1` → `192.168.90.1:5140`
на `chr-tunnel`. Потока `514` в том окне не было: события роутера
реже контейнерного syslog. Оба порта уже стоят в теле цепочки.

## Решение

Второй jump, не второе тело. Comment `port-rdr-docker-chain-l2tp`.
Те же `chain=dstnat`, `jump-target=port-rdr-docker-chain` и
`dst-address-list=alist-nat-192.168.90.1`. Отличие одно:
`in-interface-list=list-l2tp-tunnels`.

Адресный список на jump обязателен. Без него любой UDP `514` или
`5140`, вошедший в туннель, попал бы в тело и был бы переписан на
Victoria.

Место: `place-before` единственного правила
`chain=dstnat` и comment `accept tunnel traffic`. Такое же comment
есть у правила `srcnat`; якорь различает их по `chain`. После вставки
обход dstnat для пакета CHR идёт так: jump списка служб не совпал,
новый jump совпал, тело подменило адрес, `return`, затем accept
туннеля. Accept NAT не откатывает уже сделанный dst-nat, он только
останавливает дальнейшие правила.

Прежний блок не режется. Сразу после jump с comment
`port-rdr-docker-chain` остаются dst-nat syslog и `return`. Новый
jump стоит снаружи этого блока.

Запись, print порядка, короткий torch `chr-tunnel` порт `5140` и
`/system script run doBackup` — одна SSH-сессия. Если torch не
показывает назначение `192.168.80.160`, в этой же сессии jump
снимается по comment и `doBackup` не запускается.

Откат после уже принятого снимка: снова одна сессия, удалить правило
с comment `port-rdr-docker-chain-l2tp`, затем `doBackup`.

## Отвергнутые альтернативы

- Добавить `chr-tunnel` в `list-router-input-services`. Вместе с
  syslog открылись бы SNMP, DNS, SMB и reverse-proxy с туннеля.
- Добавить туннель в `list-containers-outer`. Syslog приняла бы
  `chain-containers-access`, но прочий новый `forward` с туннеля на
  docker получил бы `reject`. Для доставки достаточно уже стоящего
  `Accept New Connections`.
- Отдельная копия dst-nat вне `port-rdr-docker-chain`. Порт и адрес
  Victoria жили бы в двух правилах.
- Поставить новый jump после dstnat `accept tunnel traffic`. Пакет
  CHR до цепочки не дойдёт.

## Риски

- Поздний accept туннеля теоретически мог бы затереть перевод.
  Снижение: torch в той же сессии смотрит уже подменённый адрес.
  Нет `192.168.80.160` — правило снимается до `doBackup`.
- В `list-l2tp-tunnels` позже может появиться другой клиент. Он
  получит тот же syslog dst-nat на адрес роутера. Сейчас в профиле
  один туннель к CHR.
- Контейнерный поток на `5140` проверяется torch. Редкие события
  роутера на `514` идут тем же телом. Отдельного окна на `514` нет.
