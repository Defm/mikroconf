# 017-chr-telemt-post-upgrade: проектное решение

## Контекст

Живой контур на CHR (снимок 2026-12-10): контейнер `telemt`, образ
`ghcr.io/telemt/telemt:latest`, `RUST_LOG=error`, healthcheck `good`.
Toml на устройстве — дефолт 3.5.17 (`new.toml`). Операторский
`config.toml` — прежний контур, сейчас не смонтирован как действующий.

Публичный TCP 443 уходит dst-nat на HAProxy, не на veth telemt. Caddy
слушает 1443 и маскировочный сайт. Контейнер telemt в docker-bridge,
mount каталога `/etc/telemt` writable. `privileged` не включён.

Практика сообщества (handoff и релизы 3.5.x) и официальные compose
GitHub — разные профили окружения, не «включить все ключи дефолта».

## Решение

### Три стадии

1. **Планирование с проработкой** — этот spec: оверлей, hop MSS, порядок
   NAT как на anna, клиентский пол WEB.
2. **Реализация** — локальный слитый toml и целевой пин `3.5.17`. На
   устройство не пишем, пока нет согласия на практику.
3. **Практика на устройствах** — CHR: toml, пин, healthcheck на оверлее,
   сужение 9090/8088, restore клиентов, опыт MSS, ME по факту Direct,
   WEB отдельно.

### Оверлей toml

База — дефолт 3.5.17. На него кладётся операторский контур. Новые ключи
3.5.17 (ME writers, `[web]` выключенный, STUN, logging, conntrack_control
с `inline_conntrack_control=false`) остаются, если не спорят с оверлеем.

| Берём из операторского toml | Оставляем дефолт 3.5.17 | Не переносим |
|---|---|---|
| `[general.modes]` только `tls` | новые ME/keepalive/stun-ключи | `tls_domain` «Петрович» |
| пользователи и их лимиты (без значений в spec) | `[web] enabled=false` до стадии 4, затем `true` при живом `tls`; `[web.limits]` дефолта | `use_middle_proxy=true` |
| `public_host` / `public_port`; `announce` listener как `public_host` | `config_strict=false` | `metrics_whitelist` с `0.0.0.0/0` |
| свой `tls_domain` / `mask_host` / `mask_port` на Caddy `:1443` | `unknown_sni_action=drop` (согласовано) | `client_mss`, `client_mss_bulk`, `synlimit` |
| `proxy_protocol=true` | `gray_action` и прочая структура `[server.api]` 3.5.17 | trusted CIDR `/0` у PROXY |
| `auth_header` API (значение не в spec) | `mask_dynamic` при явном `mask_host` не нужен | дефолтный пользователь `default` |
| `default_dc` | лишние `[timeouts]` 3.5.17 сверх двух операторских | `middle_proxy_nat_ip` (пока ME выкл.; дефолт — STUN probe) |
| `disable_colors=true` | `prefer_ipv6`, `fast_mode`, `log_level`, NTP, telemetry, network — совпадают | строка `synlimit = "false"` |
| `metrics_port=9090` (bind `0.0.0.0`, без `metrics_listen`) | `listeners = []` в дефолте заменяем операторским `[[server.listeners]]` | |
| API whitelist: `127.0.0.0/8` плюс `172.17.0.0/29` | `reuse_allow=false` | |
| пересечение `[timeouts]`: `client_first_byte_idle_secs`, `client_handshake` | | |

Обязательные правки совместимости с 3.5.17:

- в API whitelist есть loopback (`127.0.0.0/8` или `/32`). Иначе
  liveness бьёт в `:9091` с localhost, `gray_action=drop` закрывает
  сокет без HTTP — тот же текст `invalid HTTP response headers`;
- плюс docker-подсеть панели и LAN, с которых ходят к API;
- metrics whitelist без `0.0.0.0/0`;
- `proxy_protocol_trusted_cidrs` — пир, с которого telemt **видит**
  PROXY, не `/0`. С 3.4.11 источник проверяется до разбора заголовка.
  HAProxy veth `192.168.97.4/32` плюс шлюз docker-бриджа `172.17.0.1/32`:
  фронт на другом мосту, внутри контейнера пир часто оказывается шлюзом.

`use_middle_proxy=false` на старте. Включение ME — отдельный шаг
практики, если restore покажет отказ Direct.

Секреты и имена пользователей в spec не копировать. Оверлей живёт в
`doc/internal/` (уже в `.gitignore`).

### MSS, synlimit и окружение

`client_mss=tspu` (92) — `TCP_MAXSEG` на сокете listener telemt. Режет
сегменты того hop, где клиент завершает TCP с telemt.

```mermaid
flowchart LR
  client[Клиент]
  wan[WAN CHR]
  hap[HAProxy]
  telemt[telemt listener]
  client --> wan --> hap --> telemt
```

HAProxy в stream терминирует клиентский TCP и открывает новый до
контейнера. Тогда tspu на telemt пилит HAProxy↔telemt, а не клиент↔WAN.
TSPU на этом hop не видит то, что видит клиентский DPI.

`synlimit` ставит netfilter в netns процесса. Нужны `CAP_NET_ADMIN` и
образ `prod-netfilter` (iptables/nft/conntrack). Официальные решения
GitHub:

- `docker-compose.yml` — distroless `prod`, только `NET_BIND_SERVICE`;
- `docker-compose.netfilter.yml` — `prod-netfilter` + `NET_ADMIN`;
- `docker-compose.host-netfilter.yml` — host network + `NET_ADMIN`.

Telemt не пишет sysctl и persistent iptables и не синхронизирует MSS
с synlimit. За прокси все SYN в контейнере с одного адреса фронта:
один bucket, RST всем.

На CHR нет `cap_add`. `privileged=yes` снимает изоляцию RouterOS и не
заменяет документированный `CAP_NET_ADMIN`. Этот путь отвергнут.

Следствие: в оверлее synlimit выключен, `client_mss` нет.

Это два разных рычага, их нельзя смешивать с mangle L2TP.

**PMTU / VPN.** `change-mss` на CHR (`new-mss=1390`, `all-ppp`) —
чтобы сегмент влез в туннель, когда ICMP «fragmentation needed»
теряется. Это не анти-DPI.

**FakeTLS / ТСПУ.** DPI на мобильных (МегаФон/МТС, полевые отчёты
2026) роняет **ServerHello ~200 байт одним TCP-сегментом** по
размеру/сигнатуре: без ACK, ~16 ретрансмитов, сессия мёртвая.
`client_mss = "tspu"` (92) режет этот ответ на ~3 сегмента. Пресеты
telemt: `extreme-low`=88, `tspu`=92, `2in8`=256. 256 уже не режет
~202-байтный ServerHello — сигнатура снова в одном сегменте
([telemt#844](https://github.com/telemt/telemt/issues/844)).

Без `client_mss_bulk` низкий MSS держится на **всё** соединение в
обе стороны: множитель `ceil(1460/92)` ≈ 16× pps. Хостеры банили
ноды как flood (~51 000 pps при ~59 Мбит/с, средний пакет 145,5).
С `client_mss_bulk` listener сразу на bulk (ClientHello не режется);
ServerHello telemt пишет кусками `MSG_EOR` размером `client_mss`.
Клиент должен кончаться в telemt: TCP/TLS-прокси **может склеить
куски** ([telemt#871](https://github.com/telemt/telemt/pull/871)).
Сплит ClientHello через маленький SYN-ACK MSS помогает только DPI
без реассемблера; волна июня 2026 склеивает поток до JA4.

**SYN-limit.** Per-source token bucket на SYN listener-порта
(`iptables`/`nftables`/`pf`). Режет активный проброс прокси, не
размер сегмента. Нужен `CAP_NET_ADMIN` и образ `prod-netfilter`.
За прокси все SYN с одного адреса фронта — один bucket, RST всем.

**Когда применять.** Голый listener к клиенту и живой симптом
(мобильный FakeTLS падает на ServerHello, прямой захват видит
один ~200-байтный сегмент) — тогда `client_mss="tspu"` и при
медленной медиа `client_mss_bulk`. Synlimit — только если на
listener видны чужие SYN, не через балансировщик. Не включать
«на всякий случай»: Latest 3.4.18 прямо предупреждал, что за
TCP-фронтом эти ключи ломают или бесполезны.

**Почему не на CHR сейчас.** `FRONT_tls` общий на FakeTLS, Caddy и
glider. MSS в SYN/ACK **до SNI**: `bind … mss 92` или WAN
`change-mss=92` на `:443` ударит и настоящий HTTPS. `client_mss` в
контейнере пилит hop HAProxy↔telemt; на WAN HAProxy читает поток
и пишет клиенту крупными кусками (`tcp-smart-accept` /
`tcp-smart-connect` как раз копят ACK и данные). Практика 3.5:
живых `tcp-mss` нет, FakeTLS без tspu жив. Запись MSS/synlimit
не делаем, пока нет раздельного FakeTLS-listener или захвата,
что DPI роняет ~200-байтный ServerHello на WAN.

Практика 3.5 (2026-12-11). Живой `haproxy.cfg` на CHR: `FRONT_tls` —
`mode tcp`, SNI inspect (`tcp-request inspect-delay`),
`default_backend BACK_telemt`; `BACK_telemt` — `mode tcp`,
`send-proxy-v2`. Директив `tcp-mss`, `tune.tcp.mss` и clamp MSS нет.
Снимок mangle: `change-mss` `new-mss=1390` только на `all-ppp` и
`alist-fw-vpn-subnets` (L2TP/IPsec). WAN FakeTLS этот clamp не видит.

### NAT 9090 и 8088

Снимок CHR 2026-12-10. Новую цепочку не создаём. Гостя на CHR нет
(`guest-infrastructure-br` отсутствует) — матчер `in-interface=!guest…`
и постфикс `(w/o guest)` здесь не нужны.

#### Соседи блока `port-rdr-docker-chain`

Полный `/ip firewall nat`, непрерывный кусок:

| Порядок | chain | comment | действие |
|---|---|---|---|
| перед блоком | `srcnat` | `masq docker` | masquerade `172.17.0.0/28` |
| jump | `dstnat` | `port-rdr-docker-chain` | jump, только `protocol=tcp`, **без** `dst-address-list` и **без** `in-interface` |
| jump (self) | `output` | `port-rdr-docker-chain (self)` | тот же `jump-target`, тоже любой TCP |
| тело | `port-rdr-docker-chain` | `port-rdr-docker-chain-haproxy-443` | dst-nat `:443` → `192.168.97.4`, `dst-address-list=alist-nat-external-ip` |
| тело | то же | `port-rdr-docker-chain-caddy 8000,4430 (tcp)` | `:8000,4430` → `172.17.0.4`, тот же `alist-nat-external-ip` |
| тело | то же | `port-rdr-docker-chain-caddy 80,1443 (tcp)` | `:80,1443` → `172.17.0.4`, тот же список |
| тело | то же | `port-rdr-docker-chain-caddy 80,1443,8000,4430 (udp)` | `disabled=yes` |
| тело | то же | `port-rdr-docker-chain-telemt (metrics)` | `:9090` → `172.17.0.2`, `dst-address-list=alist-nat-external-ip`, без `in-interface-list` |
| тело | то же | `port-rdr-docker-chain-telemt (web-ui) 8088` | `:8088` → `172.17.0.3`, тот же dst-list, без `in-interface-list` |
| тело | то же | `port-rdr-docker-chain-hermes (open-AI API server) 8642` | `:8642` → `172.17.0.7` |
| тело | то же | `port-rdr-docker-chain-hermes (dashi) 9119` | `:9119` → `172.17.0.7` |
| `return` | `port-rdr-docker-chain` | `port-rdr-docker-chain` | return |
| после блока | `srcnat` | `ANNA - VPN masq…` | masquerade, `disabled=yes` |

У anna jump несёт `dst-address-list` и `in-interface-list`. На CHR jump
глобальный: любой TCP dstnat и любой TCP output попадают в тело. Узкие
матчеры живут на правилах тела. Telemt 9090/8088 уже с
`dst-address-list=alist-nat-external-ip`. Hermes `:8642`/`:9119` по-прежнему
ловят порт на любом назначении.

Второй jump (`output`) стоит между jump `dstnat` и первым правилом тела.
Это раскладка снимка, не режем её. Чужие правила тела (HAProxy, Caddy,
hermes) не сдвигаем и не разрезаем.

#### Путь до сужения

```mermaid
flowchart TD
  wan["WAN TCP :9090 / :8088 на публичный IP"]
  lan["LAN/VPN TCP на любой адрес CHR :9090 / :8088"]
  self["output роутера, тот же порт"]
  jump["jump dstnat и jump output"]
  body9090["dst-nat 9090 → 172.17.0.2"]
  body8088["dst-nat 8088 → 172.17.0.3"]
  fwd["forward: Accept New Connections"]
  wan --> jump
  lan --> jump
  self --> jump
  jump --> body9090
  jump --> body8088
  body9090 --> fwd
  body8088 --> fwd
```

WAN `:9090`/`:8088` после dst-nat становится новым `forward` на veth.
Filter CHR принимает его правилом `Accept New Connections`
(`connection-state=new`) раньше drop WAN. Сужение **nat** — фактический
замок: filter сам WAN на эти порты не режет.

Прямой путь без этого dst-nat остаётся: DNS `telemt.chr.home` =
`172.17.0.2`, `webui.chr.home` = `172.17.0.3`. Панель к API `:9091`
ходит по docker-бриджу, не через `:9090`. Hairpin на публичный IP с LAN
уже не собран: loopback-detect и NAT Loopback masquerade выключены.

#### Контейнер ↔ контейнер — не этот NAT

На anna (006, затем 010–015) контейнер с контейнером ходит по бриджу:
jump `chain-containers-access` смотрит `in-interface-list=list-containers-outer`,
вход veth в список не входит, пакет jump не берёт. Dst-nat
`port-rdr-docker-chain` — чужой журнал на адрес **роутера**, не east-west.

На CHR то же east-west: `172.17.0.3` → `172.17.0.2:9091` (панель → API)
и прямой DNS `telemt.chr.home` / `webui.chr.home` на veth. Этот путь
dst-nat 9090/8088 не использует и после правки не меняется. На CHR нет
`chain-containers-access`; east-west закрывать в 017 не будем.

Сужение 9090/8088 — только публикация **адреса роутера**, как syslog
на anna, не как reverse-proxy HTTP.

#### Путь после сужения (закрыто)

Jump и `return` на месте. Jump CHR глобальный (WAN должен доходить до
HAProxy `:443`) — матчеры anna-уровня ставим **на тело** telemt, не на
jump. Команда `set` двух существующих правил, не `add` копий.

На обоих правилах telemt:

- `dst-address-list=alist-nat-external-ip` — как HAProxy/Caddy, согласовано,
  на живом CHR уже стоит;
- `in-interface-list=list-FW-allow-router-services-LAN` — **на этой цепочке
  нельзя.** Цепочка прыгает и из `dstnat`, и из `output` (self). RouterOS
  отвечает `incoming interface matching not possible in output chain`.
  `src-address-list` по-прежнему не ставим.

WAN на публичный IP `:9090`/`:8088` после только `dst-address-list` по-прежнему
попадает в dst-nat: назначение как раз внешний адрес. Чтобы убрать WAN, нужна
отдельная развилка: новая цепочка только из `dstnat` с `in-interface-list`,
либо вынести два правила telemt из тела, которое шарит `output`. Это уже не
`set` в существующем теле. До отдельного согласия не делаем.

Порядок тела, HAProxy, Caddy, hermes не трогаем. Литералов префиксов
в правилах нет.

Совпавший пакет сейчас: TCP на адрес из `alist-nat-external-ip`
`:9090`/`:8088` с любого интерфейса, включая WAN, → dst-nat → `forward`
`Accept New Connections`.

Несовпавший:

| Кто | Почему dst-nat telemt не берёт |
|---|---|
| Заход на LAN-IP CHR или на veth `:9090`/`:8088` | назначение не в `alist-nat-external-ip`; LAN/VPN берут DNS на veth |
| Контейнер ↔ контейнер | этот NAT и раньше не участвовал |

WAN на публичный IP этих портов **совпадает**. Закрыть его
`in-interface-list` на текущей цепочке нельзя: она общая с `output`.

Hermes `:8642`/`:9119` после этой правки по-прежнему открыты с WAN.
Это вне рамок 017.

#### Отвергнутые варианты источника

- **A/B `src-address-list`** (`alist-fw-local-subnets`, копии с
  `l2tp-active-clients`) — путают east-west с публикацией адреса
  роутера. На anna 006/015 вход задаёт interface-list.
- Дописать `192.168.90.0/24` в `alist-fw-local-subnets` — список стоит
  на VPN `forward`, семантика шире метрик.
- Узкий jump CHR — сломает WAN `:443` на HAProxy.

### WEB: зачем клиенту и какой пол версий

WEB не заменяет FakeTLS. Это второй транспорт: `tg://webproxy`, секрет
`plain`/`dd`, не `ee`. Оператор согласовал запускать **обе схемы
синхронно**: `tls`/`ee` и WEB на одном `:443` (SNI-split). FakeTLS не
снимают. Кто ниже пола или не проверен (два Android) остаётся на `ee`.
Кто на полу (Mac Desktop/native, iPhone, iPad) может взять WEB, когда
включится стадия 4 и будет край.

#### Зачем WEB (клиент / DPI)

Обычный MTProxy FakeTLS (`ee`) эмулирует TLS. Современный DPI отличает
эту эмуляцию от настоящего HTTPS. WEB открывает скрытый WebView
платформы: наружу идёт настоящий TLS браузерного движка на `:443` с
валидным сертификатом края. Сеть видит «зашли на сайт». Неаутентичные
запросы отдают decoy, не handshake MTProxy. Ссылка и настройки — тип
WEB, порт 443 подразумевается.

Это не бесплатно: клиент исполняет страницу провайдера в фоне (предупреждение
Desktop 7.1.2); звонки через WEB в плане tdesktop не поддерживаются;
нужна новая ссылка, старый `ee` не «переобуется».

#### Пол клиентов (декабрь 2026)

| Клиент | Пол, ниже которого WEB нет | Замечания |
|---|---|---|
| Telegram Desktop (Windows, Linux, macOS Qt) | 7.1.0 (август 2026) | На Windows брать **7.1.2+**: в 7.1.2 починили часть WEB-прокси |
| Telegram для iOS / iPadOS | **13.0** (8 октября 2026) | Только carrier `https`, не `https-lanes`. Клиент 13.0 требует **iOS/iPadOS 15+** (iOS 13/14 отрезаны) |
| Telegram для Android | **12.10.4+** (сентябрь 2026; в 12.10.7 — fallback Huawei) | Экспериментально; нужен актуальный Android System WebView |
| Нативный Telegram for macOS (не Desktop) | тип WEB в настройках | В парке 13.1.0, тип WEB виден — на полу |
| Telegram X, web.telegram.org, сторонние клиенты | нет | Остаются на FakeTLS |

Ссылка `https://t.me/webproxy?...` в браузере сейчас открывает чужой канал;
клиентам давать `tg://webproxy?server=…&secret=…`.

В парке есть устройства iOS. Решение закрыто: `web.carrier = "https"`,
массив `carriers` не включать. Metadata-free iOS игнорирует negotiation
и берёт только фиксированный `carrier`; `https-lanes` этот клиент не
умеет. Если iOS всё же пришлёт набор capabilities, Telemt пересекает его
с `{https}` и пустой результат отвергает.

#### Инвентарь парка (шаг 1.3)

Классы сняты с оператора 2026-12-10. Имена хостов и учёток в spec не
пишем: учётки живут в `doc/internal/telemt-tg-ptoxy/config.toml`.

Версии с этого Mac (2026-12-10): бандлы в `/Applications`, `sw_vers`.
Тип WEB в настройках оператор проверил на обоих клиентах Mac, iPhone
и iPad. Android с машины не ответил (`adb` пуст); тип WEB на двух
Android оператор не подтверждал.

| Класс | Продукт | Версия / ОС | К полу WEB |
|---|---|---|---|
| iPhone | Telegram для iOS | номер не снимали; тип WEB в настройках есть | **на полу** |
| iPad | Telegram для iPadOS | номер не снимали; тип WEB в настройках есть | **на полу** |
| Mac, Qt | Telegram Desktop `com.tdesktop.Telegram` | **7.3.2** / macOS **15.8**; тип WEB есть | **на полу** (не ниже 7.1.2) |
| Mac, native | Telegram for macOS `ru.keepcoder.Telegram` | **13.1.0** / macOS **15.8**; тип WEB есть | **на полу** |
| Android, два устройства | Telegram для Android | не снята; WebView не смотрели | не проверено |

Android «не проверено» больше не блокирует включение WEB как второй
схемы. Эти два клиента остаются на FakeTLS. Числовые версии iOS для
шлюза не нужны: тип WEB в клиенте уже виден.

Необязательно для старта WEB: версия Telegram и System WebView на
Android, либо та же проверка «тип WEB есть в настройках» — тогда и
они смогут пересесть на WEB, FakeTLS всё равно не снимаем.

Четыре carrier — способ гонять кадры MTProxy между WebView и telemt:

- `https` — один общий канал: `POST /api/v1/up` и long poll
  `GET /api/v1/down`. Достаточно HTTP/1.1. Поток чата и медиа делят
  одну очередь (head-of-line на уровне WEB). Единственный режим, который
  умеет текущий Telegram iOS.
- `https-lanes` — отдельная пара up/down на каждый логический поток,
  заголовок `X-Lane-ID`. Нужен публичный HTTP/2. Медленный поток не
  душит соседний на уровне WEB. iOS без negotiation на него не сядет.
- `websocket` — один WebSocket на всю сессию (`GET /api/v1/ws`). Нужен
  HTTP/1.1 Upgrade. Обрыв сокета роняет всю сессию.
- `websocket-lanes` — WebSocket на каждый поток; обрыв одной полосы
  соседей не закрывает. WebKit на iOS/macOS сериализует handshake —
  для iPhone не цель.

`web.carriers` как массив включает одноразовый negotiation при старте
сессии; `carrier` остаётся запасным. Для смешанного парка с iOS
negotiation не включаем: iOS всё равно возьмёт только `https`, а
неверный единственный `carrier` отрежет телефон.

#### Шлюз стадии WEB

Инвентарь Mac/iOS закрыт. Имя WEB-хоста и секреты в spec не пишем:
они в операторском toml. Миграция «все на WEB, FakeTLS снять»
запрещена.

Край (2026-12-11). Оператор выбрал новый поддомен (не apex: apex
остаётся FakeTLS) и пустой `base_path` (корень, ссылка v1). Первый
выбор «TLS в telemt» **несовместим с 3.5.17**: WEB не терминирует
TLS, ждёт внешний HTTPS и отдаёт **plain HTTP/1.1** на listener
`transport = "web"`. Сертификат и ACME — у Caddy (`:80` / `:1443`).
Рабочий hop на CHR:

1. HAProxy `:443` stream: этот SNI → Caddy, не default FakeTLS.
2. Caddy терминирует TLS, `reverse_proxy` HTTP на telemt WEB.
3. Telemt: отдельный listener `transport = "web"`,
   `[web] enabled=true`, `carrier = "https"`, `carriers` выкл.,
   vhost + decoy + профили. FakeTLS-listener и `ee` не снимать.

Caddy и telemt уже в одной docker-сети — HTTP между ними без
публичного NAT. Лимиты WEB по IP клиента требуют L7 и один
`X-Forwarded-For`, не L4 `send-proxy-v2` на общий listen Caddy.
`HIGH_LOAD` telemt прямо запрещает переиспользовать L4 PROXY-backend
FakeTLS для WEB.

Согласие: Caddy только для этого WEB-хоста. На CHR записаны
HAProxy (SNI → отдельный backend), Caddyfile (ACME +
`reverse_proxy` на telemt `:18080`) и toml (`[web] enabled=true`,
listener `transport=web`). Restart Caddy → telemt → HAProxy и
`doBackup` прошли 2026-12-11: telemt `healthy`, caddy/haproxy
`running`.

Маркер края 2026-12-14. До правки: SNI `www` и apex открывали TLS,
SNI WEB-хоста обрывал handshake (`Cipher` пустой). На общий
`:1443` Caddy PROXY шёл только с WEB-backend (`send-proxy-v2`);
остальные сайты Caddy — без него. Оператор согласовал снять
`send-proxy-v2` только у этого backend и перезапустить `haproxy`.
FakeTLS-backend с `send-proxy-v2` не менялся. Копия cfg до правки:
`docker/runs/haproxy/haproxy.cfg.bak-20261214`.

После рестарта с Mac: WEB-хост — TLS и HTTP `404`, тело decoy
Caddy `:80` (`Nothing there`), заголовок `Via: Caddy`. `www` и
apex — HTTP `200`. Это маркер пути клиент → HAProxy → Caddy →
telemt WEB → decoy, не таймаут handshake. Адрес клиента в лимитах
WEB пока адрес фронта.

iPhone после этого маркера не подключился. Ответ WEB-хоста нёс
`Alt-Svc: h3=":1443"`: слушатель Caddy на `:1443` объявлен как
`protocols h2 h3`, а публичный UDP `1443` на CHR выключен. Curl
заголовок игнорирует, WebKit на iPhone уходит в HTTP/3 и не
дозванивается. 2026-12-14 по согласию оператора на сайте WEB-хоста
добавлен `header { -Alt-Svc }`, перезапущен только `caddy`. Общий
`protocols h2 h3` остальных сайтов не менялся. Копия Caddyfile:
`docker/runs/caddy/caddy_setup/Caddyfile.bak-20261214`.

Приёмка WEB 2026-12-14. После снятия `Alt-Svc` путь TLS/decoy жил,
но `tg://webproxy` на iPhone (и Mac WebKit) получал local `404` с
телом `not found\n` (10 байт) и `Cache-Control: no-store`: telemt
узнавал capability, но не выпускал bootstrap. Conntrack на CHR:
Caddy → telemt WEB с флагом SRCNAT (`masq docker` на
`172.17.0.0/28`), `reply-dst-address=172.17.0.1`. Для telemt
TCP-peer — шлюз бриджа. В `web_trusted_proxy_cidrs` был только
`172.17.0.4/32` → `client_ip` пустой → private not-found.
Исправление: trusted `172.17.0.0/28` (вся docker-подсеть CHR).
Проба bridge и iPhone — OK.

Trusted CIDR **не** подставляет реальный IP клиента в XFF: он только
разрешает читать один XFF от peer. Без L4 PROXY на Caddy
`{remote_host}` = адрес HAP.

Follow-up B (2026-12-15), что уже на CHR:
- отдельный listen Caddy `CADDY_WEB_PORT=2443`, сайт `go` только на нём;
- MAIN `:1443` без `send-proxy` (остальные SNI);
- filter CADDY INP/FWD/OUT включает `2443`;
- env `CADDY_WEB_PORT=2443`; telemt WEB `9443`, Caddy
  `reverse_proxy` → `telemt.chr.home:9443`;
- в `alist-nat-preserve-wan-ip` добавлен `172.17.0.0/28`, чтобы
  HAP→docker не SNAT’ился (`masq` «all WAN allowed»): peer Caddy
  стал `192.168.97.4`, не `172.17.0.1`.

PROXY на `:2443` **не включён**: `BACK_caddy_web` →
`caddy.chr.home:2443` без `send-proxy` / `send-proxy-v2`. Любой
`send-proxy`/`send-proxy-v2` на этот backend даёт клиенту TLS EOF
на `go` (apex на `:1443` жив). Caddy stock `v2.11.3`;
`listener_wrappers.proxy_protocol` + `tls` на WEB-listen пробовали
с `ignore`/`reject`, allow `/28` и `192.168.97.0/29`, PROXY v1 и v2 —
симптом один. Реальный client IP в XFF этим путём пока не получен.
Пока XFF/peer для WEB = HAP `192.168.97.4` (после NAT-fix).

Пилот caddy-l4 на том же `:443` (2026-12-15) прерван: stop Caddy
ломает агентский hop (SNI `proxy` → glider; certs с Caddy). Precondition:
из агента не останавливать `caddy`/`glider`. Образ
`alexandzors/caddy:latest-l4` оставлен; схема края пока HAP.

Вариант A (утверждён и применён 2026-12-15): HAP остаётся на `:443`.
Для SNI `go.usetheforce.io`: `FRONT_tls` → `BACK_go_l4loop` →
`127.0.0.1:9444` с `send-proxy-v2`; `FRONT_go_https` bind
`accept-proxy` + TLS terminate (PEM с ACME go); `X-Forwarded-For` =
`%[src]` (после PROXY — IP клиента, не `127.0.0.1`); backend HTTP →
telemt WEB `:9443`. Без PROXY на loopback `%[src]` был бы loopback.
Stream для FakeTLS, сайтов Caddy и `proxy`→glider не меняли;
`caddy`/`glider` не останавливали. В `web_trusted_proxy_cidrs` —
`172.17.0.0/28` и пир HAP `192.168.97.4/32`;
`web_client_ip_source = "x_forwarded_for"`. Проба: TLS go OK;
временный `X-Variant-A-Src: %[src]` = egress клиента
`46.39.51.193` (не HAP); decoy GET `/` → `server: Caddy` (ожидаемо,
`http_upstream` → Caddy `:80`). Откат: bak `haproxy.cfg` + restart HAP.

Decoy WEB: telemt `http_upstream` → Caddy `:80` → `/srv` как apex.
Проба: `https://go…/` и `https://usetheforce.io/` — одинаковое тело
(33195 B). Bridge `?bridge=` — telemt.

### Снимок конфигов сервисов (приёмка)

Живые файлы края — артефакт задачи и приёмки, не содержимое Git.
Каталог `src/containers/` (gitignore кроме `README.md`):

- обязательно: `haproxyfile.live`, `telemtfile.live`,
  `caddyfile.live`, `gliderfile.live`;
- смежные: `telemt-webuifile.live`, `hermesfile.live`,
  `gitwatchenvs.live` (gitwatch конфигурируется только env
  `GITWATCH_ENVS`, app-файла нет).

Сверять маркеры варианта A по снимку, без вывода секретов в чат.

### Наблюдение WEB: критерии и рекомендации

Канон upstream (telemt `docs/WEB/WEB_PROXY` + `PROXY_PING`, 3.5.17) +
практика 017. Секреты в design не копировать.

**Полный пакет наблюдения (часть приёмки)** — отдельный файл:

[`web-observation.md`](web-observation.md)

Там же, явно:

1. **Сценарные тесты ST-01…ST-10** (шаги, ожидание, связь с M/S).  
2. **Накопляемая синтетическая оценка** на окне 2–24 ч: ряды сэмплов,
   компоненты A_*, формула Score, порог ≥85.  
3. **Тюнинг** §3: что не ломать на крае A; таймауты/long-poll;
   latency vs UI ping; capacity; trust/XFF; decoy; наблюдаемость.

Ниже — краткие таблицы M/S (детали и ST — в `web-observation.md`).

**Измеримые (M1–M11):** liveness; `RUST_LOG=error`; TLS go; XFF=client
после PROXY-loop; trusted HAP; decoy≠private 10B; bridge; FakeTLS
concurrent; caddy/glider up; runtime WEB; снимок `src/containers/`.

**Субъективные (S1–S5):** iPhone WEB; Desktop WEB; параллельный `ee`;
UX; устойчивость после restart.

Evidence прогонов: `evidence/web-observation-*.md`,
`evidence/web-score-*.md`.

### Пин образа

`remote-image=ghcr.io/telemt/telemt:3.5.17`. Community-`latest` в handoff
отстаёт; на CHR сейчас как раз `latest`.

## Отвергнутые альтернативы

- Слепой перенос старого `config.toml` на 3.5.17 — ломает liveness и
  теряет новые ключи.
- Оставить дефолт `new.toml` как рабочий контур — нет пользователей,
  своего mask и PROXY, старые `ee`-ссылки не совпадают.
- `use_middle_proxy=true` сразу «как в дефолте» — ME при живом Direct
  с DE не нужен; включение только по отказу Direct.
- `prod-netfilter` / `privileged=yes` на CHR — нет штатного `cap_add`,
  privileged бьёт по firewall хоста.
- Новая nat-цепочка под telemt — уже есть `port-rdr-docker-chain`.
- `RUST_LOG=info` — оператор оставляет `error`.
- Выключить FakeTLS в момент включения WEB — клиенты ниже пола и все
  `ee`-ссылки перестанут ходить.
- Ждать полный Android-инвентарь, прежде чем включать WEB — отвергнуто:
  обе схемы синхронно, непроверенный Android остаётся на `ee`.

## Риски

- Healthcheck зелёный на дефолте и красный на оверлее — сначала
  loopback в API whitelist, потом запись на CHR.
- Неверный PROXY CIDR или HAProxy без send-proxy — клиенты не
  поднимутся; проверять hop на практике, не по догадке.
- Неверный `web_trusted_proxy_cidrs` (логический IP Caddy вместо
  post-NAT peer) — валидный bridge даёт local `no-store` 404;
  смотреть conntrack на `:18080`, не только XFF в access-логах.
- Сужение 9090/8088 отрежет scraping или панель, если список источника
  уже списка живых клиентов API. Списки согласовать до записи.
- Пин `3.5.17` при текущем `latest`: если latest уже этот тег,
  поведение не меняется; если later — откат на явный тег осознанный.
- Клиент без WEB в настройках при включённом `[web]`: остаётся на
  FakeTLS, если `ee` не снят. Снимается синхронным запуском обеих схем.
