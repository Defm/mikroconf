# 003-fw-smb-and-worms: SMB на TCP/445 и снятие worms на anna

Статус: archived

## Зачем

После снятия `chain-self-common-ports` (002) доступ к `/ip smb` с Mac
ломается: клиент идёт на **TCP 445**, а input принимает только NetBIOS
**137–139**. Baseline 2026-11-24: SYN с Mac → `#DROP UNKNOWN (INPUT)` на
:445; :139/:137 — connection refused (служба не слушает NetBIOS).

Параллельно `chain-worms-detector` (~25 drop + jump/return) почти не
срабатывает (единицы packets при ~1.4M return) и загромождает filter.
Forward `chain-smb-staged-control` дублирует SMB-политику вне пути
Mac→anna (шара — **input**); цепочку упраздняем целиком.

## Что меняется

- На `anna` **input**: убрать accept NetBIOS 137–139; добавить непрерывную
  jump-цепочку `chain-smb-control` (простая схема, постфикс `*-control`)
  с accept **TCP 445** только с `alist-fw-smb-allow`; comments в духе
  `jump smb` / `clients to smb`.
- **Forward:** удалить jump и всю `chain-smb-staged-control` (не сужать
  порты — упразднить).
- Упразднить `chain-worms-detector` и jump в неё: disable → краткое
  наблюдение → remove.
- У каждого remove/modify в tasks/design — явная карта traffic-destiny:
  куда уходит прежний трафик после изменения.
- Приёмка: Mac до (уже fail) и после (share `pub`) + counters :445.
- Снимок `src/config/*.safe.rsc` агент не обновляет.

## Вне рамок

- DUMMY passthrough, telnet-staged, FTP service/filter.
- Правка `src/config/*.safe.rsc` агентом.
- Firewall на `chr` / `capxl`.
- Изменение `/ip smb` (enabled, share, users, domain) — только filter.
- Новые address-list для SMB; состав `alist-fw-smb-allow` не меняем.
- Возврат NetBIOS 137–139 в allow-политику.
- Новая forward-политика SMB взамен staged (осознанный отказ).

## Затрагиваемые capabilities

- `firewall-smb` — см. [`specs/firewall-smb/spec.md`](specs/firewall-smb/spec.md).
- `firewall-worms` — см. [`specs/firewall-worms/spec.md`](specs/firewall-worms/spec.md).
- Непрерывность блоков цепочек — уже в `firewall-input-services`; новые
  правила SMB оформлять по тому же канону.

## Критерии приёмки

- [x] На anna нет jump и правил `chain-worms-detector`.
  Проверка: `print where chain=chain-worms-detector` и
  `jump-target=chain-worms-detector` пусты.
- [x] В input нет accept SMB на 137–139; есть jump → `chain-smb-control` →
  accept TCP 445 с `alist-fw-smb-allow` → return, блок без разрыва чужой
  цепочкой.
  Проверка: полный `/ip firewall filter print` (не только `where`).
- [x] На anna нет jump и правил `chain-smb-staged-control`.
  Проверка: `print where chain=chain-smb-staged-control` и
  `jump-target=chain-smb-staged-control` пусты.
- [x] Для каждого remove/modify в design/tasks есть строка destiny
  (было → правило/цепочка/final-drop).
  Проверка: сверка design § Traffic-destiny с выполненными шагами.
- [x] Mac: TCP 445 доходит до smb; `smbutil`/Finder к share `pub` не
  таймаутится на SYN (auth — отдельно; fail-closed без секретов в чат).
  Проверка: повтор baseline с этой станции + counters accept :445 > 0.
- [x] Агент не менял `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config`.
- [x] `./tools/check-repository.sh` и `git diff --check` без замечаний
  на отслеживаемых файлах изменения.

## Открытые вопросы

- Нет.
