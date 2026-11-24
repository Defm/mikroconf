---
name: 003 fw smb worms
overview: "Черновик SDD 003: на anna — SMB input TCP/445 через chain-smb-control, упразднить chain-smb-staged-control (forward), снять chain-worms-detector; traffic-destiny и Mac-проверка share pub."
todos:
  - id: 1-1-add-chain-smb
    content: 1.1 Добавить jump/chain-smb-control accept TCP 445 + return (запись anna)
    status: completed
  - id: 1-2-remove-netbios
    content: 1.2 Удалить input accept NetBIOS 137-139 (запись anna)
    status: completed
  - id: 2-1-remove-forward-smb
    content: 2.1 Disable→remove chain-smb-staged-control и jump (запись anna)
    status: completed
  - id: 3-1-disable-worms
    content: 3.1 Disable jump worms + краткое наблюдение (запись anna)
    status: completed
  - id: 3-2-remove-worms
    content: 3.2 Remove chain-worms-detector и jump (запись anna)
    status: completed
  - id: 4-1-mac-verify
    content: 4.1 Mac share pub + counters/log :445 (диагностика)
    status: completed
  - id: 4-2-repo-check
    content: 4.2 ./tools/check-repository.sh и git diff --check
    status: completed
  - id: 5-1-offline-safe
    content: 5.1 doBackup→gitwatch→verify anna.safe.rsc
    status: completed
isProject: false
---

# 003-fw-smb-and-worms

Статус spec: **archived** в [`spec/changes/archive/2026-11-24-003-fw-smb-and-worms/`](spec/changes/archive/2026-11-24-003-fw-smb-and-worms/).

## Зачем

После 002 Mac ходит на SMB **TCP 445**, а input пускает только NetBIOS 137–139 → SYN с Mac в `#DROP UNKNOWN (INPUT)`. `chain-worms-detector` почти мёртв. Forward `chain-smb-staged-control` не обслуживает шару Mac→anna — упраздняется.

## Что меняется (только anna filter; `*.safe.rsc` агент не трогает)

1. **Input:** блок `jump → chain-smb-control accept :445 (alist-fw-smb-allow) → return`, затем remove accept 137–139. Имена: простые цепочки `*-control`, ступенчатые `*-staged-control`.
2. **Forward:** удалить jump и всю `chain-smb-staged-control`.
3. **Worms:** disable jump → observe → remove цепочку.
4. У каждого remove/modify — карта **traffic-destiny** (см. [`design.md`](spec/changes/003-fw-smb-and-worms/design.md)).

## Capabilities (дельты)

- [`specs/firewall-smb/spec.md`](spec/changes/003-fw-smb-and-worms/specs/firewall-smb/spec.md)
- [`specs/firewall-worms/spec.md`](spec/changes/003-fw-smb-and-worms/specs/firewall-worms/spec.md)

## Порядок выката

```mermaid
flowchart LR
  add445["1.1 add chain-smb-control 445"]
  rmNetbios["1.2 remove 137-139 accept"]
  rmFwd["2.1 remove smb-staged forward"]
  disWorms["3.1 disable worms jump"]
  rmWorms["3.2 remove worms"]
  mac["4.1 Mac pub + counters"]
  repo["4.2 check-repository"]
  add445 --> rmNetbios --> rmFwd --> disWorms --> rmWorms --> mac --> repo
```

## Критерии приёмки

- Нет `chain-worms-detector` / jump.
- Input: нет 137–139 SMB accept; есть непрерывный `chain-smb-control` на TCP 445 + allow-list.
- Нет `chain-smb-staged-control` / jump.
- Destiny задокументирован.
- Mac: :445 не в `#DROP UNKNOWN`; share `pub` (без секретов в чат).
- `check-repository` / `git diff --check`; safe.rsc не менялся агентом.

## Вне рамок

DUMMY, telnet-staged, FTP; smb service config; другие устройства; смена `alist-fw-smb-allow`; новая forward-SMB политика взамен.

## Дальше

Утверждено. Дальше: Agent mode — Build или `/sdd-apply 003-fw-smb-and-worms`.
