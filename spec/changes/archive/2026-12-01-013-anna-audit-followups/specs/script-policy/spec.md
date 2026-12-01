# script-policy: дельта

## ADDED Requirements

### Requirement: Матрица policy scheduler anna

Для каждого `/system scheduler` на anna в change есть строка матрицы:
имя, текущий policy, предложенный минимум, доказательство по семьям
команд в теле скрипта (канон `src/scripts` или source снимка).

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
