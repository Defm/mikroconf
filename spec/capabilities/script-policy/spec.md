# script-policy

Сужение `policy` у script/scheduler на anna только по доказанной
матрице семейств команд.

## Requirements

### Requirement: Матрица policy scheduler anna

Перед сужением policy на anna есть матрица по всем `/system scheduler`:
имя, текущий policy, предложенный минимум, доказательство по семьям
команд в теле скрипта (канон `src/scripts` или source снимка).
Эталон матрицы 013 — в архиве изменения.

#### Scenario: Покрытие scheduler

- WHEN сверяют список scheduler снимка anna с матрицей
- THEN у каждого scheduler есть строка матрицы

### Requirement: Сужение policy только с доказательством

Policy script/scheduler на anna сужают только если минимум доказан
статическим разбором. Строки без доказательства не меняют.

#### Scenario: Недоказанное не трогаем

- WHEN apply сужает policy
- THEN изменены только имена со статусом доказано в матрице
- AND прочие scheduler сохраняют прежний policy
