# 017-chr-telemt-post-upgrade: telemt 3.5.17 на CHR

Статус: archived

Имя `016-chr-telemt-post-upgrade` из explore не использовано: номер
`016` уже занят изменением `016-telemt-handoff`.

Каркас плана — три стадии: планирование с проработкой, реализация,
практика на устройствах. Детализация внутри них.

Оперативный handoff для следующего агента/оператора:
[`HANDOFF.md`](HANDOFF.md). Наблюдение WEB (сценарии, Score, тюнинг):
[`web-observation.md`](web-observation.md).

## Зачем

На CHR после обновления контейнера telemt стоит **3.5.17** и **дефолтный**
toml (`new.toml`). Healthcheck на этом дефолте зелёный. Операторский
контур (`config.toml`: пользователи, FakeTLS, PROXY, свой mask, LAN
metrics/API) на устройство не возвращён. Старые клиентские ссылки с
дефолтом ходить не обязаны. Слепой перенос старого toml на 3.5.17 снова
ломает liveness (whitelist API без loopback и `gray_action=drop`).
Нужны оверлей поверх дефолта 3.5.17, пин тега образа и сужение публикации
9090/8088 в уже существующей `port-rdr-docker-chain`.

## Что меняется

### Планирование с проработкой

- Таблица оверлея: какие ключи дефолта 3.5.17 остаются, какие поля
  операторского toml возвращаются. Секреты в spec не копируются.
- Разбор hop MSS/synlimit: кто завершает TCP клиента, почему `tspu` и
  synlimit внутри контейнера CHR не равны официальным compose-профилям
  `prod-netfilter` / `host-netfilter`.
- Порядок NAT: правка тела `port-rdr-docker-chain` на CHR по практикам
  anna 006 и 010–015, без новой цепочки, пока тела хватает.
- Клиентская сторона WEB: зачем этот режим, пол версий по ОС. Обе
  схемы синхронно: FakeTLS не снимать, WEB — вторая. Android без
  проверки остаётся на `ee`.

### Реализация

- Локальный слитый toml: дефолт 3.5.17 плюс операторский оверлей.
  `use_middle_proxy=false`, `ee`/`tls`, свой mask и `public_*`, PROXY и
  trusted CIDR фронта (не `/0`), metrics/API без `0.0.0.0/0`, в whitelist
  API есть loopback, `synlimit` выключен, `client_mss` на telemt нет.
  `RUST_LOG` остаётся `error`.
- Целевой образ: `ghcr.io/telemt/telemt:3.5.17`, не `latest`.
- WEB в toml до стадии 4 остаётся `enabled=false`. На стадии 4 —
  `enabled=true` при живом `tls`/`ee`.

### Практика на устройствах

- Запись слитого toml и пина тега на CHR. Liveness на **оверлее** снова
  `good`.
- Сужение dst-nat 9090 и 8088 в теле `port-rdr-docker-chain`:
  `dst-address-list=alist-nat-external-ip`,
  `in-interface-list=list-FW-allow-router-services-LAN`. Jump не сужаем.
  Блок непрерывен, `set` существующих правил, снимок через `doBackup`.
- Restore FakeTLS клиентами.
- Натурный опыт MSS: clamp на frontend HAProxy или mangle WAN, не
  `client_mss` в контейнере. Synlimit в контейнере не включать.
- ME — отдельный шаг, только если Direct не ходит.
- WEB SNI-split — конечная стадия после края: FakeTLS и WEB вместе.
  Непроверенный Android остаётся на FakeTLS. FakeTLS не снимать.

## Вне рамок

- `privileged=yes` и образ `prod-netfilter` на CHR.
- Выбор FQDN, terminator, `base_path` для WEB в этом утверждении.
  Стадия WEB ждёт края, не полного Android-инвентаря.
- Снятие FakeTLS после появления WEB. Секреты `ee` в WEB не живут;
  клиенты ниже пола остаются на `tg://proxy`.
- Смена `RUST_LOG` на `info` или `debug`.
- Включение `use_middle_proxy=true` без факта отказа Direct.
- Возврат `client_mss`/`synlimit` в toml telemt.
- Панель `telemt-webui` (кроме доступа к API с её veth).
- anna, capxl и прочие устройства.
- Коммит, `push`, публикация секретов и операторского toml в Git.
  Локальный снимок `src/containers/*file.live` — для приёмки, не
  для Git (кроме `README.md` каталога).

## Затрагиваемые capabilities

- `chr-telemt` — см. [`specs/chr-telemt/spec.md`](specs/chr-telemt/spec.md).

## Критерии приёмки

- [x] В `design.md` есть таблица оверлея (дефолт 3.5.17 / операторские
  поля / не переносить), схема hop WAN → HAProxy → telemt для MSS и
  клиентский пол WEB (Desktop 7.1.2+, iOS 13.0+, Android 12.10.4+).
  Проверка: чтение `design.md`.
- [x] Слитый toml не содержит `0.0.0.0/0` в metrics whitelist, содержит
  loopback в API whitelist, `use_middle_proxy=false`, `synlimit` выключен,
  ключей `client_mss` нет. Секреты в spec и чат не скопированы.
  Проверка: чтение локального toml без вывода секретов; поиск
  `0.0.0.0/0` и `client_mss`.
- [x] На CHR `remote-image` контейнера `telemt` — тег `3.5.17`, не
  `latest`. Целевой `RUST_LOG=error` (на время отладки WEB допускался
  временный `debug`, потом вернуть `error`). Healthcheck liveness на
  оверлее `good`.
  Проверка: снимок после `doBackup` и status контейнера.
  Требует подтверждения: запись контейнера и toml на CHR.
- [x] В теле `port-rdr-docker-chain` на CHR dst-nat 9090 и 8088 имеют
  `dst-address-list=alist-nat-external-ip`, блок jump → тело → `return`
  непрерывен, чужие правила цепочки не разрезаны. `in-interface-list`
  на этой цепочке RouterOS отвергает (jump из `output`) — в design
  зафиксировано, на правилах нет.
  Проверка: полный список nat в снимке.
  Требует подтверждения: запись nat на CHR.
- [x] Клиент FakeTLS с операторской `ee`-ссылкой поднимает сессию после
  restore. Проверка: живой клиент на стадии практики.
  Требует подтверждения: диагностика на CHR.
- [x] На стадии WEB обе схемы живы: `[web] enabled=true` и `tls`/`ee`
  не сняты. Кто не на полу — на FakeTLS. `web_trusted_proxy_cidrs`
  содержит адрес, который telemt **видит** как TCP-peer Caddy
  (на CHR после `masq docker` — шлюз `172.17.0.1/32` рядом с
  `172.17.0.4/32`). Оператор подтвердил `tg://webproxy` на iPhone.
  Проверка: toml; живой `ee`; живой WEB-клиент.
- [x] `git diff --check` без замечаний по файлам `spec/` этого изменения.
- [x] Живые конфиги края сняты локально в `src/containers/` (gitignore,
  кроме `README.md`): минимум `haproxyfile.live`, `telemtfile.live`,
  `caddyfile.live`, `gliderfile.live`. Вариант A: в HAP —
  `BACK_go_l4loop` + `accept-proxy` + `BACK_telemt_web`; в telemt —
  `web_client_ip_source=x_forwarded_for` и trusted с пиром HAP.
  gitwatch отдельного файла не имеет — снимок env в
  `gitwatchenvs.live` / `GITWATCH_ENVS`. Секреты в Git и чат не
  копировать. Проверка: список файлов и маркеры без dump секретов.
- [x] Наблюдение WEB — часть задачи и приёмки: файл
  [`web-observation.md`](web-observation.md) содержит сценарные тесты
  ST-01…ST-10, накопляемый Score на интервале (порог ≥85) и предложения
  тюнинга; в `design.md` — таблицы M1–M11 / S1–S5 и ссылка на файл.
  Evidence `evidence/web-observation-*.md` / `web-score-*.md`.
  Проверка: чтение `web-observation.md`; оператор S* + Score/canary.
- [x] Хвост отладки: `RUST_LOG=error`, `[web.debug] enabled=false`,
  telemt healthy, `doBackup` и снимок `_autobranch` после записи env.
  Проверка: envs/снимок.
- [x] Наблюдение WEB на интервале: Score ≥85 (факт ~100 за ≥2 ч),
  оператор S1–S4 (S4* public seek LTE); S5 отложен до явного restart.
  Долговременный decoy-loop **не** останавливать до команды оператора.
  Проверка: `evidence/web-score-*.md`, `web-observation-*.md`.
- [x] Перед archive: снят флаг хук-лага CHR
  (`/tmp/mikroconf-chr-ssh-stage-bypass`); код поддержки bypass в
  `block-remote-shell.py` оставлен (env/flag off = обычный gate).
  На canary 2026-12-15 оператор допустил обход хук-лага, затем стоп.

## Открытые вопросы

- Второй jump с `list-l2tp-tunnels` на 9090/8088 (как 015 на anna)
  не делаем, пока scrape метрик с туннеля на публичный IP не нужен.
  Назначение тела: `alist-nat-external-ip`. `in-interface-list` на
  `port-rdr-docker-chain` недоступен — см. design.
- Режим HAProxy на 443 подтверждён практикой 3.5: stream `mode tcp`,
  SNI inspect, `send-proxy-v2` на FakeTLS-backend telemt. На
  WEB-backend Caddy `send-proxy-v2` не ставить (ломает TLS на
  WEB-хосте). Clamp MSS 92 на общем frontend нельзя.
  `client_mss`/`synlimit` в контейнере не возвращаем.
- Край WEB закрыт практикой: поддомен (не apex), пустой `base_path`,
  Caddy terminator, SNI в HAProxy, `web.carrier=https`. Имя хоста
  не в spec. FakeTLS остаётся; Android без проверки — на `ee`.
  Опционально позже: сузить `masq docker`, чтобы peer Caddy→telemt
  снова был `172.17.0.4` без доверия шлюзу в WEB trusted.
- Неполные `user_max_tcp_conns` / `user_max_unique_ips` оставляем как
  в операторском toml, не дополняем.
- Хвост env закрыт (`RUST_LOG=error`, debug off). Canary WEB: Score~100,
  S1–S4; S5 опционально. Хук-лаг bypass на окно телеметрии — снять
  перед archive. Loop decoy держать, пока оператор не скажет стоп.
