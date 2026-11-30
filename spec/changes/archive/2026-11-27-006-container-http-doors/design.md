# 006-container-http-doors: проектное решение

## Контекст

Reverse-proxy на anna принимает клиента на `:443` и сам открывает
бэкенд: netro `192.168.80.166:7575`, Victoria `192.168.80.160:9428`.
Запись metrics на `192.168.80.162:8428` — рудимент: контейнера по этому
адресу нет, запись reverse-proxy и следы адреса снимаются. Живые адреса
контейнеров не совпадают с
`192.168.90.1`, поэтому dst-nat на адрес роутера в пути SNI не участвует.

Отдельные TCP dst-nat публикуют те же порты на `192.168.90.1`. Прямой
`http://192.168.80.x:порт` идёт обычным `forward`: новое соединение
сейчас принимается общим accept `connection-state=new`. Снятие NAT эту
дверь не закрывает.

UDP `514,5140` на `192.168.90.1` подменяется на `192.168.80.160` до
filter. Этим пользуются чужие отправители. Собственные логи anna идут
на `victoria.home` (`192.168.80.160`) из `output` и NAT не читают.
Jump в `port-rdr-docker-chain` срабатывает на любой пакет к
`192.168.90.1`, без интерфейса и без списка источника.

## Решение

1. TCP-NAT `7575`, `9428` и `8428` снимаются. Записи `/ip reverse-proxy`
   остаются. После этого `http://192.168.90.1` с этими портами в
   контейнер не попадает.
2. Правило UDP `514,5140` остаётся dst-nat. Reverse-proxy этот журнал не
   публикует.    Цепочка прежняя, `port-rdr-docker-chain`. Список
   `in-interface-list=list-router-input-services` стоит на jump, не на
   правиле syslog. В списке main, guest, docker и netinstall. `wan A`
   в список не входит и до тела не доходит. На правиле syslog остаётся
   `in-interface=!guest-infrastructure-br`: из вошедших в jump проходят
   main, docker и netinstall. Comment правила —
   `port-rdr-docker-chain-victorialogs-syslog (w/o guest)`. Jump и return
   сохраняют comment `port-rdr-docker-chain`. Команда `set` у
   существующего jump и правила, не новый `add`.
3. Собственный syslog роутера не трогаем. `remote=victoria.home`
   резолвится в `192.168.80.160`, пакет уходит из `output` на порт
   `5140`. Адрес `192.168.90.1:514` для этого отправителя не нужен: это
   адрес чужого журнала, который dst-nat уже подменяет на Victoria.
   Прямой проход к контейнерам закрывает цепочка
   `chain-containers-access`. Назначение задают interface-list входа и
   выхода, не address-list.
   Jump стоит в середине `forward`, сразу перед
   `Jump to RFC SSH Chain`. Перед ним цепочка из пункта 4, перед той —
   `DUMMY2`: позже drop bogon и blacklist, сильно раньше
   `Accept New Connections` и финальных drop.
   Jump матчит новый `forward` по
   `in-interface-list=list-containers-outer` (main, guest, netinstall,
   `wan A`, `docker-infrastructure-br`) и `out-interface=docker-infrastructure-br`. Address-list на
   этом jump нет. `list-containers-veth` снят: routed-пакет на контейнер
   выходит в бридж, а не в veth. Транзит с назначением вне сети
   контейнеров до этого jump не доходит, его забирает цепочка из пункта 4.
   На anna включён `use-ip-firewall`, поэтому пакет между контейнерами
   одного бриджа тоже попадает в IP firewall. У такого пакета вход —
   veth, не `list-containers-outer`, поэтому в `chain-containers-access`
   он не заходит и доходит до `Accept New Connections`. Отдельный accept
   «containers to containers» не нужен. Новый veth на бридже в firewall
   не добавляется. Тело: accept UDP `514,5140` с
   `connection-nat-state=dstnat`, затем `reject` с
   `reject-with=icmp-admin-prohibited`, `in-interface-list=all` и comment
   `Prevent outer containers access`, затем `return`. Список `all`
   совпадает с пакетом, у которого есть входной интерфейс. `return` после
   `reject` до него не доходит, но цепочку замыкает.
   `docker-infrastructure-br` входит и в NAT, и в
   `list-containers-outer`. После dst-nat `forward` с входом бриджа
   заходит в цепочку: syslog принимает её accept, прочий новый
   `forward` с этим входом и выходом в бридж получает `reject`.
   Пакет с входом veth в список не входит. С main и netinstall syslog
   принимает тот же accept. Правило
   `Accept New Connections` не меняется. Четыре drop
   `drop new forward to 192.168.80.0/24` снимаются. Имя `victoria.home`
   на anna не меняется. На capxl `remote` остаётся `victoria.home`.
   Статическая DNS capxl для этого имени — `192.168.90.1`, чтобы журнал
   попал в dst-nat, а не на `192.168.80.160`. DNS anna не переписываем.
   Action `VictoriaRemoteSyslog` на capxl пустой: `remote=victoria.home`,
   `remote-port=5140`, `remote-log-format=syslog`, правил нет.
4. Транзит, у которого выход `docker-infrastructure-br`, а назначение
   не в сети контейнеров, идёт отдельной цепочкой
   `chain-docker-gw-transit`. Она стоит сразу после `DUMMY2` и сразу
   перед jump `chain-containers-access`. Jump общий: новый `forward`,
   `out-interface=docker-infrastructure-br`,
   `dst-address-list=!alist-fw-containers`. Подсеть записана один раз
   списком `alist-fw-containers` (`192.168.80.0/24`). `routing-mark` и
   входной interface-list на jump нет. В теле accept называет контейнер:
   сейчас `comment=byedpi-tunnel` и
   `routing-mark=rmark-docker-redirect`. Следующий прокси добавляется
   ещё одним accept перед `return`, со своим mark. `return` последний.
   Прямой заход на адрес контейнера, включая шлюз byedpi, в этот jump
   не попадает. `chain-containers-access` этот транзит не описывает.
5. К изменяемой custom-цепочке `/ip firewall nat` применяются те же
   требования непрерывности, что к custom-цепочке filter. Сразу после
   jump стоит тело, затем `return`. Между jump и телом и между правилами
   тела нет правил другой цепочки. Блок в конец nat не дописывается.
   Проверка смотрит полный список и соседей до и после блока.

## Отвергнутые альтернативы

- Оставить TCP-NAT как запасной вход по `IP:порт`. Он не масштабируется:
  на `192.168.90.1` каждый порт один, а reverse-proxy уже выбирает
  бэкенд по SNI на общем `:443`.
- Считать снятие NAT закрытием прямого HTTP. Прямой адрес контейнера
  живёт в `forward`, не в dst-nat.
- Закрыть `192.168.80.0/24` целиком, включая `output`. Тогда пропадут
  логи роутера, netwatch и socksify.
- Пускать syslog NAT по `src-address-type=local` без интерфейса. Для
  чужого журнала источник не локальный адрес роутера. Широкий
  `address-type=local` ещё и не режет подмену источника с моста.
- Публиковать syslog через `/ip reverse-proxy`. Reverse-proxy принимает
  HTTP по SNI и сам открывает бэкенд. UDP-журнала у него нет. Снятие
  dst-nat вместе с веб-портами оставляет чужой syslog на адресе роутера
  без двери в Victoria.
- Переименовать `port-rdr-docker-chain` или сменить comment jump, return
  и оставшегося правила syslog, потому что веб-порты ушли. Имя и эти
  comment сохраняются. Веб-правила удаляются, их comment уходит вместе
  с правилами.
- Вынести syslog в новую цепочку. Новая цепочка получила бы новое имя.
  После удаления TCP `9428` и `8428` в прежней `port-rdr-docker-chain`
  веб-портов уже нет.
- Закрыть прямой проход четырьмя drop в `forward` с буквальной подсетью
  `192.168.80.0/24` и входами main, guest, netinstall, `wan A`. Это не
  custom-цепочка. Общий accept новых `forward` стоит сразу после них,
  поэтому без этих drop пакет до финального drop не доходит. Тот же drop
  с main режет syslog: dst-nat уже подменил адрес роутера на
  `192.168.80.160`, и в filter это новый `forward`, не `input`.
- Менять общий accept новых `forward`, чтобы `return` из
  `chain-containers-access` дошёл до финального drop. Правило
  `Accept New Connections` принимает любой новый `forward` и стоит раньше
  финального drop. Правка этого правила шире задачи. Вместо неё остаток
  цепочки забирает `reject` `Prevent outer containers access` с
  `reject-with=icmp-admin-prohibited` и `in-interface-list=all`, и после
  него всё равно стоит `return`.
- Ставить этот drop с `in-interface-list=none`. Список `none` встроенный
  и пустой, поэтому правило не совпадает ни с одним пакетом и ничего не
  запрещает.
- Принимать byedpi внутри `chain-containers-access`. Mark byedpi — частный
  случай одного контейнера-прокси. Следующий такой прокси пришлось бы
  добавлять в цепочку, которая закрывает доступ к контейнерам.

## Риски

- Закладка на `http://192.168.80.x` или `victoria.home:порт` с main
  перестанет открываться. Снижение: шаг `forward` останавливается, если
  такая закладка всплывёт до отдельного «да».
- Устройство в docker-сети, которое шлёт журнал на `192.168.90.1`,
  проходит этот NAT: вход в `list-router-input-services` и не guest.
  Если после dst-nat вход — сам `docker-infrastructure-br`, пакет входит
  в `chain-containers-access` и syslog принимает её accept. Если вход —
  veth, jump не срабатывает, пакет принимает `Accept New Connections`.
- Транзит byedpi выходит в `docker-infrastructure-br`, хотя назначение
  в интернете. Его принимает `chain-docker-gw-transit` по
  `routing-mark=rmark-docker-redirect`. Прокси без своего accept
  возвращается из этой цепочки и на jump `chain-containers-access`
  получает `reject`: выход тот же бридж, вход outer.
