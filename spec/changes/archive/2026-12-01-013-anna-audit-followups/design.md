# 013-anna-audit-followups: проектное решение

## Контекст

Источник фактов — снимок `src/config/anna.safe.rsc` (ROS 7.25.1) и
вердикты `/sdd-explore`. anna — home-edge RB5009: main/guest/docker/
netinstall, CAPsMAN к capxl, L2TP к CHR, контейнеры, reverse-proxy.

## Решение

### Документация (P1-4, P2-12)

- Inventory: строка anna и зависящие формулировки → 7.25.1 по шапке
  снимка на момент apply.
-   Overview: [`doc/devices/anna.md`](../../../doc/devices/anna.md) —
  роль, L2/L3 сегменты, Wi‑Fi control (classic CAPsMAN + заготовка
  wifiwave2 — осознанно), CHR, контейнеры, указатель на снимок.

### Layer7 ECH (P1-5) — снять

**Задумка:** мешать Encrypted Client Hello, дропая DNS HTTPS (type 65)
на UDP :53, чтобы SNI оставался открытым для DPI/byedpi.

**Почему снимаем (оператор утвердил remove всех четырёх filter):**

1. Regexp `A\x01$` не соответствует хвосту вопроса HTTPS+IN
   (`00 41 00 01`) — как блок type 65 скорее нерабочий.
2. Резолвер anna ходит в DoH (`use-doh-server`) — L7 на :53 не закрывает
   доставку HTTPS RR с апстрима.
3. Accept `SYSL` на 514/5140 с тем же ECH-matcher — артефакт; syslog к
   victoria идёт через dstnat и `chain-containers-access`, не через это
   правило.
4. L7 в начале filter на каждый DNS UDP — лишний CPU без надёжного эффекта.

**Действие:** удалить четыре filter (SYSL+ECH, ECH_block×3) и
layer7-protocol `name=ECH`. Сосед снизу: Drop Invalid Connections
(input). `cloudflare-ech.com` → byedpi не трогать.

**Не делаем:** замену SYSL на accept без L7; «починку» regexp.

### Script policy (P2-9)

Метод выполнен статически. Матрица:
[`policy-matrix.md`](policy-matrix.md).

Все 16 scheduler anna сейчас на FULL
(`ftp,reboot,read,write,policy,test,password,sniff,sensitive,romon`).
Почти все скрипты тянут `$globalTgMessage` → `$globalSecret` → нужен
`sensitive` (и read/write). Без натурной проверки пересечения
scheduler∩script **ни одна строка не помечена «доказано»**.

**Шаг 3.3:** policy на anna не меняем (нечего сужать по правилу
«только доказано»). Кандидаты на снятие `sniff`/`romon`/`policy`/`reboot`
у LED/Heat/Flush — только после лаба, вне обязательной записи 013.

### IoT LoRa (P2-10)

Шесть servers TTS/TTN в снимке без приложений/интерфейсов LoRa —
удалить. MQTT к `wb.home` (will + subscriptions) не трогать.

### Гигиена comment (P3 + netwatch)

Исправления только строк comment (и идентичных копий в ACL/lease/arp/
queue), без смены MAC/адресов/логики:

| Было | Станет |
|------|--------|
| HIGH PRIORIRY | HIGH PRIORITY |
| OSFP neighbour-ing | OSPF neighbouring |
| wereless | wireless |
| 5Mhz | 5GHz |
| Huavei | Huawei |

Netwatch без comment на `hcy086pz6xz.sn.mynetname.net`: добавить
comment вроде `anna cloud DNS name check` (точная формулировка на
английском в стиле соседних netwatch).

### Static WAN ARP — вывод

В снимке:

- `/ip arp` `10.20.225.166` на `wan A`, MAC `20:CF:30:DE:7B:2A`,
  comment `static WAN`, **`disabled=yes`**.
- Тот же IP — `local-address` у **disabled** IPSEC peer `CHR-external`
  (outer-tunnel к CHR); policies/identity к нему тоже disabled.
- Активный WAN: DHCP-client `akado` на `wan A` (динамический адрес).
- MAC ARP совпадает с MAC интерфейса `wan A` в снимке — похоже на
  «свой» адрес на WAN, не на gateway.

**Вывод:** мёртвый хвост схемы «статический WAN + IPSEC outer», не
нужен при DHCP akado и выключенном IPSEC. **Рекомендация:** удалить
запись ARP (не включать). Включение `disabled=no` при чужом/старом IP
на DHCP-WAN — вредно.

**Шаг 3.4:** оператор утвердил **удалить**. Запись снята на anna
(`ARP_AFTER=0`). IPSEC disabled и DHCP akado не менялись.

### P2-3 OSPF (вне внедрения)

Историческая цель — класть входящие OSPF в разные routing tables;
рабочего решения в конфиге нет (`routes-inject-into-main` disabled).
Тема остаётся открытой; задач на внедрение в 013 нет.

## Отвергнутые альтернативы

- Один огромный «починить весь audit» — отвергнуто: оператор сузил
  скоуп по пунктам.
- Сужать все policy до `read,write` наугад — отвергнуто: риск поломки
  scheduler.
- Снимать MQTT will из‑за имени `my/test/topic` — отвергнуто: will
  живой; rename вне обязательного скоупа.
- Чинить regexp ECH и усиливать drop — отвергнуто: оператор выбрал
  упразднение блока; DoH всё равно обходит :53 L7.
- Оставить SYSL как accept без L7 — отвергнуто: путь syslog к
  контейнерам уже есть; четыре правила снимаются целиком.

## Риски

- Сужение policy → scheduler падает с not enough permissions —
  снижаем матрицей и точечным apply; откат — вернуть прежний policy.
- Массовая правка comment (lease/queue) — шум в снимке; только
  перечисленные опечатки.
- Удаление LoRa — низкий риск при отсутствии устройств; откат —
  re-add из снимка до изменения.
- Снятие ECH/SYSL — низкий риск для dataplane (блок неэффективен);
  откат — re-add из снимка до изменения. Если кто-то опирался на early
  SYSL accept на input :514 к самой anna — проверить remote log после
  снимка (ожидание: трафик через dstnat/containers).
