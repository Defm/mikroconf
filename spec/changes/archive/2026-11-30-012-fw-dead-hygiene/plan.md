---
name: 012 fw dead hygiene
overview: "SDD 012 archived: на anna сняты LAN Port Scanner passthrough, highload writers и telegram orphan; приёмка снимком 9bab47a."
todos:
  - id: "1.1"
    content: Disable LAN Port Scanner passthrough ×2 и highload ×2 на anna
    status: completed
  - id: "1.2"
    content: "Soak: нет читателей highload/telegram; WAN drop enabled"
    status: completed
  - id: "2.1"
    content: Remove четыре правила и списки highload/telegram
    status: completed
  - id: "3.1"
    content: doBackup и сверка снимка с design/criteria
    status: completed
  - id: "4.1"
    content: git diff --check по spec/changes/012-fw-dead-hygiene/
    status: completed
isProject: false
---

# 012-fw-dead-hygiene

Статус spec: **archived** в [`spec/changes/archive/2026-11-30-012-fw-dead-hygiene/`](spec/changes/archive/2026-11-30-012-fw-dead-hygiene/).

## Зачем

После 001–011 в filter anna остались noop/write-only артефакты, отложенные в 011: LAN Port Scanner `passthrough` (comment «Drop»), writers `alist-fw-highload` без читателя, orphan `alist-fw-telegram-servers`.

## Что меняется (только anna)

- Метод **A**: `disabled=yes` → soak counters/ссылок → remove в одном change.
- Снять 2× LAN Port Scanner passthrough; **оставить** WAN Port Scanner drop и PSD.
- Снять 2× highload writers и записи `alist-fw-highload`.
- Снять записи `alist-fw-telegram-servers`.
- Приёмка: `doBackup` → снимок прокси-репо; агент не правит `*.safe.rsc`.

## Вне рамок

chr; DUMMY1–8; ICMP; SYSL; зонтики LAN/loop; SSH/Winbox; docker; `Accept New Connections`; layer7 `resolve local`.

## Соседи после снятия

- WAN Port Scanner drop → сразу Drop all Bogons.
- `DUMMY6` → сразу `DUMMY7`.

## Критерии

- Нет LAN Port Scanner passthrough; WAN drop и bogons соседи; цепочки целы.
- Нет highload writers; DUMMY6↔DUMMY7 соседи.
- Нет `alist-fw-highload` и `alist-fw-telegram-servers`.
- design со путями; агент не правил snapshot; `git diff --check` чист.

## Файлы

- [`proposal.md`](spec/changes/archive/2026-11-30-012-fw-dead-hygiene/proposal.md)
- [`design.md`](spec/changes/archive/2026-11-30-012-fw-dead-hygiene/design.md)
- [`tasks.md`](spec/changes/archive/2026-11-30-012-fw-dead-hygiene/tasks.md)
- [`specs/firewall-hygiene/spec.md`](spec/changes/archive/2026-11-30-012-fw-dead-hygiene/specs/firewall-hygiene/spec.md)
