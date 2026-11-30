# 004-fw-router-services-fold: проектное решение

## Контекст

Снимок `src/config/anna.safe.rsc` после 002 и 003. SSH на anna и chr
устроен одинаково: jump `tcp/22,2223`, accept `alist-fw-ssh-allow`, drop
`alist-fw-ssh-ban`, стадии 5 с / 40 с / 3 мин / бан 1w3d, accept
оставшихся. `connection-state=new` только на четырёх стадиях. Статика
allow разная: на anna `192.168.90.0/24`, на chr `10.255.255.1`. Это
эталон для Winbox. Саму SSH-цепочку не меняем.

Port-knock chr пишет `alist-fw-knock*` и SSH-цепочкой не читается.
В это изменение не входит.

`chain-router-services-lan` сейчас прыгает только с
`main-infrastructure-br` и принимает Winbox 8291, SNMP 161 и WEB 80.
Раньше по пути стоит accept `port=80` «Self fetch requests»: он забирает
и ответы на fetch, и входящий www с любого интерфейса.

## Решение

1. Сначала собрать новую политику Winbox, потом снять старые accept/drop.
   Иначе с main пропадёт управление на время окна.
2. Тело `chain-winbox-staged-control` повторяет SSH, порт на jump один:
   `8291`. Стадии без `dst-port`. Allow-list новый,
   `alist-fw-winbox-allow`, три префикса без timeout. Гостевая
   `192.168.98.0/24` в лист не входит и идёт путём «стадии, затем accept
   оставшихся», как WAN и VPN.
3. Сервисы переносятся в уже существующий jump LAN, а не в новые
   `*-control`. Jump расширяется до `list-router-input-services`
   (main, guest, docker, netinstall, без `wan A`). Внутри каждый accept
   сохраняет свой матчер. Конец цепочки — `return`, чтобы чужой порт
   с этих bridge ушёл дальше по input, а не умер внутри зонтика.
4. Оба прежних accept `port=80` удаляются. С мостов новый dst-port 80
   доходит до `#DROP UNKNOWN (INPUT)`. Ответ на `/tool fetch`, уже
   `established,related`, по-прежнему берёт позднее правило established.
   Единственный новый accept :80 — внутренняя нога WebFig с `lo`.
5. После снятия Winbox-drop цепочка WAN пустая. Пустой jump не оставляем.
6. WebFig публикуется записью reverse-proxy с comment
   `https://webfig.anna.home`, как у остальных SNI. Клиентский accept :443
   для `192.168.90.0/24` уже в LAN-цепочке. Бэкенд — HTTP `www` на
   `192.168.90.1:80`: jump `in-interface=lo` в
   `chain-router-services-local`, внутри accept `tcp dst-port=80` и
   return. Отдельный DNS не нужен. Прямой :4443 не открывается.
7. `/ip proxy` — одиночный объект, его нельзя удалить из меню. Снимаем
   access, ставим `enabled=no`, снимаем filter :8888 и висячие связи.
   Порядок: filter и access, затем DNS и forwarder, затем листы и запись
   `/30` в local-subnets, затем адреса, членство в `list-trusted` и мост.

### Состав chain-router-services-lan

- DHCP: udp 67,68, `in-interface-list=list-router-input-services`,
  comment `DHCP clients to server`.
- NTP: udp 123, тот же список, comment `NTP clients to server`.
- reverse-proxy: tcp 443, `src-address=192.168.90.0/24`,
  comment `clients to reverse-proxy`.
- SMB: tcp 445, `src-address-list=alist-fw-smb-allow`,
  comment `clients to smb`.
- SNMP: udp 161, `in-interface=main-infrastructure-br`.

### Traffic-destiny

- Winbox с трёх сетей allow: сразу `accept` в staged-цепочке. Раньше
  с main это делала LAN-цепочка, с docker и netinstall пакет доходил
  до финального drop после стадий без accept.
- Winbox с гостевой, WAN, VPN и прочих адресов: стадии и accept
  оставшихся, пока нет бана. Раньше `wan A` резался отдельным drop,
  остальные new после return падали в финальный drop.
- Источник в `alist-fw-winbox-ban` и пакет tcp/8291 отбрасывается внутри
  `chain-winbox-staged-control`. Прежние drop на input и forward без
  порта снимаются.
- DHCP и NTP с четырёх bridge списка: тот же accept, другое место
  правила. С `wan A` по-прежнему нет accept.
- SMB с `alist-fw-smb-allow`: тот же accept внутри LAN-цепочки.
  NetBIOS 137–139 по-прежнему без accept.
- tcp/443 с `192.168.90.0/24`: тот же accept, включая новый SNI
  `webfig.anna.home`. Прочие источники :443 — финальный drop.
- SNMP только с `main-infrastructure-br`. С остальных bridge списка
  правило не совпадает, цепочка делает return, дальше финальный drop,
  как и раньше, когда jump был только с main.
- Новый tcp/80 с моста на роутер: финальный drop. Раньше его принимал
  «Self fetch requests». Тот же порт с `lo` принимает
  `chain-router-services-local`.
- tcp/8888: финальный drop и с main, и с `wan A`. Раньше с main был
  accept, с `wan A` отдельный drop без лога `#DROP UNKNOWN`.
- Имена grafana/influx и `172.16.0.16/30`: записей не остаётся.
  Клиентский резолв этих имён пропадёт. VPN-accept по
  local-subnets этот префикс больше не считает локальным.

## Отвергнутые альтернативы

- Оставить отдельные `chain-dhcp-server` и соседей. Оператор выбрал
  один зонтик и пересмотр требований 002/003.
- Winbox только с `list-winbox-allowed` и drop остальных. Оператор
  выбрал полный путь SSH, включая accept оставшихся.
- Глушить гостевую отдельным drop. Гостевая идёт тем же путём, что WAN.
- Переносить filter tcp/8888 в зонтик. Прокси упраздняется.
- Публиковать www на мостах. Снаружи веб-морда идёт на :443.
  Внутренний HTTP принимается только с `lo`.
- Снимать четыре пустых листа на chr. Устройство вне рамок.
- Открывать tcp/4443 всей сети `192.168.90.0/24` заранее.

## Риски

- Accept оставшихся пускает медленный Winbox с любого адреса, пока
  источник не наберёт бан. Это тот же риск, что у SSH :2223. Снижение:
  стадии и бан внутри цепочки, выкат только после явного «да».
- Окно без Winbox, если снять старый accept раньше новой цепочки.
  Снижение: порядок шагов 1, затем проверка с main до следующих групп.
- Гостевой DHCP сломается, если accept переедет в зонтик раньше, чем
  jump расширится на `list-router-input-services`. Снижение: один шаг
  меняет jump и тело вместе.
- Hairpin на www-ssl :4443 не доходит до службы: вход `lo` режется
  общим drop, а reverse-proxy говорит с бэкендом по HTTP. Снижение:
  бэкенд перенесён на `www:80`, accept только в цепочке `lo`.
- Снятие `/30` из local-subnets меняет матч VPN только для этого
  префикса. Других адресов на мосте нет.
