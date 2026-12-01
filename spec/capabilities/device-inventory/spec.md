# device-inventory

Версии устройств в `doc/devices/inventory.md` совпадают с актуальными
безопасными снимками `src/config/*.safe.rsc`.

## Requirements

### Requirement: Версия anna в inventory совпадает со снимком

В `doc/devices/inventory.md` для устройства `anna` указана версия
RouterOS из актуального безопасного снимка `src/config/anna.safe.rsc`.
Замечания парка не закрепляют для anna устаревшую минорную версию.

#### Scenario: Строка anna

- WHEN читают таблицу inventory
- THEN у `anna` поле RouterOS равно версии из шапки снимка anna
- AND нет утверждения, что anna на устаревшей минорной версии, если
  снимок новее
