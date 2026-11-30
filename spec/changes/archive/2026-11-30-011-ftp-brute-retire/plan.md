---
name: FTP brute retire
overview: "SDD 011 archived: на anna снята тройка FTP brute, очищен alist-fw-ftp-block, ftp disabled=yes. Chr вне рамок."
todos:
  - id: remove-ftp-brute
    content: 1.1 На anna удалить FTP brute, alist-fw-ftp-block; ftp disabled=yes
    status: completed
  - id: dobackup
    content: 2.1 doBackup и сверка снимка с design
    status: completed
  - id: check-spec
    content: 3.1 git diff --check по spec/changes/011-ftp-brute-retire/
    status: completed
isProject: false
---

# 011-ftp-brute-retire

Статус `archived`. Файлы: [`spec/changes/011-ftp-brute-retire/`](spec/changes/011-ftp-brute-retire/). Агент сам не правит `src/config/*.safe.rsc`.

## Зачем

После `002` нет accept TCP/21: новый :21 падает в `#DROP UNKNOWN (INPUT)`. Шаблон brute (`530` → `alist-fw-ftp-block` → drop) почти мёртв. Служба ftp на anna всё ещё не `disabled=yes` (follow-up из 002). Бэкапы идут по SFTP на CHR, не через локальный ftp.

## Что меняется

- Только anna.
- Удалить три правила comment `drop ftp brute forcers` (input drop :21 по списку; output accept и add-dst по `530 Login incorrect`).
- Удалить `alist-fw-ftp-block`.
- `/ip service set ftp disabled=yes`.
- Соседи: второй forward `VPN` → (снятый блок) → jump `Allow router services on the lan`. Не выключать правила и не дописывать в конец filter.

## Вне рамок

- chr (ftp уже disabled; тройка filter на chr не снимается).
- ICMP, highload, DUMMY, LAN Port Scanner.
- SFTP бэкапов, `policy=ftp`, `ftpserver.org`.

## Критерии

- Нет FTP brute rules и `alist-fw-ftp-block`; соседи VPN forward и jump LAN целы; LAN/ICMP/SSH/Winbox не разрезаны.
- `ftp disabled=yes` в снимке.
- Design называет путь TCP/21 и output `530`.
- Агент не правил `*.safe.rsc`; `git diff --check` по `spec/` чист (CRLF снимка не блокирует).

## Todos

Из [`tasks.md`](spec/changes/011-ftp-brute-retire/tasks.md): 1.1 запись (подтверждение), 2.1 doBackup (подтверждение), 3.1 check spec.
