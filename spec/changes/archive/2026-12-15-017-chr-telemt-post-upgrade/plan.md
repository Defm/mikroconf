---
name: CHR telemt post-upgrade
overview: "Оверлей операторского telemt на дефолт 3.5.17, пин образа и сужение NAT 9090/8088 на CHR. Три стадии: проработка, локальная реализация, практика на устройстве."
todos:
  - id: overlay-table
    content: 1.1 Дописать таблицу оверлея в design.md, если сверка toml вскроет ключ вне таблицы. Секреты в spec не копировать.
    status: completed
  - id: nat-path
    content: 1.2 Перед записью nat описать в design.md соседей port-rdr-docker-chain и путь 9090/8088 до и после сужения.
    status: completed
  - id: merge-toml
    content: 2.1 Собрать локальный слитый toml в doc/internal по таблице оверлея. Проверка без вывода секретов.
    status: completed
  - id: pin-in-spec
    content: 2.2 Зафиксировать в spec целевой remote-image 3.5.17 и RUST_LOG=error.
    status: completed
  - id: chr-toml-pin
    content: 3.1 На CHR записать оверлей и пин 3.5.17. Liveness good. Требует подтверждения.
    status: completed
  - id: chr-nat
    content: 3.2 Одной SSH-сессией сузить 9090/8088 в теле port-rdr-docker-chain, doBackup. Требует подтверждения.
    status: completed
  - id: snapshot
    content: 3.3 Забрать снимок git pull/merge _autobranch. Агент chr.safe.rsc не пишет.
    status: completed
  - id: restore-faketls
    content: 3.4 Restore FakeTLS живым клиентом. ME не включать, пока Direct не отказал. Требует подтверждения.
    status: completed
  - id: mss-experiment
    content: 3.5 Опыт MSS на HAProxy/WAN, не client_mss в контейнере. Synlimit не включать. Требует подтверждения.
    status: completed
  - id: me-optional
    content: 3.6 ME только если 3.4 показал отказ Direct. Требует подтверждения при записи.
    status: completed
  - id: client-inventory
    content: "1.3 Инвентарь клиентов до WEB: продукт, версия, ОС против пола из design.md. Ниже пола — FakeTLS."
    status: completed
  - id: web-later
    content: 4.1 WEB SNI-split после инвентаря и края. iOS → carrier=https. FakeTLS не снимать. Требует подтверждения.
    status: completed
  - id: spec-check
    content: 5.1 git diff --check и ./tools/check-repository.sh по файлам изменения.
    status: completed
isProject: false
---

# 017-chr-telemt-post-upgrade

Номер `016` занят `016-telemt-handoff`. Имя изменения: `017-chr-telemt-post-upgrade`. Статус: `approved`.

Каркас: планирование с проработкой, реализация, практика на устройствах.

## Зачем

На CHR telemt 3.5.17 с дефолтным toml (`new.toml`), healthcheck зелёный. Операторский `config.toml` не действует: старые `ee`-ссылки с дефолтом не обязаны ходить. Слепой перенос старого toml ломает liveness (API whitelist без loopback, `gray_action=drop`).

## Что меняется

- Таблица оверлея и разбор hop MSS/synlimit (официальные compose `prod` vs `prod-netfilter`, не privileged на CHR).
- Локальный слитый toml: дефолт 3.5.17 плюс операторские пользователи, `ee`, свой mask, PROXY с CIDR фронта, LAN metrics/API, loopback в API, `use_middle_proxy=false`, без `client_mss`/synlimit, `[web] enabled=false`, `RUST_LOG=error`.
- Пин `ghcr.io/telemt/telemt:3.5.17`.
- На CHR: запись toml и пина, сужение dst-nat 9090/8088 в теле `port-rdr-docker-chain` по практикам anna 006 и 010–015, restore FakeTLS, опыт MSS на HAProxy/WAN, ME только при отказе Direct.
- WEB SNI-split — конечная стадия после инвентаря клиентов (Desktop 7.1.2+, iOS 13.0+, Android 12.10.4+) и выбора края. В парке есть iOS: `web.carrier=https`, negotiation выключен. Ниже пола — только FakeTLS.

## Вне рамок

`privileged=yes` и `prod-netfilter`; выбор края WEB в этом утверждении; `RUST_LOG=info`; ME сразу `true`; anna/capxl; секреты в Git.

## Критерии

См. [`proposal.md`](proposal.md). Запись на CHR — только с «Требует подтверждения».

## Файлы spec

- [`proposal.md`](proposal.md)
- [`design.md`](design.md)
- [`tasks.md`](tasks.md)
- [`specs/chr-telemt/spec.md`](specs/chr-telemt/spec.md)

Клиентский пол WEB (декабрь 2026): Desktop 7.1.2+, iOS 13.0+ (ОС 15+), Android 12.10.4+ с WebView. Обе схемы синхронно: WEB после края, FakeTLS не снимать. Android без проверки остаётся на `ee`.
