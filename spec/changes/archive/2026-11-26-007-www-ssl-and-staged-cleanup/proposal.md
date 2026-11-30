# 007-www-ssl-and-staged-cleanup: www-ssl и снятие telnet/RDP

Статус: archived

## Зачем

В `chain-router-services-lan` на anna два лишних матчера. DHCP и NTP
повторяют список интерфейсов, который уже стоит на jump. SNMP с
`port=161` принимает и исходный порт 161.

Служба `www-ssl` на tcp/4443 включена, а filter её не принимает.
Прямой `https://192.168.90.1:4443/` с сервисных мостов, кроме гостя,
должен доходить до службы.

`chain-telnet-staged-control` и `chain-rdp-staged-control` снимаются
вместе с jump и связанными списками. Служба telnet уже выключена.
RDP-цепочка больше не считает перебор tcp/3389.

## Что меняется

- Только anna, `/ip firewall filter` и связанные address-list.
- У accept DHCP и NTP внутри `chain-router-services-lan` снимается
  `in-interface-list`. Ограничение остаётся на jump.
- У SNMP `port=161` заменяется на `dst-port=161`, а интерфейс — на
  `in-interface=!guest-infrastructure-br`. Сужение до main не
  используется: jump уже оставляет четыре моста, исключение гостя
  снимает только guest.
- Accept tcp/443, tcp/445 и новый tcp/4443 матчат
  `in-interface=!guest-infrastructure-br`. Адреса источника у этих
  трёх правил нет. Список `alist-fw-smb-allow` снимается, если на него
  больше никто не ссылается.
- Новый accept tcp/4443 ставится в этот же блок, перед `return`,
  командой с `place-before`. В конец filter он не дописывается и чужие
  цепочки не разрезает.
- Comment accept в этой цепочке: `<service> clients to server`. У правил,
  которые не принимают гостя, постфикс ` (w/o guest)`. У SNMP comment
  `SNMP clients to server (w/o guest)`.
- Снимаются jump, тело и address-list telnet, а также drop
  `alist-fw-telnet-ban` на input и forward. Снимаются jump из forward,
  тело и address-list RDP, включая `192.168.168.160/28`.
- Запись на anna входит в шаги задачи. После неё `doBackup` отдаёт
  снимок в прокси-репо, и приёмка идёт по этому снимку. Без записи
  снимок не меняется и критерий нечем закрыть. Агент сам
  `src/config/*.safe.rsc` не правит.
- В снимке `dd7d14c` нет двух выключенных маршрутов, которые были в
  `b3395d9`: `comment="GLOBAL AKADO"` на `0.0.0.0/0` через
  `10.20.225.1` и `10.0.0.0/8` через `192.168.202.1`. Их снял оператор.
  Команды 007 их не трогали. Удаление принято 2026-11-26.

## Вне рамок

- Сертификат с `IP:192.168.90.1`. Браузер на сам IP предупредит.
- `available-from` служб `www-ssl` и reverse-proxy. Оба остаются
  `192.168.90.0/24`. Адреса SNMP community тоже не меняются.
- Перестановка `chain-router-services-local`.
- Комментарии цепочек вне `chain-router-services-lan` и неназванные
  шаблоны comment на весь firewall.
- Политики групп пользователей, в которых есть слово `telnet`.
- `006-container-http-doors`, chr, SSH, Winbox, FTP.

## Затрагиваемые capabilities

- `firewall-input-services` — см. [`specs/firewall-input-services/spec.md`](specs/firewall-input-services/spec.md).
- `firewall-smb` — см. [`specs/firewall-smb/spec.md`](specs/firewall-smb/spec.md).

## Критерии приёмки

- [x] Блок `chain-router-services-lan` непрерывен: `jump`, тело, `return`.
  Accept tcp/4443 стоит в теле перед `return`. Между `jump` и телом нет
  чужого правила. Проверка: полный список filter в снимке прокси-репо.
- [x] У DHCP и NTP нет `in-interface-list`. У SNMP `dst-port=161` и
  `in-interface=!guest-infrastructure-br`. У tcp/443, tcp/445 и tcp/4443
  тот же матчер и нет адреса источника.
  Проверка: filter print этой цепочки в снимке.
- [x] Comment accept этой цепочки: `DHCP clients to server`,
  `NTP clients to server`, `SNMP clients to server (w/o guest)`,
  `reverse-proxy clients to server (w/o guest)`,
  `smb clients to server (w/o guest)`,
  `www-ssl clients to server (w/o guest)`.
  Проверка: comment в том же print.
- [x] Нет `chain-telnet-staged-control`, jump в неё и drop по
  `alist-fw-telnet-ban`. Нет `chain-rdp-staged-control`, jump в неё и
  `alist-fw-rdp-allow`. SSH и Winbox на месте и не разрезаны.
  Проверка: filter и address-list в снимке.
- [x] Для снятых и вставленных правил в design назван путь трафика до и
  после, включая правила непосредственно до блока и после него.
  Проверка: сверка design со снимком.
- [x] Агент не менял `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config`.
- [x] `git diff --check` без замечаний.

## Открытые вопросы

- Нет.
