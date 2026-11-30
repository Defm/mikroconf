# 007-www-ssl-and-staged-cleanup: проектное решение

## Контекст

Jump в `chain-router-services-lan` уже ограничен
`list-router-input-services`: main, guest, docker, netinstall. `wan A`
в цепочку не входит. Тело сейчас непрерывно и кончается `return`.

DHCP и NTP внутри повторяют тот же interface-list. Второго входа в
цепочку нет, повтор ничего не решает. SNMP написан как `port=161`:
во `input` это и порт назначения, и порт источника.

`www-ssl` слушает tcp/4443, `available-from=192.168.90.0/24`. Filter
accept на 4443 нет, поэтому браузер до службы не доходит.
`chain-router-services-local` принимает только tcp/80 с `lo`. Это
внутренняя нога WebFig, не браузер на 4443.

Jump telnet стоит на всём `input` без порта. Тело считает только
tcp/23 и делает `return`. Служба telnet выключена. Два drop по
`alist-fw-telnet-ban` режут input и forward без порта. RDP — отдельный
непрерывный блок в `forward`: jump без порта, стадии только tcp/3389,
allow `192.168.168.160/28`.

## Решение

1. Повтор interface-list у DHCP и NTP снимается. Jump остаётся дверью.
2. Исключение гостя везде одно: `in-interface=!guest-infrastructure-br`.
   Сужение до `main-infrastructure-br` для этой цели не используется.
   Jump уже оставляет четыре моста, матчер снимает только guest.
3. SNMP переводится на `dst-port=161` и на этот матчер. У tcp/443 и
   tcp/445 адрес источника снимается, матчер тот же. Новый accept
   tcp/4443 вставляется перед `return` через `place-before`. Comment
   SNMP — `SNMP clients to server (w/o guest)`.
4. Comment accept приводятся к `<service> clients to server`. Правила,
   которые не принимают гостя, получают постфикс ` (w/o guest)`, включая
   SNMP. Comment у `return` не является accept службы и не
   переписывается под этот шаблон.
5. Блок telnet удаляется целиком: jump, тело, drop бана на input и
   forward, списки `alist-fw-telnet-*`. Блок RDP удаляется целиком:
   jump, тело, списки `alist-fw-rdp-*`. Соседние цепочки SSH, Winbox,
   VPN, FTP и ICMP не раздвигаются.

### Путь трафика

- DHCP и NTP с четырёх мостов списка: тот же accept. Снятие внутреннего
  interface-list путь не меняет.
- SNMP на порт назначения 161 с main, docker и netinstall: firewall
  accept. Раньше интерфейс был только main. Пакет с
  `guest-infrastructure-br` не совпадает, делает `return` и идёт к
  общему drop input. UDP с исходным портом 161 и другим назначением
  больше не принимается и идёт тем же путём. Адреса SNMP community
  остаются `192.168.90.0/24`, поэтому docker и netinstall может
  принять filter и отвергнуть служба.
- tcp/443 с main, docker и netinstall: firewall accept. Раньше адрес
  должен был быть `192.168.90.0/24`. Гость по-прежнему не совпадает,
  делает `return` и идёт дальше по input. `available-from` службы
  reverse-proxy не меняется.
- tcp/445 с main, docker и netinstall, любой адрес: firewall accept.
  Раньше только `alist-fw-smb-allow` (`192.168.90.0/24`). Гость не
  совпадает. NetBIOS 137–139 по-прежнему без accept.
- tcp/4443 с main, docker и netinstall: новый firewall accept, пакет
  доходит до `www-ssl`. Раньше filter его не принимал. Гость не
  совпадает и после `return` идёт к общему drop. `available-from`
  службы остаётся `192.168.90.0/24`, поэтому docker и netinstall может
  принять filter и отвергнуть служба.
- tcp/23: стадии больше нет. Служба telnet выключена. Адрес из
  `alist-fw-telnet-ban` больше не режется этими drop на прочих портах.
  Соседние drop manual-block и port-scanner остаются.
- forward tcp/3389: стадии и исключение `192.168.168.160/28` снимаются.
  Новый forward дальше принимает общее правило `connection-state=new`.
  Блоки VPN до RDP и FTP после него не смешиваются.

## Отвергнутые альтернативы

- Ограничить 4443 адресом `192.168.90.0/24`. Оператор выбрал
  `in-interface=!guest-infrastructure-br`.
- Оставить SNMP на `in-interface=main-infrastructure-br`. Оператор
  выбрал ту же схему исключения гостя: jump уже оставляет четыре моста.
- Оставить у SMB список адресов вместе с исключением гостя. Оператор
  выбрал только интерфейс.
- Принимать 4443 в `chain-router-services-local`. Её jump только с `lo`.
- Выпускать сертификат с IP в этой задаче.

## Риски

- SMB с docker и netinstall открывается для любого адреса. Это принятое
  расширение, не ошибка вставки.
- Filter пускает docker и netinstall на 161, 443 и 4443, а служба может
  отвергнуть их: у www-ssl и reverse-proxy это `available-from`, у SNMP
  адреса community `192.168.90.0/24`. Снижение: приёмка с main проверяет
  filter. Эти ограничения службы в задаче не выравниваются.
- Снятие telnet-ban перестаёт резать забаненный адрес на всех портах.
  Снижение: в design путь назван, служба telnet выключена.
- `add` без `place-before` унесёт 4443 в конец filter и разорвёт блок.
  Снижение: вставка только перед `return` этого блока.

## Принятый дрейф снимка

Оператор отдельно снял два маршрута `disabled=yes`. Снимок `dd7d14c`
поэтому не содержит их по сравнению с `b3395d9`: `GLOBAL AKADO`
(`0.0.0.0/0` через `10.20.225.1`) и `10.0.0.0/8` через `192.168.202.1`.
Это не действие команд 007. Принято 2026-11-26.
