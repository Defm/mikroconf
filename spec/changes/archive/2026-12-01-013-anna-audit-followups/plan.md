---
name: 013 anna audit followups
overview: "SDD 013 approved: follow-ups audit anna — inventory 7.25.1, overview, снятие 4× filter ECH+matcher, исследование WAN ARP, матрица/сужение policy, снятие LoRa, опечатки и comment netwatch; запись на устройство только с подтверждением."
todos:
  - id: "1.1"
    content: Inventory anna → 7.25.1 по снимку
    status: pending
  - id: "1.2"
    content: Overview anna в doc/devices/ + ru-text
    status: pending
  - id: "2.1"
    content: Зафиксировать в design обоснование remove ECH
    status: pending
  - id: "2.2"
    content: Исследование static WAN ARP → design
    status: pending
  - id: "2.3"
    content: Матрица policy scheduler anna
    status: pending
  - id: "3.1"
    content: Удалить LoRa TTS/TTN на anna (MQTT не трогать)
    status: pending
  - id: "3.2"
    content: Опечатки comment + comment netwatch
    status: pending
  - id: "3.3"
    content: Сузить policy только где доказано
    status: pending
  - id: "3.4"
    content: "ARP: выполнить только после решения оператора"
    status: pending
  - id: "3.5"
    content: "Снять 4× filter ECH/SYSL + layer7 name=ECH"
    status: pending
  - id: "4.1"
    content: doBackup и сверка снимка
    status: pending
  - id: "5.1"
    content: git diff --check по затронутым путям
    status: pending
isProject: false
---

# 013-anna-audit-followups

Статус spec: **verified** в [`spec/changes/013-anna-audit-followups/`](spec/changes/013-anna-audit-followups/).

## Зачем

Узкий backlog после audit anna: docs, снятие ECH filter, исследование ARP, policy matrix, LoRa, гигиена comment/netwatch. Остальной audit вне рамок.

## Что меняется

- Локально: [`doc/devices/inventory.md`](doc/devices/inventory.md) — anna → ROS **7.25.1**; overview anna в `doc/devices/`.
- Исследования: ARP → design; матрица policy; обоснование ECH remove уже в design.
- На anna (с подтверждением): снять 4× filter ECH/SYSL + layer7 `ECH`; удалить 6× LoRa servers; MQTT не трогать; опечатки; comment netwatch; policy где доказано; ARP — только после решения.
- Приёмка записи: `doBackup` → снимок; агент не правит `*.safe.rsc`.

## Вне рамок

P0-1 forward accept-new; P1-1/2/3/6; P2-1/2/4/5/6/7/8/11; внедрение OSPF dual-table; rename MQTT will; BGP/sshfs/netinstall/SFP/Alice2Hack/марши; другие устройства.

## Критерии (кратко)

- Inventory anna = версия снимка; overview без секретов.
- Нет filter/layer7 ECH; сосед — invalid-drop; byedpi `cloudflare-ech.com` на месте.
- ARP: вывод в design до записи.
- Матрица policy; сужение только «доказано».
- Нет LoRa TTS/TTN; MQTT на месте.
- Опечатки и netwatch comment; `git diff --check`; агент не правил snapshot вручную.

## Файлы

- [`proposal.md`](spec/changes/013-anna-audit-followups/proposal.md)
- [`design.md`](spec/changes/013-anna-audit-followups/design.md)
- [`tasks.md`](spec/changes/013-anna-audit-followups/tasks.md)
- deltas: `device-inventory`, `anna-docs`, `firewall-ech`, `script-policy`, `iot-lora`, `anna-config-hygiene`

## Открытые вопросы

- ARP: оставить disabled / удалить / иное.
- Will-topic rename — по умолчанию нет.
- P2-3 OSPF — только note, без tasks внедрения.
