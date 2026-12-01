# device-inventory: дельта

## ADDED Requirements

### Requirement: Версия anna в inventory совпадает со снимком

В `doc/devices/inventory.md` для устройства `anna` указана версия
RouterOS из актуального безопасного снимка `src/config/anna.safe.rsc`
(на момент change — 7.25.1). Замечания парка не закрепляют для anna
устаревшую минорную версию.

#### Scenario: Строка anna

- WHEN читают таблицу inventory
- THEN у `anna` поле RouterOS равно версии из шапки снимка anna
- AND нет утверждения, что anna на 7.24.1, если снимок новее
