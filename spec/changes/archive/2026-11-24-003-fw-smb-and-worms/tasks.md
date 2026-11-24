# 003-fw-smb-and-worms: шаги

## 1. Input SMB на anna

- [x] 1.1 Добавить непрерывный блок `jump → chain-smb-control accept TCP
  445 (alist-fw-smb-allow) → return` в input; comments `jump smb` /
  `clients to smb` / `return smb`.
  Проверка: полный `print` — блок без разрыва; destiny: allow :445 больше
  не обязан идти в `#DROP UNKNOWN`.
  Требует подтверждения: запись на RouterOS-устройстве anna.
  Результат: на anna блок сразу после return reverse-proxy; Mac TCP :445
  connect OK. Офлайн (после doBackup→gitwatch `94765a4`, export
  2026-11-24 16:07:14): в `src/config/anna.safe.rsc` подряд
  `jump smb` → `clients to smb` → `return smb` (`chain-smb-control`,
  TCP 445, `alist-fw-smb-allow`); чужих цепочек между ними нет.
- [x] 1.2 Удалить input accept NetBIOS (udp 137–138 и tcp 137,139) с
  comment «TCP/UDP ports necessary for SMB».
  Проверка: таких accept нет; destiny: NetBIOS new → `#DROP UNKNOWN (INPUT)`.
  Требует подтверждения: запись на RouterOS-устройстве anna.
  Результат: `count-only` input SMB NetBIOS accept = 0.

## 2. Forward SMB staged — упразднение

- [x] 2.1 Disable jump `jump-target=chain-smb-staged-control`, краткое
  наблюдение; затем remove jump и все правила `chain-smb-staged-control`.
  Проверка: `print where chain=chain-smb-staged-control` и
  `jump-target=chain-smb-staged-control` пусты.
  Destiny: `!allow` forward SMB → дальше по forward / конечные drop.
  Требует подтверждения: запись на RouterOS-устройстве anna.
  Результат: disable → SSH ok → remove; count-only chain/jump = 0.

## 3. Worms

- [x] 3.1 Disable jump «Jump to Virus Chain» / `jump-target=chain-worms-detector`.
  Проверка: jump disabled; краткое наблюдение management (SSH/Winbox).
  Destiny: трафик worms-портов идёт дальше по input.
  Требует подтверждения: запись на RouterOS-устройстве anna.
  Результат: jump X disabled; identity/SSH ok; jump smb на месте.
- [x] 3.2 Remove jump и все правила `chain-worms-detector`.
  Проверка: `print where chain=chain-worms-detector` и
  `jump-target=chain-worms-detector` пусты.
  Требует подтверждения: запись на RouterOS-устройстве anna.
  Результат: count-only chain/jump = 0; `chain-smb-control` 141–143 жив.

## 4. Проверка Mac и репозитория

- [x] 4.1 Повтор Mac baseline: TCP 445 / доступ к share `pub` с станции в
  allow-list; counters accept :445 растут; нет `#DROP UNKNOWN` SYN→:445 с
  этой станции при тесте.
  Проверка: nc/smbutil или Finder; read-only counters/log на anna.
  Требует подтверждения: диагностика anna + проверка с Mac.
  Результат: tcp445=ok; `smbutil view //guest@…` lists `pub`; accept
  packets выросли (18+); `#DROP UNKNOWN` :445 в логе только до выката
  (последние ~15:18); после выката (~15:44+) при тесте drop нет.
- [x] 4.2 `./tools/check-repository.sh` и `git diff --check`.
  Проверка: ожидаемые результаты; `src/config/*.safe.rsc` агент не менял.
  Результат: `git diff --check` OK; агент `src/config` не писал вручную;
  `check-repository` падает на заранее известный heuristic в
  `doPerfectRestore.rsc.txt` (вне этого change).

## 5. Офлайн-приёмка (proxy-repo)

- [x] 5.1 `doBackup` на anna → SFTP/CHR → gitwatch → pull `_autobranch`;
  сверка критериев 003 по `src/config/anna.safe.rsc`.
  Проверка: commit `94765a4` (2026-11-24 13:09:23Z); в снимке есть
  непрерывный `chain-smb-control`; нет NetBIOS SMB input accept; нет
  `chain-smb-staged-control` и `chain-worms-detector`.
  Требует подтверждения: запись/script run на anna (doBackup).
  Результат: doBackup ✓ SUCCESS; diff −staged/−worms/−137-139, +smb-control;
  локальный HEAD = `mikroconf/_autobranch`.
