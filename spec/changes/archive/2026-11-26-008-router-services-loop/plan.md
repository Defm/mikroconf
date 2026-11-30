---
name: Loop chain rename
overview: "SDD 008 verified: chain-router-services-loop стоит между SSH и Winbox, comment accept в обычном регистре. Приёмка снимком прокси-репо и проверочными запросами верификатора."
todos:
  - id: verifier-agent
    content: 1.1 Усилить проверку цепочек и добавить приёмку снимком и проверочными запросами в verifier.md
    status: completed
  - id: verifier-skill
    content: 1.2 Поручить эти запросы subagent verifier; родительскую сессию не открывать
    status: completed
  - id: anna-rules
    content: 2.1 На anna собрать chain-router-services-loop перед финальным drop input
    status: completed
  - id: dobackup
    content: 2.2 doBackup, снимок приходит через прокси-репо
    status: completed
isProject: false
---

# 008-router-services-loop

Статус `verified`. Запись на anna входит в шаги 2.1 и 2.2. Критерии WebFig и `/tool fetch` закрывает verifier на `/sdd-verify`, не apply. Агент сам не правит `src/config/*.safe.rsc`. Файлы черновика лежат в `spec/changes/008-router-services-loop/`.

## Зачем

В снимке `anna.safe.rsc` между `jump` в `chain-router-services-local` и телом стоит финальный `drop` input. Путь пакета уже верный, разрыв блока запрещён. Цепочку переименовываем в `chain-router-services-loop` и ставим тело сразу после `jump`.

Правило середины и пути до/после уже есть. В верификаторе его вес поднимается, и туда добавляется приёмка снимком прокси-репо плюс проверочные запросы, которые выполняет сам verifier.

## Что меняется

- Только три правила на anna: `jump` `in-interface=lo`, accept tcp/80 `in-interface=lo`, `return`. Имя `chain-router-services-loop`. Старого имени не остаётся.
- Порядок после правки оператора: блок в середине, между SSH и Winbox. Перед `jump` — `DUMMY3`, затем `jump`, accept, `return`, затем `DUMMY4` и jump Winbox. Финальный drop input к блоку не примыкает.
- Comment: `Jump to router loop services`, `Self-services over SNI via reverse-proxy`, `Return from chain-router-services-loop`.
- После записи `doBackup`. Снимок приходит через прокси-репо.
- `.cursor/agents/verifier.md`: путь строится по полному списку снимка, перенос проверяется как новая цепочка, разрыв блока выше остальных замечаний. Приёмка записи на устройство — снимок и проверочные запросы из критериев. Подключение разрешено только для этих запросов.
- `.cursor/skills/sdd-verify/SKILL.md`: родитель сессию не открывает. Запросы выполняет subagent verifier. Для 008 это `https://webfig.anna.home` без секретов и одна SSH-сессия `/tool fetch` на `http://192.168.90.1/`.

Путь: tcp/80 с `lo` принимает accept. Прочий `lo` после return идёт на jump Winbox, не сразу в финальный drop. Input не с `lo` этот jump пропускает.

## Вне рамок

- Другие цепочки, их comment и матчеры. Шаблон `<service> clients to server` на этот accept.
- Reverse-proxy, сертификат, `available-from`, новые порты, постфикс `(w/o guest)`.
- Правка `USER-RULES.md` и ослабление раздела про внешние операции.
- Ручная правка `*.safe.rsc`, другие устройства, push.

## Критерии приёмки

- Блок в пришедшем снимке непрерывен между DUMMY3 и DUMMY4, старого имени нет, comment трёх правил совпадают, включая регистр accept.
- Путь в `design.md` сходится со снимком: сосед перед `jump` тот же, drop input не получил и не потерял tcp/80 с `lo`, SSH, Winbox и LAN-зонтик не разрезаны.
- Агент не правил `src/config/*.safe.rsc`.
- Verifier открыл WebFig без секретов, TLS дошёл до reverse-proxy.
- Verifier одной SSH-сессией сделал fetch на `http://192.168.90.1/`, соединение до www установлено.
- Оба файла верификатора содержат новое правило. `git diff --check` чистый.
