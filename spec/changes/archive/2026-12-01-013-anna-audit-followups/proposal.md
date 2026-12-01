# 013-anna-audit-followups: follow-ups audit anna

Статус: archived

## Зачем

После `/sdd-explore` по снимку anna согласован узкий backlog: синхронизация
inventory с ROS 7.25.1, overview устройства в `doc/`, снятие неэффективных
filter с layer7 ECH (четыре правила + matcher), матрица и осторожное
сужение `policy` у scheduler/script, снятие неиспользуемых IoT LoRa
TTS/TTN servers, правка опечаток в комментариях, comment у netwatch
mynetname, расследование disabled static WAN ARP. Остальное из audit
сознательно вне рамок.

## Что меняется

- Локально: [`doc/devices/inventory.md`](../../../doc/devices/inventory.md) —
  версия anna (и связанные заметки парка, если ссылаются на 7.24.1 для anna)
  приводятся к факту снимка **7.25.1**.
- Локально: новый overview anna в `doc/devices/` (роль, сегменты, связи
  capxl/CHR/контейнеры, указатель на снимок; без секретов и локальных
  абсолютных путей).
- На anna: снять все четыре filter с `layer7-protocol=ECH` —
  accept comment `SYSL` (UDP 514/5140) и три drop comment `ECH_block`
  (input/forward/output, UDP :53). Удалить сиротский
  `/ip firewall layer7-protocol` `name=ECH`. DNS static
  `cloudflare-ech.com` / byedpi не трогать. Обоснование — в design
  (regexp не бьёт type 65; DoH-апстрим обходит :53 L7; SYSL+ECH —
  артефакт). Syslog к victoria по-прежнему через
  `chain-containers-access` (dstnat 514/5140), не через снятый SYSL.
- Локально: матрица `script/scheduler → минимальный policy` по телам
  канонических скриптов и scheduler anna; сужение policy на anna только
  там, где набор доказан статическим разбором (без угадывания).
- На anna: удаление шести `/iot lora servers` (TTS/TTN). MQTT broker
  Mosquitto, will и subscriptions не меняются.
- На anna: правка согласованных опечаток в comment (`PRIORIRY`→`PRIORITY`,
  `OSFP`→`OSPF`, `wereless`→`wireless`, `5Mhz`→`5GHz`, `Huavei`→`Huawei`
  и те же строки в caps-man/wifi ACL, lease, arp, queue, где встречаются).
- На anna: comment у netwatch `host=hcy086pz6xz.sn.mynetname.net`
  (type=dns), смысл — проверка DNS/cloud-имени anna.
- Расследование disabled `/ip arp` «static WAN» `10.20.225.166` на
  `wan A`: вывод в design (оставить disabled / удалить / иное) до записи.
- Запись на anna и `doBackup` — только шаги с подтверждением. Агент
  `src/config/*.safe.rsc` не правит; приёмка записи — по снимку
  прокси-репо.

## Вне рамок

- P0-1 fail-open `Accept New Connections` в forward.
- P1-1 dual CAPsMAN/wifiwave2, P1-2 IPSEC punch, P1-3 guest DNS+redirect,
  P1-6 `script1`/`flush_dns`.
- P2-1 DNS static bulk, P2-2 dual mangle swing, P2-4 DUMMY, P2-5 queues,
  P2-6 CAPsMAN ACL, P2-7 `/app` store, P2-8 `use-ip-firewall`/fasttrack,
  P2-11 sniffer/traffic-flow.
- Реализация OSPF «входящие в разные таблицы» (P2-3) — только заметка
  в design/открытых вопросах, без внедрения.
- Переименование MQTT will-topic, правка will-message, подписок.
- Disabled BGP, sshfs, netinstall tool, SFP optic, Alice2Hack, звуковые
  скрипты — не трогаем.
- chr, capxl, capax, atl, mikrouter (кроме упоминаний в overview anna).
- Иная смена forward/input политики, кроме снятия блока ECH/SYSL.
  Замена SYSL на accept без L7 не делается.

## Затрагиваемые capabilities

- `device-inventory` — см. [`specs/device-inventory/spec.md`](specs/device-inventory/spec.md)
- `anna-docs` — см. [`specs/anna-docs/spec.md`](specs/anna-docs/spec.md)
- `firewall-ech` — см. [`specs/firewall-ech/spec.md`](specs/firewall-ech/spec.md)
- `script-policy` — см. [`specs/script-policy/spec.md`](specs/script-policy/spec.md)
- `iot-lora` — см. [`specs/iot-lora/spec.md`](specs/iot-lora/spec.md)
- `anna-config-hygiene` — см. [`specs/anna-config-hygiene/spec.md`](specs/anna-config-hygiene/spec.md)

## Критерии приёмки

- [x] В `doc/devices/inventory.md` у anna указан RouterOS **7.25.1** (или
  актуальная версия из свежего снимка на момент apply). Заметки парка не
  утверждают для anna устаревшую 7.24.1.
  Проверка: чтение inventory и шапки `src/config/anna.safe.rsc`.
- [x] Есть overview anna в `doc/devices/` на русском: роль, мосты/сегменты,
  CAPsMAN/capxl, CHR/L2TP, контейнеры, указатель на снимок; без секретов
  и абсолютных локальных путей.
  Проверка: файл в Git; вычитка `ru-text` в том же apply.
- [x] На anna нет filter с `layer7-protocol=ECH` (нет `SYSL`+ECH и нет
  `ECH_block` ×3). Нет layer7-protocol `name=ECH`. Сразу после бывшего
  блока — Drop Invalid Connections на input; зонтики LAN/ICMP/SSH/
  Winbox/docker не разрезаны. `cloudflare-ech.com` в DNS static на месте.
  Проверка: полный filter и layer7 в снимке после `doBackup`.
- [x] В change есть матрица policy (в design или приложении): для каждого
  scheduler anna — текущий policy и предложенный минимум со ссылкой на
  семьи команд. Суженные на устройстве script/scheduler совпадают с
  доказанным минимумом; недоказанные не сужались.
  Проверка: матрица в spec; снимок после записи (если была).
- [x] На anna нет записей `/iot lora servers`. MQTT Mosquitto, will
  `my/test/topic` и три subscriptions на месте.
  Проверка: снимок после `doBackup` или согласованный readonly print.
- [x] Согласованные опечатки из design исправлены в comment на anna;
  netwatch mynetname имеет осмысленный comment.
  Проверка: снимок / print.
- [x] В design есть вывод по static WAN ARP; запись ARP не менялась
  без согласованного решения.
  Проверка: design + снимок.
- [x] Агент не менял `src/config/*.safe.rsc` вручную.
  Проверка: `git status` по `src/config`.
- [x] `git diff --check` без замечаний по путям, которые правил агент.
  Trailing whitespace/CRLF пришедшего `*.safe.rsc` критерий не
  проваливают.

## Открытые вопросы

- Переименовывать ли will-topic с `my/test/topic` (вне обязательного
  скоупа; по умолчанию нет).
- P2-3 OSPF dual-table: остаётся открытой исследовательской темой вне
  задач внедрения этого change.
