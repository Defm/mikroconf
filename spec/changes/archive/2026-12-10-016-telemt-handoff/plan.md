---
name: Telemt handoff brief
overview: "Два локальных handoff по дампу бесед Telemt за 2026 год: основной файл с картой сборок и отдельный разбор «Народной панели». Оба с брифом для агента и разбором для человека, в Git не входят."
todos:
  - id: read-topics
    content: Прочитать целиком Docker, «Что сломано в 3.3.22», FAQ Remake, Feature requests, Latest и одно сообщение Community Forks
    status: completed
  - id: sample-general
    content: Выбрать из general места про сборки, поломки и ключи конфига, без пересказа месяца подряд
    status: completed
  - id: write-telemt
    content: "Написать TELEMT-HANDOFF.md: бриф, затем разбор, вычитка ru-text"
    status: completed
  - id: write-panel
    content: Прочитать только «Народную панель» и написать PANEL-HANDOFF.md той же формы
    status: completed
  - id: accept
    content: Сверить оба файла с критериями, git check-ignore и git diff --check
    status: completed
  - id: dispute-months
    content: В брифе указать на споры сборок и «не трогай», в разборе назвать месяцы
    status: completed
  - id: dispute-rest
    content: Датировать споры панели, ee/dd и заглушки и отсылать к ним из брифа
    status: completed
  - id: gitignore-internal
    content: Добавить в .gitignore правило /doc/internal/, которого не было в HEAD
    status: completed
isProject: false
---

# Выдержка опыта Telemt

Изменение `spec/changes/016-telemt-handoff/`, статус `in-progress`. Handoff пишет `/sdd-apply` в Agent mode по `tasks.md`.

## Зачем

Соседнему чату нужен разбор настройки Telemt и «Народной панели» по дампу за 2026 год. В `doc/internal/telemt-tg-ptoxy/structure/by_topic` 132 819 сообщений, около 4 млн токенов. В чат целиком дамп не входит.

## Что меняется

- `doc/internal/telemt-tg-ptoxy/TELEMT-HANDOFF.md`
- `doc/internal/telemt-tg-ptoxy/PANEL-HANDOFF.md` той же формы, отдельно
- Правило `/doc/internal/` в `.gitignore` добавляет это изменение: в `HEAD` строки не было
- Дельта capability `telemt-handoff` в `spec/changes/016-telemt-handoff/specs/telemt-handoff/spec.md`. В `spec/capabilities/` она попадёт при архивации

В каждом файле сначала бриф для агента (тезис, тема, месяц), затем разбор для человека. Спорные советы в разборе даны с месяцами; бриф оставляет более позднюю практику и отсылает к спору.

Основной файл: Docker, «Что сломано в 3.3.22», FAQ Remake, Feature requests и Latest целиком; `general` выборкой по сборкам, поломкам и ключам конфига; Community Forks одной пометкой. Карта сборок с якорем 3.3.22. Редкая сборка только вместе с уроком. Частота упоминания сборку в карту не ставит.

Панель читается только из своей темы и не описывает живой контур.

Не источники: Offtop RU, Offtop EN, Telegram Radar, Free proxy, Brainmelt, `config.toml`, `new.toml`. В текст не попадают имена, пароли, токены и адреса хостов. Ключ конфига и порт практики остаются.

Граница фактов — файлы, уже лежащие в `by_topic` (февраль — начало декабря 2026). Новых сообщений из Telegram шаг не забирает.

## Вне рамок

- Живое устройство, SSH, MCP, контейнеры `telemt` / `telemt-webui`
- Коммит, push и публикация handoff
- RouterOS-скрипты и `src/config`
- Третий файл под Community Forks

## Критерии приёмки

- Оба файла читаются по согласованным путям
- В каждом сначала бриф, затем разбор; у тезиса брифа тема и месяц
- Источники Telemt только из разрешённого списка
- Карта сборок с якорем 3.3.22; редкая сборка только с уроком
- Панель только по своей теме и не подменяет карту сборок
- Нет имён, паролей, токенов и адресов хостов
- `git check-ignore -v` подтверждает оба пути
- `git diff --check` без замечаний по файлам `spec/` этого изменения

## Открытые вопросы

Нет.
