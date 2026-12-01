# 015-l2tp-syslog-dstnat: шаги

## 1. Запись одной сессией

- [x] 1.1 На anna одной SSH-сессией добавить jump, сверить порядок,
  снять torch и только потом запустить `doBackup`. Цепочка `dstnat`,
  действие `jump`, `jump-target=port-rdr-docker-chain`,
  `dst-address-list=alist-nat-192.168.90.1`,
  `in-interface-list=list-l2tp-tunnels`, comment
  `port-rdr-docker-chain-l2tp`. Якорь `place-before` — правило
  `chain=dstnat` с comment `accept tunnel traffic`, не одноимённое
  правило `srcnat`. Тело `port-rdr-docker-chain` не менять. Списки
  `list-router-input-services` и `list-containers-outer` не менять.
  Filter не менять. Если список nat не совпал с design или torch
  `chr-tunnel` порт `5140` не показывает назначение `192.168.80.160`,
  снять jump по comment в этой же сессии, `doBackup` не запускать и
  остановиться. Иначе `/system script run doBackup` и дождаться
  успеха. Секреты не выводить.
  Проверка: print nat от прежнего jump до dstnat `accept tunnel
  traffic`. Прежний jump, dst-nat syslog и `return` подряд. Новый
  jump раньше этого accept. В torch есть `10.0.0.1` и
  `192.168.80.160` на порту `5140`. Сообщение `doBackup` об успехе.
  Повторный torch 2026-12-01 без записи на устройство лежит в
  [`evidence/torch-5140-2026-12-01.md`](evidence/torch-5140-2026-12-01.md).
  Требует подтверждения: запись `/ip firewall nat`, torch и
  `doBackup` на anna.

## 2. Приёмка по снимку

- [x] 2.1 Снимок забрать `git pull` или `git merge` ветки
  `_autobranch`, не `git checkout` одного файла. Агент не правит
  `src/config/anna.safe.rsc`. Пока свежего снимка нет, приёмку не
  закрывать.
  Проверка: `git status` не показывает правку `*.safe.rsc` от
  агента. В пришедшем снимке критерии proposal про jump, порядок и
  списки интерфейсов выполнены.

## 3. Локальная проверка spec

- [x] 3.1 `git diff --check` по файлам изменения. Запустить
  `./tools/check-repository.sh`.
  Проверка: обе команды без замечаний к файлам
  `spec/changes/015-l2tp-syslog-dstnat/`.
