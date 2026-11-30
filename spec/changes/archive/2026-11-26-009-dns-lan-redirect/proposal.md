# 009-dns-lan-redirect: DNS в зонтике и redirect с четырёх мостов

Статус: archived

## Зачем

Гость получает DNS `77.88.8.7` и не пользуется резолвером anna. Два
правила `dstnat` с `action=redirect` на порт 53 выключены, поэтому
запрос уходит мимо DoH роутера. UDP/53 с гостевой подсети при этом
принимает не зонтик сервисов, а `chain-dns-amp-attack`. TCP/53 эта
цепочка не видит, и пакет доходит до `#DROP UNKNOWN (INPUT)`.

Цепочка amp на anna — не приём «клиент к серверу». Jump без порта стоит
на всём `input` раньше `established,related`. `port=53,5353` совпадает
и с портом источника. Чужой UDP/53 попадает в `alist-fw-dns-amp-ban` на
10 часов, после чего режется любой input с этого адреса.

## Что меняется

- Только anna. Filter, dstnat и address-list этой цепочки. chr не
  меняется.
- `chain-dns-amp-attack` на anna снимается целиком: jump, тело, return.
  Снимаются записи `alist-fw-dns-allow` и `alist-fw-dns-amp-ban` на
  anna. Одноимённые списки на chr не трогаем.
- В тело `chain-router-services-lan`, перед его `return`, добавляются
  три accept по схеме DHCP: UDP `dst-port=53`, TCP `dst-port=53`, UDP
  `dst-port=5353`. Второго интерфейса, `in-interface=!guest-infrastructure-br`
  и address-list у них нет. Comment: `DNS clients to server` и
  `mDNS clients to server`.
- Два выключенных redirect снимаются. На их месте, сразу после правил
  ALICE и до jump `masq-docker-chain`, встаёт непрерывный блок
  `chain-dns-redirect`: один jump из `dstnat` с
  `in-interface-list=list-router-input-services`, redirect UDP/53,
  redirect TCP/53, `return`. Исключения адреса назначения нет.
- Сначала accept в зонтике, затем снятие amp, затем цепочка redirect.
  Иначе TCP/53 снова падает в `#DROP UNKNOWN (INPUT)`, а UDP/53 на
  время снятия amp остаётся без accept.
- Запись на anna входит в шаги. После неё `doBackup` отдаёт снимок в
  прокси-репо. Агент сам `src/config/*.safe.rsc` не правит.

## Вне рамок

- DHCP гостя: `dns-server=77.88.8.7` не меняется. На порт 53 его
  забирает redirect.
- tcp/443, tcp/80, tcp/445, SNMP, www-ssl и матчер
  `in-interface=!guest-infrastructure-br` у этих правил.
- Бан на 10 часов и лог `#PROP DNS FLOOD(input)` никуда не переносятся.
- `wan A` не входит в jump redirect и не входит в зонтик.
- Правила ALICE, их порядок выше нового jump, адрес
  `179.254.167.126`.
- chr, capability `dns-amp`, цепочка amp на chr.
- `008-router-services-loop`, имя `chain-router-services-loop`,
  финальный drop input и его соседи.
- Правка `USER-RULES.md` и `.cursor/agents/verifier.md`.
- Ручная правка `src/config/*.safe.rsc`.

## Затрагиваемые capabilities

- `firewall-input-services` — см. [`specs/firewall-input-services/spec.md`](specs/firewall-input-services/spec.md).

## Критерии приёмки

- [x] В снимке прокси-репо нет jump и правил `chain-dns-amp-attack` на
  anna. Нет записей `alist-fw-dns-allow` и `alist-fw-dns-amp-ban` на
  anna.
  Проверка: filter и address-list пришедшего снимка.
- [x] В теле `chain-router-services-lan` перед `return` есть UDP
  `dst-port=53`, TCP `dst-port=53` и UDP `dst-port=5353`. У трёх правил
  нет `in-interface=!guest-infrastructure-br` и нет address-list.
  Comment: `DNS clients to server` у обоих правил порта 53 и
  `mDNS clients to server` у 5353.
  Проверка: полный список filter, блок зонтика непрерывен.
- [x] Блок `chain-dns-redirect` непрерывен и стоит сразу после правил
  ALICE и до jump `masq-docker-chain`: jump с
  `in-interface-list=list-router-input-services`, redirect UDP/53,
  redirect TCP/53, `return`. Выключенных redirect с comment
  `Redirect DNS requests to router (prevent local DNS assignment)` нет.
  У jump нет исключения адреса. `wan A` в jump не входит.
  Проверка: полный список nat пришедшего снимка.
- [x] Путь до и после назван в `design.md` и сходится со снимком.
  UDP/53 и TCP/53 с четырёх мостов доходят до accept зонтика, а не до
  `#DROP UNKNOWN (INPUT)`. UDP/53 с `wan A` до бана больше не доходит.
  ALICE по-прежнему dst-nat до jump redirect. Зонтик SSH, Winbox и
  блок loop не разрезаны.
  Проверка: сверка design со снимком.
- [x] Агент не менял `src/config/*.safe.rsc`. Снимок пришёл после
  `doBackup`.
  Проверка: `git status` и история `src/config`.
- [x] `git diff --check` без замечаний.

## Открытые вопросы

- Нет.
