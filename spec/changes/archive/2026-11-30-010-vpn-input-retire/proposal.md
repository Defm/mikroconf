# 010-vpn-input-retire: снятие входа VPN

Статус: archived

## Зачем

На anna и chr цепочка называется одинаково, роли разные. CHR —
L2TP-сервер с `enabled=yes`, вход `chain-vpn-rules` там нужен. Anna —
L2TP-клиент `chr-tunnel` на `185.13.148.14`. У anna на L2TP-сервере
задан только `keepalive-timeout`; отдельного `enabled=yes` нет. IPSec
peer и policy выключены.

Accept тела ждут входящий сервер: `dst-port=1701` и IPSec с
`alist-fw-vpn-server-addr`. Ответ клиенту приходит с порта 1701 сервера
на высокий локальный порт: `dst-port` уже не 1701. Его принимает
`connection-state=established,related`, которое стоит ниже, почти у
финальных drop. Счётчики тела нулевые не случайно: матчер не совпадает
с живым путём.

Jump `VPN Access` без порта и интерфейса. Каждый пакет input заходит
в цепочку, проходит пять accept и делает `return`. Это налог на весь
input, не только на VPN. Список `alist-fw-vpn-server-addr` на anna
нужен только этим четырём IPSec-accept.

## Что меняется

- Только anna, `/ip firewall filter` и address-list.
- Снимаются jump `VPN Access`, тело и `return` цепочки `chain-vpn-rules`.
  В теле пять accept: UDP/1701, `ipsec-ah`, `ipsec-esp`, UDP/500, UDP/4500.
- Снимаются обе записи `alist-fw-vpn-server-addr`. На этот список ссылаются
  только четыре accept тела. Запись, которая продублирована в
  `alist-fw-vpn-subnets`, в подсетевом списке остаётся.
- Два forward с comment `VPN` и nat по `alist-fw-vpn-subnets` остаются
  на своих местах.
- Запись на anna входит в шаги. После неё `doBackup` отдаёт снимок
  в прокси-репо, и приёмка идёт по этому снимку. Без записи снимок не
  меняется и критерий нечем закрыть. Агент сам `src/config/*.safe.rsc`
  не правит.

## Вне рамок

- `chr-tunnel`, выключенные IPSec peer и policy.
- Forward и NAT по `alist-fw-vpn-subnets`, исключение invalid на forward.
- `chain-router-services-lan`, `chain-detect-icmp-flood`, OSPF, CAPsMAN,
  discovery UDP/5678.
- Задержка списка соседей Winbox с Wi-Fi PRIVATE и `multicast-helper`
  на capxl.
- chr, SSH, Winbox, FTP.

## Затрагиваемые capabilities

- `firewall-vpn` — см. [`specs/firewall-vpn/spec.md`](specs/firewall-vpn/spec.md).

## Критерии приёмки

- [x] На anna нет jump в `chain-vpn-rules` и нет правил этой цепочки.
  Сразу перед бывшим блоком остаётся accept CAPsMAN, сразу после —
  первый forward с comment `VPN`. Цепочки LAN, ICMP, SSH и Winbox
  не разрезаны.
  Проверка: полный список filter в снимке прокси-репо.
- [x] Списка `alist-fw-vpn-server-addr` нет. `alist-fw-vpn-subnets`
  на месте, им пользуются оба forward `VPN`, nat туннеля и исключение
  invalid.
  Проверка: address-list, filter и nat в снимке.
- [x] `chr-tunnel` включён, IPSec peer остаются выключенными. Команды
  010 их не меняли.
  Проверка: interface и ipsec в снимке.
- [x] В design назван путь до и после для пакета input, который раньше
  делал jump и return, для входящего UDP/1701 и IPSec и для ответа
  `chr-tunnel`. Названы правила непосредственно до блока и после него.
  Проверка: сверка design со снимком.
- [x] Агент не менял `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config`. Снимок после `doBackup`
  может отличаться от HEAD — это приёмка через прокси-репо, не правка
  агента.
- [x] `git diff --check` без замечаний по файлам изменения в `spec/`
  и по прочим путям, которые правил агент. Trailing whitespace и CRLF
  в пришедшем `src/config/*.safe.rsc` критерий не проваливают: агент
  export не нормализует.

## Открытые вопросы

- Нет.
