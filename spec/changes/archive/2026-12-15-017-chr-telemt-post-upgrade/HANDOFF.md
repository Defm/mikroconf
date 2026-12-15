# Handoff: 017-chr-telemt-post-upgrade

Дата: 2026-12-15  
Статус изменения: **`archived`**
(`spec/changes/archive/2026-12-15-017-chr-telemt-post-upgrade/`).
Capability: `spec/capabilities/chr-telemt/spec.md`.
Decoy-loop остановлен; bypass-флаг снят (2026-12-15).  
Аудитория: следующий агент / оператор без полного перечитывания чата.  
Секреты, PEM с ключом, `auth_header`, inventory host/port/key в этот
файл не писать.

Канон решения: `proposal.md`, `design.md`, `tasks.md`,
`specs/chr-telemt/spec.md`. Этот handoff — оперативная сводка края.

---

## Бриф для агента

1. **Цель 017.** Вернуть операторский telemt поверх дефолта 3.5.17 на
   CHR: пин образа, оверлей toml, сужение 9090/8088, FakeTLS жив,
   затем WEB рядом с FakeTLS, реальный client IP на WEB.

2. **Образ.** `ghcr.io/telemt/telemt:3.5.17`. Целевой `RUST_LOG=error`
   (на отладке WEB мог стоять `debug` — вернуть `error` перед закрытием).

3. **Край сейчас — вариант A (утверждён).** HAP на публичном `:443`.
   SNI `go…` → L7 offload на HAP → plain HTTP + один
   `X-Forwarded-For` → telemt WEB `:9443`. FakeTLS default → telemt
   `:443` с `send-proxy-v2`. Сайты → Caddy `:1443`. SNI `proxy` →
   glider (агентский hop). **Из агента не stop `caddy`/`glider`.**

4. **Обязательный PROXY на loopback go.** `BACK_go_l4loop` →
   `127.0.0.1:9444` с `send-proxy-v2`; `FRONT_go_https` bind
   `accept-proxy` + ssl. Без этого `%[src]` / XFF = `127.0.0.1`.
   Проба: временный `X-Variant-A-Src: %[src]` совпал с egress клиента.

5. **Trusted WEB.** `web_client_ip_source = "x_forwarded_for"`.
   `web_trusted_proxy_cidrs` включает `172.17.0.0/28` и пир HAP
   `192.168.97.4/32` (после preserve NAT HAP→docker без SNAT).

6. **Схема B отвергнута для client IP.** Отдельный Caddy `:2443` для
   `go` жил, но без L4 PROXY на Caddy реальный IP в XFF не получить;
   любой `send-proxy` на BACK→Caddy `:2443` давал TLS EOF (в т.ч. на
   stock и с `listener_wrappers`).

7. **Пилот caddy-l4 прерван.** Stop Caddy рвёт hop и ACME store.
   Образ `alexandzors/caddy:latest-l4` оставлен; схема края не на нём.

8. **Приёмка конфигов.** Живые файлы в `src/containers/` (gitignore
   кроме `README.md`) — часть задачи и критериев приёмки. Минимум:
   `haproxyfile.live`, `telemtfile.live`, `caddyfile.live`,
   `gliderfile.live`. gitwatch app-файла нет → `gitwatchenvs.live`.

9. **Не трогать без согласия.** `doBackup` / nat / firewall /
   restart telemt+caddy+glider пачкой; коммит/push; `master`;
   публикация toml с секретами.

10. **Наблюдение WEB — часть приёмки.** Канон исполнения:
    [`web-observation.md`](web-observation.md) (ST-01…ST-10, Score≥85
    на интервале, тюнинг §3). Краткие M/S — в `design.md`. Evidence
    `evidence/web-observation-*.md`. Upstream: `WEB_PROXY` +
    `PROXY_PING` 3.5.17.

11. **Canary WEB (2026-12-15).** `RUST_LOG=error`;
    `[web.debug] enabled=false`. Score ~100 за ≥2 ч
    (`evidence/web-score-20261215.md`). S1–S4 pass (S4*: LTE WEB
    seek в публичном канале с лагом). S5 — только после явного
    restart telemt. Decoy-loop 5 мин **держать**, пока оператор
    не скажет стоп. Хук-лаг bypass: флаг
    `/tmp/mikroconf-chr-ssh-stage-bypass` (снять перед archive).
    Перед archive: стоп loop → снять флаг → `/sdd-verify` →
    `/sdd-archive` (при необходимости свежий `doBackup`/pull).

---

## Топология края (вариант A)

```text
WAN :443 → HAP FRONT_tls (mode tcp, SNI)
  ├─ go.usetheforce.io
  │    → BACK_go_l4loop (send-proxy-v2) → 127.0.0.1:9444
  │    → FRONT_go_https (accept-proxy, TLS terminate, ALPN h2/http1.1)
  │    → BACK_telemt_web: Host=go…, del/set XFF=%[src]
  │    → telemt :9443 transport=web
  │         decoy: http_upstream → Caddy :80 → /srv
  │         bridge/?tg WEB: telemt
  ├─ proxy.usetheforce.io → glider :8443
  ├─ www / relay / webui / hermes → Caddy :1443
  └─ default (FakeTLS SNI) → telemt :443 send-proxy-v2
```

Откат HAP: bak на устройстве
`docker/runs/haproxy/haproxy.cfg.bak-variantA-*` (и более ранние
`bak-l4pilot`, `bak-20261214`) + restart только `haproxy`.

---

## Что уже закрыто по tasks

| Блок | Итог |
|---|---|
| 1.x планирование | оверлей, NAT-соседи, пол клиентов WEB |
| 2.x toml + пин 3.5.17 | локальный слитый toml; образ в design |
| 3.x практика | overlay на CHR, nat 9090/8088, FakeTLS, MSS/ME |
| 4.1 WEB | SNI-split, iPhone `tg://webproxy`, trusted после masq |
| 4.2 схема B | инфра `:2443`/preserve; client IP не закрыт |
| 4.3 вариант A | L7 + PROXY-loop + XFF; caddy/glider не stop |
| 5.1–5.2 | check-repository; снимок `src/containers/` |

Критерии в `proposal.md` отмечены; открытый хвост отладки — в том же
файле («Открытые вопросы»).

---

## Маркеры сверки (без секретов)

В `haproxyfile.live`:

- `use_backend BACK_go_l4loop if { req.ssl_sni -i go… }`
- `server go_offload 127.0.0.1:9444 send-proxy-v2`
- `bind 127.0.0.1:9444 accept-proxy ssl …`
- `backend BACK_telemt_web` + `X-Forwarded-For %[src]`

В `telemtfile.live`:

- listener `port = 9443`, `transport = "web"`
- `web_client_ip_source = "x_forwarded_for"`
- trusted содержит `/28` и `192.168.97.4/32`
- `[web] enabled = true`, vhost host = WEB-хост

В `caddyfile.live`: сайт `go` на `CADDY_WEB_PORT` (2443) может
оставаться как запас схемы B; публичный путь go идёт через HAP L7,
не через stream на `:2443`.

`gliderfile.live` — hop агента; не ломать при экспериментах с краем.

---

## Типичные симптомы и куда смотреть

| Симптом | Куда |
|---|---|
| go TLS EOF после `send-proxy` на Caddy | не включать PROXY на BACK→`:2443`; это схема B |
| go `%[src]` / XFF = `127.0.0.1` | нет `send-proxy-v2`/`accept-proxy` на loop |
| WEB bridge local `404` / `no-store` | trusted peer ≠ фактический TCP-peer |
| iPhone WEB мёртв, curl жив | `Alt-Svc` / UDP h3 на объявленном порту |
| агент потерял доступ к CHR | stop caddy или glider / SNI `proxy` |
| decoy go `server: Caddy`, пустое/короткое тело | telemt upstream decoy; не значит «мимо telemt» |

---

## Локальные артефакты

| Путь | Назначение |
|---|---|
| `spec/changes/017-chr-telemt-post-upgrade/` | SDD изменения |
| `src/containers/*file.live` | живые конфиги края (не Git) |
| `src/containers/README.md` | имена и маркеры снимка (в Git) |
| `src/containers/gitwatchenvs.live` | env gitwatch |
| `doc/internal/telemt-tg-ptoxy/` | handoff сообщества + локальный toml |
| bak на CHR `/docker/runs/haproxy/`, `/docker/runs/telemt/` | откат |

Community handoff (не состояние CHR):  
`doc/internal/telemt-tg-ptoxy/TELEMT-HANDOFF.md`,
`PANEL-HANDOFF.md`.

---

## Следующие шаги (оператор)

1. Субъективные S1–S5: `tg://webproxy` ≥5 мин + медиа; параллельный
   `ee`; UX приемлемый.
2. Дождаться свежего `doBackup`/gitwatch и `git pull` `_autobranch`
   после `RUST_LOG=error` (если ещё не в worktree).
3. `/sdd-verify`, затем `/sdd-archive`.

Вне рамок 017: панель webui как продукт, anna/capxl, публикация
секретов, слепой перенос toml, `privileged` / `prod-netfilter`.
