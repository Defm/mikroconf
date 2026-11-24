# 003-fw-smb-and-worms: проектное решение

## Контекст

Baseline (2026-11-24, read-only anna + Mac в `alist-fw-smb-allow`):

- `/ip smb` enabled, share `pub` → `/usb-sftp/public`, user `guest`.
- Input accept: udp 137–138 (packets≈857), tcp 137,139 (packets≈5); **нет 445**.
- Mac → :445: timeout; лог `#DROP UNKNOWN (INPUT)` на SYN.
- Mac → :139/:137: connection refused (не слушаются).
- `chain-worms-detector`: jump≈1.4M, return≈1.4M, drop-правила ≈0–4 packets.
- Forward `chain-smb-staged-control`: jump с `!alist-fw-smb-allow`,
  dst-port 137–139,445 — **не** путь шары Mac→anna (шара = input).

Канон раскладки из 002: `jump → тело → return` непрерывным блоком;
comment accept — «clients to \<service\>», не «Accept server».

### Именование custom-цепочек filter

- Простая схема (jump → один/несколько прямых accept/drop → return):
  постфикс `*-control` (пример этого change: `chain-smb-control`).
- Ступенчатые проверки (stage/ban lists): постфикс `*-staged-control`
  (пример снимаемого: `chain-smb-staged-control`; живые SSH/Winbox —
  вне правок этого change).

## Решение

1. **Input SMB:** цепочка `chain-smb-control`: accept `protocol=tcp
   dst-port=445 src-address-list=alist-fw-smb-allow`, затем return; jump
   из input. Порядок: **сначала** add jump+accept 445, **потом** remove
   NetBIOS accepts.
2. **Forward:** полностью удалить jump и тело `chain-smb-staged-control`
   (не сужать порты). Отдельной замены forward-SMB в этом change нет.
3. **Worms:** disable jump «Jump to Virus Chain» → краткое наблюдение →
   remove jump и все правила цепочки.
4. **Traffic-destiny** — ниже и в tasks при выкате.

### Traffic-destiny

| Изменение | Трафик раньше | После |
| --- | --- | --- |
| Add `chain-smb-control` accept 445 | allow-list :445 → `#DROP UNKNOWN (INPUT)` | allow-list :445 → accept в `chain-smb-control` |
| Remove input accept 137–139 | allow-list → accept NetBIOS | new NetBIOS → … → `#DROP UNKNOWN (INPUT)` |
| Remove `chain-smb-staged-control` (+ jump) | `!allow` forward к 137–139/445 → track/drop staged | дальше по `forward` (VPN/прочие accepts при match; иначе конечные drop forward, напр. «Drop all other LAN Traffic») — **без** отдельного SMB-drop |
| Remove worms jump/body | input early drop на worm-портах (почти 0 hits) | дальше по input; *new* без своего accept → `#DROP UNKNOWN (INPUT)` |

## Отвергнутые альтернативы

- Оставить 137–139 «на всякий случай» — Mac/RouterOS smb их не используют.
- Голый accept 445 в input без цепочки — против канона jump-цепочек 002.
- Сузить forward staged до 445 — всё ещё лишняя политика вне пути шары;
  оператор выбрал упразднение.
- Новая forward-SMB политика взамен — вне рамок этого change.
- Удалить worms без disable/observe — выше риск; при ≈0 hits observe короткий.
- Трогать DUMMY/telnet/FTP в том же change — размывает фокус.

## Риски

- После снятия forward staged чужой SMB **через** anna больше не режется
  этой цепочкой; снижаем явной destiny-строкой и критерием «цепочка
  отсутствует». При необходимости отдельный change на forward later.
- Auth Mac к share — без секретов в чат; критерий — TCP/SMB до auth или
  листинг без утечки credentials.
