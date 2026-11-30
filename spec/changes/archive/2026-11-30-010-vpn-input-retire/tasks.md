# 010-vpn-input-retire: задачи

## 1. Снятие входа VPN

- [x] 1.1 На anna удалить jump `VPN Access` в `chain-vpn-rules`, пять
  accept тела и `return`. Удалить обе записи `alist-fw-vpn-server-addr`.
  Forward и NAT по `alist-fw-vpn-subnets` не двигать. `chr-tunnel` и
  IPSec peer не трогать. Правила не выключать и не дописывать замену
  в конец filter.
  Проверка: print filter вокруг бывшего блока и print address-list.
  Сосед до блока — accept CAPsMAN, сосед после — первый forward
  comment `VPN`. Цепочки LAN, ICMP, SSH и Winbox не разрезаны.
  Требует подтверждения: запись `/ip firewall filter` и address-list
  на anna.

## 2. Приёмка по снимку

- [x] 2.1 После шага 1.1 запустить `doBackup` и сверить пришедший снимок
  с design: путь обычного input, путь входящего UDP/1701 и IPSec, путь
  ответа `chr-tunnel`, соседи CAPsMAN и forward `VPN`. Без этой записи
  снимок нечего принимать. Агент не правит `src/config/*.safe.rsc`.
  Проверка: `git status` по `src/config` не показывает правку
  `*.safe.rsc` от агента. В снимке нет `chain-vpn-rules` и
  `alist-fw-vpn-server-addr`. Оба forward `VPN`, nat туннеля и
  включённый `chr-tunnel` на месте.
  Требует подтверждения: `doBackup` на anna и чтение пришедшего снимка.

## 3. Критерий check после замечания verify

- [x] 3.1 Уточнить в proposal критерий `git diff --check`: проверять
  файлы изменения в `spec/` и прочие правки агента; trailing whitespace
  и CRLF пришедшего `src/config/*.safe.rsc` критерий не проваливают.
  Синхронизировать формулировку в tasks 2.1.
  Проверка: `git diff --check -- spec/changes/010-vpn-input-retire/`
  без замечаний. `git diff --check -- src/config/anna.safe.rsc` может
  ругаться на export — это ожидаемо и не блокирует.
