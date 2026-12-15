# WEB: сценарные тесты, оценка на интервале, тюнинг

Часть задачи и приёмки 017. Канон критериев M/S — в `design.md`
§ «Наблюдение WEB». Здесь — **исполняемые сценарии**, **накопляемая
синтетическая оценка** и **предложения тонкой настройки** под край
варианта A (HAP L7 + XFF → telemt `:9443`).

Секреты, `auth_header`, bridge capability и PEM в файл не писать.
Источники: telemt 3.5.17 `docs/WEB/WEB_PROXY`, `docs/WEB/PROXY_PING`;
практика CHR 017.

---

## 1. Сценарные тесты (ST)

Каждый ST: предусловия → шаги → ожидаемый результат → ID критериев.
Pass/fail фиксировать в `evidence/` (дата, кто выполнял).

### ST-01 — Публичный TLS и decoy (агент)

**Предусловия:** DNS `go` → CHR; HAP вариант A; telemt WEB up.

1. `curl -4 --noproxy '*' -v --max-time 15 https://go…/`  
2. `curl` на `https://go…/no-such-path-017`  
3. Сверить заголовки: нет TLS EOF; нет `Cache-Control: no-store` с
   телом ~10 B private not-found.

**Ожидание:** handshake OK; ответ decoy/upstream (`server: Caddy` или
тело сайта); M3, M6.

### ST-02 — Client IP через фронт (агент, кратко)

**Предусловия:** можно править HAP (bak есть).

1. Временно на `FRONT_go_https`:  
   `http-response set-header X-Variant-A-Src %[src]`  
2. Restart/reload только `haproxy`.  
3. Снять egress (`ifconfig.me` / аналог).  
4. `curl -D - https://go…/` — сравнить `X-Variant-A-Src` с egress.  
5. Убрать hdr, restart HAP.

**Ожидание:** hdr = egress ≠ `127.0.0.1` ≠ `192.168.97.4`; M4.
Параллельно cfg: trusted M5, маркеры A — M11.

### ST-03 — Bridge без утечки секрета (оператор или агент LAN)

1. Получить свежий bridge URL из API/панели (не в чат).  
2. `GET` через публичный TLS.  
3. Ожидание: HTML bridge (не private not-found); M7.

### ST-04 — iPhone WEB canary (оператор)

1. Импорт `tg://webproxy` (carrier `https`).  
2. Сессия ≥5 мин; одно входящее/исходящее сообщение.  
3. Одно медиа (фото/голос).  
4. Уход в фон ≥60 с → возврат, отправка сообщения.

**Ожидание:** S1, S4; при обрыве — зафиксировать время и сеть.

### ST-05 — Desktop WEB (оператор)

1. Клиент на полу версий (design).  
2. Подключение WEB; чат ≥5 мин.  
3. Sleep/фон ОС → reconnect.

**Ожидание:** S2, S4.

### ST-06 — Параллельный FakeTLS (оператор + агент)

1. На втором устройстве/профиле — живой `ee`.  
2. Пока WEB (ST-04/05) активен, обмен в FakeTLS.  
3. Агент (опционально): при временно `RUST_LOG=debug` — строка
   `PROXY protocol header parsed` с `client=` ≠ HAP.

**Ожидание:** S3, M8; FakeTLS не «отваливается» из‑за WEB.

### ST-07 — Рестарт telemt (оператор + агент)

1. Зафиксировать: WEB и `ee` живы.  
2. `/container/restart telemt` (не stop caddy/glider).  
3. Дождаться healthy.  
4. Повтор ST-04 краткий (подключение) + проверка `ee`.

**Ожидание:** S5; M1 после рестарта.

### ST-08 — Longevity 30 мин (оператор)

1. WEB-сессия открыта 30 мин без принудительного reconnect.  
2. Каждые ~10 мин — лёгкое сообщение.  
3. Параллельно агент: ST-09 сэмплы (ниже).

**Ожидание:** нет неприемлемых обрывов (S4); вклад в интервальную
оценку.

### ST-09 — Телеметрия сэмпл (агент, LAN)

Период: каждые 5 мин на окне наблюдения (см. §2).

1. `GET /v1/runtime/web/status` (whitelist + Authorization).  
2. Записать без токена: `ingress` state, `operator_lifecycle`,
   `capacity` saturation/reject counters (дельты), decoy_upstream age.  
3. Опционально Prometheus: `telemt_web_*` rate reject / sessions.  
4. Публичный `curl` go decoy (ST-01 шаг 1) — latency wall ms.

**Ожидание:** нет `deadline_exceeded`; нет устойчивой saturation;
M10 на интервале.

### ST-10 — Холостой probe vs private (агент)

1. `GET https://go…/?bridge=deadbeef` (заведомо битый).  
2. Ожидание: decoy или безопасный отказ **без** утечки private
   not-found как у неверного trust (сравнить с эталоном private 10B
   из design).

**Ожидание:** anti-probe; не путать с M7 fail.

---

## 2. Накопляемая синтетическая оценка на интервале

### 2.1. Окно и частота

| Параметр | Значение приёмки 017 |
|---|---|
| Окно canary | **24 ч** (минимум **2 ч**, если 24 нереалистичны) |
| Сэмпл агента ST-09 | каждые **5 мин** |
| Субъективный чек ST-04/06 | старт, +1 ч, конец окна |
| Longevity ST-08 | ≥1 раз за окно |

Артефакт: `evidence/web-score-<YYYYMMDD>.md` или строки в этом
evidence — таблица сэмплов + итог Score.

### 2.2. Сырые ряды (на каждый сэмпл t)

| Поле | Источник |
|---|---|
| `ts` | UTC |
| `decoy_ok` | 1 если ST-01 без TLS EOF / без private 10B |
| `decoy_ms` | wall time curl go `/` |
| `ingress_ok` | 1 если runtime ingress ∈ {running, starting} |
| `lifecycle_ok` | 1 если operator ≠ deadline_exceeded / force_closing без причины |
| `reject_delta` | прирост typed rejects / overload с прошлого сэмпла |
| `sat_flag` | 1 если capacity сообщает устойчивую saturation |
| `web_session_ok` | 1/0/NA — оператор «сессия жива» |
| `ee_ok` | 1/0/NA — параллельный FakeTLS |
| `ux_ok` | 1/0/NA — нет жалобы на залипание с прошлого чека |

### 2.3. Нормированные компоненты (0…1)

За окно N сэмплов:

- `A_avail` = mean(`decoy_ok` ∧ `ingress_ok` ∧ `lifecycle_ok`)
- `A_err` = 1 − clip( sum(`reject_delta`) / max(1, N) / R0 , 0…1)  
  где R0 = 5 rejects/сэмпл как «плохой» масштаб (подогнать по факту)
- `A_sat` = 1 − mean(`sat_flag`)
- `A_lat` = 1 если p95(`decoy_ms`) ≤ 800; иначе  
  max(0, 1 − (p95 − 800) / 2200)  (0 при p95 ≥ 3000)
- `A_sess` = mean(`web_session_ok`) по не-NA
- `A_ee` = mean(`ee_ok`) по не-NA
- `A_ux` = mean(`ux_ok`) по не-NA

`decoy_ms` — **не** Android proxy-list ping (см. PROXY_PING: WEB ping
мерит другие границы, часто 1000–1500 ms vs native 50–150). Для
синтетики 017 используем wall curl decoy + субъективный UX, не UI ping
как единственный KPI.

### 2.4. Итоговый Score

```text
Score = 100 * (
  0.25 * A_avail +
  0.15 * A_err +
  0.10 * A_sat +
  0.10 * A_lat +
  0.20 * A_sess +
  0.10 * A_ee +
  0.10 * A_ux
)
```

Если все `web_session_ok`/`ee_ok`/`ux_ok` = NA (нет оператора на
окне) — Score **не** считать приёмкой; только инфраструктурная
половина (`A_avail…A_lat`) → `Score_infra` с перенормировкой весов
0.25/0.15/0.10/0.10 → сумма 0.60 → ×100/0.60.

| Порог | Смысл |
|---|---|
| Score ≥ 85 | приёмка наблюдения WEB на интервале |
| 70 ≤ Score < 85 | canary: тюнинг §3, повтор окна |
| Score < 70 | не закрывать 017 verify по WEB-наблюдению |

Штраф −15 к Score (после формулы), если за окно был инцидент
«private not-found при живом trusted» или stop caddy/glider из агента.

---

## 3. Предложения тонкой настройки / тюнинга

Порядок: сначала измерить (ST-09 + PROXY_PING diagnosis), потом крутить
один рычаг за раз, окно ≥30 мин.

### 3.1. Уже зафиксировано краем A (не ломать без причины)

| Рычаг | Сейчас | Комментарий |
|---|---|---|
| TLS terminate | HAP L7 `go` | не возвращать go на Caddy `:2443` + send-proxy |
| Loop PROXY | send-proxy-v2 + accept-proxy | иначе XFF=127.0.0.1 |
| `web.carrier` | `https` | обязательно при iOS; не включать `carriers` |
| `decoy_fasttrack_mode` | `off` | anti-probe |
| `RUST_LOG` | `error` | debug только на окно |
| `[web.debug]` | `enabled=false` | включать точечно для `/web-status` |
| Не stop | caddy, glider | hop агента |

### 3.2. Таймауты и long-poll (если обрывы ~25 с / «висит»)

| Рычаг | База CHR | Предложение |
|---|---|---|
| `web.timeouts.long_poll_secs` | 25 | оставить; HAP `FRONT_go` client/server уже 65s > 25 |
| HAP `timeout client/server` на L7 | 65s | если long-poll режут — поднять согласованно с Caddy decoy |
| `stream_first_byte_secs` | 30 | при медленном DC/ME — смотреть trace, не слепо + |
| `bridge_retry_secs` | 90 | не суммировать в ping; трогать при fail recovery |

Симптом «отвал ровно на N секунд» → сверить N с frontend timeout и
`long_poll_secs` (WEB_PROXY Troubleshooting).

### 3.3. Latency / UX (S4, Android list ping)

По PROXY_PING: UI ping WEB ≠ ICMP и ≠ ME RTT; часто выше Classic из‑за
carrier/WebView, не из‑за «плохого TLS».

| Действие | Когда |
|---|---|
| Включить на окно `[web.debug]` + timings/frames, `/web-status` | высокий UX ping / залипания |
| Сверить Direct vs ME (`use_middle_proxy` сейчас false) | высокий ME RTT при живом WEB |
| Не включать `web.retry_jitter` «для магии» | только если видны retry 503/250ms и DPI-подозрение; default off |
| Не ждать чудес от `https-lanes` на iOS | iOS только `https` |
| Desktop-only: осторожно пробовать lanes/WS | отдельный профиль, не общий iOS link |

### 3.4. Capacity / rejects (A_err, A_sat)

| Рычаг | База | Крутить если |
|---|---|---|
| `max_http_connections` / handlers | limits toml | рост reject/saturation в ST-09 |
| `max_sessions_global` / per_ip | … | много устройств за NAT |
| `http_connection_capacity_action` | `drop` | оставить; не silent queue без лимита |
| HAP `maxconn` | 4096 global | редко упираемся раньше telemt |

### 3.5. Trust / XFF (регрессии M4/M7)

| Действие | Зачем |
|---|---|
| Не расширять trusted до `/0` | подделка XFF |
| При смене SNAT/preserve — пересчитать peer | masq → был 172.17.0.1 |
| После правок HAP loop — всегда ST-02 | регресс 127.0.0.1 |

### 3.6. Decoy / контент

| Действие | Зачем |
|---|---|
| Выровнять `/srv` apex vs decoy upstream | www/apex 404 size 9 сейчас — контент, не XFF |
| Не резать path на HAP для go | весь vhost в telemt |
| Alt-Svc / UDP h3 | уже снимали на WEB-хосте; не возвращать без UDP |

### 3.7. Наблюдаемость (операционный минимум)

1. Canary Score §2 на 2–24 ч после любого тюнинга.  
2. Victoria/syslog prefix `telemt` / `haproxy` — без query/Authorization.  
3. Metrics 9090 только LAN (`alist-nat-external-ip`).  
4. Временный debug → вернуть `enabled=false` + `RUST_LOG=error` до
   закрытия приёмки.

---

## 4. Связь с приёмкой 017

- Выполнить ST-01…ST-07 минимум один раз (агент + оператор).  
- Набрать Score ≥ 85 на окне §2 **или** явный отказ оператора от
  24ч с Score_infra ≥ 85 + S1–S5 ok на коротком canary.  
- Тюнинг §3 — не блокер, если Score уже ≥ 85; иначе выбрать 1–2
  рычага из §3.2–3.4 по симптомам и повторить окно.

Evidence прогонов: `evidence/web-observation-*.md`,
`evidence/web-score-*.md`.
