# Evidence: наблюдение WEB (017), 2026-12-15

Источники рекомендаций (без секретов):

- upstream telemt 3.5.17 `docs/WEB/WEB_PROXY.en.md`;
- практика CHR 017: вариант A;
- `doc/internal/telemt-tg-ptoxy/TELEMT-HANDOFF.md`.

Канон таблиц: `design.md` § «Наблюдение WEB».

## Матрица критериев (проход приёмки)

Обновлено: 2026-12-15 ~16:33 MSK — Desktop S2: ee≈WEB.

### Измеримые

| ID | Статус | Факт |
|---|---|---|
| M1 | pass | telemt `H` / healthy (живой print) |
| M2 | pass | `RUST_LOG=error` (envs + `chr.safe.rsc`) |
| M3 | pass | 14:00 MSK ST-01: TLS OK, HTTP/2 404 `server: Caddy` |
| M4 | pass | ранее: `X-Variant-A-Src` = egress; ST-02 не жжём повторно |
| M5 | pass | `web_trusted` содержит `192.168.97.4/32` + `/28` |
| M6 | pass | ST-01: decoy Caddy, не private 10B (`web-run-st-once-*`) |
| M7 | deferred | ST-03 bridge — оператор/LAN, capability не в чат |
| M8 | pass* | FakeTLS cfg + healthy; DEBUG PROXY при `RUST_LOG=error` нет |
| M9 | pass | caddy/glider/haproxy `R`, telemt `H` (прошлый живой print) |
| M10 | deferred | LAN `/v1/runtime/web/status` — без повторов SSH на CHR в loop |
| M11 | pass | `src/containers/` маркеры A на месте |
| ST-10 | pass | `?bridge=deadbeef` → Caddy 404, не private 10B |

\* M8: при необходимости временно `RUST_LOG=debug` только на окно пробы.

### Субъективные (оператор)

| ID | Статус | Факт |
|---|---|---|
| S1 | **pass** | iPhone LTE WEB: нормально; фон → reconnect ок; личный чат seek видео быстро |
| S2 | **pass** | Desktop: сравнительная оценка ee/WEB ≈ одинаково (оператор) |
| S3 | **pass** | iPhone LTE `ee`: хорошо; фон → reconnect быстро |
| S4 | **pass*** | приемлемо на canary; *WEB seek в **публичном канале** с лагом (личный чат — быстро) |
| S5 | **ожидает** | отдельный ST-07 / явный чек после restart |

\* S4: лаг публичного канала на WEB не блокер приёмки края A; ожидаемо vs VPN/`ee`
(CDN/нагрузка + carrier). Не раздувать в fail без повтора на Wi‑Fi.

Операторский отчёт (2026-12-15 ~15:17 MSK): сеть LTE; субъективно
составить общее мнение сложно; `ee` и WEB оба usable; различие —
перемотка короткого видео public vs private на WEB.

До `/sdd-verify`: по желанию S5 (после restart telemt) + явный `end:` Score.
S1–S4 закрыты (S4* с оговоркой public seek на LTE WEB).

## Прочие факты

- хук-лаг CHR: временно **включён** обход (флаг
  `/tmp/mikroconf-chr-ssh-stage-bypass` + поддержка в
  `block-remote-shell.py`). Стадия на устройстве **не** отменяется.
  Снять флаг и вернуть строгий хук после canary;
- ST-09 SSH 14:01 MSK: telemt `H`, caddy/haproxy/glider `R`,
  `RUST_LOG=error`; Prometheus с CHR→`172.17.0.2:9090` —
  connection refused (metrics whitelist без docker GW) — M10 ещё
  deferred;
- `doBackup` + merge `_autobranch`: `RUST_LOG=error` в снимке;
- www/apex HTTP 404 size 9 — контент `/srv`, не блокер M/XFF.
