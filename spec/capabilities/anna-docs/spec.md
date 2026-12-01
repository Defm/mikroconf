# anna-docs

Обзорная документация устройства anna в `doc/devices/`.

## Requirements

### Requirement: Overview anna в doc/devices

В `doc/devices/` есть обзор anna на русском: роль edge-роутера, мосты
и сегменты (main, guest, docker, netinstall), связь с capxl (CAPsMAN) и
CHR (L2TP), контейнерный контур, указатель на `src/config/anna.safe.rsc`.
Документ без секретов, credentials и абсолютных путей станции.

#### Scenario: Обзор читаем без чата

- WHEN открывают overview anna в `doc/devices/`
- THEN понятны роль и основные сегменты
- AND названы связи capxl и CHR
- AND есть указатель на safe-снимок
- AND нет паролей, токенов и абсолютных путей хоста разработки
