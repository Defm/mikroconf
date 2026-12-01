# anna — обзор устройства

`anna` — центральный home-edge роутер парка (RB5009UPr+S+). На нём сходятся
WAN, сегменты LAN, управление точками доступа, туннель к CHR и контейнерные
службы. Безопасный снимок конфигурации без `show-sensitive` лежит в
[`src/config/anna.safe.rsc`](../../src/config/anna.safe.rsc). Версию RouterOS
и пакеты смотрите в [`inventory.md`](inventory.md).

## Роль в сети

- Единственная точка выхода в интернет для основного и гостевого контуров.
- DHCP, DNS и NTP для локальных сетей; часть клиентского DNS
  перенаправляется на резолвер устройства.
- CAPsMAN для `capxl` (и self-cap на самой anna). Параллельно держится
  заготовка `/interface wifi` (wifiwave2) — осознанный запас под переход,
  не «второй живой» контур для текущего `capxl` на пакете `wireless`.
- L2TP-клиент `chr-tunnel` к CHR; policy-routing и OSPF завязаны на этот
  туннель и отдельные routing table (VPN / byedpi).
- Контейнеры на USB: byedpi, netronome, victoria-logs; публикация HTTP(S)
  через `/ip reverse-proxy` (`*.anna.home`).

## Сегменты L2/L3

| Мост | Назначение (кратко) |
|---|---|
| `main-infrastructure-br` | Основная LAN/WLAN, DHCP по классам устройств |
| `guest-infrastructure-br` | Гостевая сеть; изоляция от main через routing rule |
| `docker-infrastructure-br` | veth контейнеров, byedpi-туннель |
| `adm-netinstall-br` | Netinstall / служебный контур |
| `ospf-loopback-br` | Loopback для OSPF |

Точные префиксы и пулы — в снимке (`/ip address`, `/ip dhcp-server network`).
Адреса управления и секреты в этой документации не приводятся.

## Соседи и зависимости

- **capxl** — подчинённая точка: classic CAPsMAN с anna, провод к LAN.
- **CHR** — удалённый peer: L2TP, часть сертификатов reverse-proxy
  (`C.anna.proxy@CHR`), контур backup/SFTP в эксплуатационных сценариях.
- **Wirenboard / MQTT** — брокер `wb.home`, клиент anna (will и подписки);
  не путать с контейнерами на docker-мосту.

## Что сознательно не упрощается

В снимке остаются осознанные «сложные» зоны: dual Wi‑Fi control plane,
mangle VPN/byedpi, accounting-очереди, DUMMY-маркеры в filter. Их разбор
и чистка — вне обзора; актуальный backlog изменений — в `spec/changes/`.

## Связанные материалы

- Инвентарь парка: [`inventory.md`](inventory.md)
- Снимок: [`src/config/anna.safe.rsc`](../../src/config/anna.safe.rsc)
- Канонические скрипты: `src/scripts/`
- Конвейер backup: [`../operations/backup-pipeline.md`](../operations/backup-pipeline.md)
