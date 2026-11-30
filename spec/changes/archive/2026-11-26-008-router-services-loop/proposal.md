# 008-router-services-loop: непрерывный loop-блок www

Статус: archived

## Зачем

В снимке `src/config/anna.safe.rsc` цепочка `chain-router-services-local`
разорвана. Сразу после `jump` из `input` стоит финальный `drop` input
(`#DROP UNKNOWN (INPUT)`), а accept tcp/80 и `return` дописаны после
этого drop. Путь пакета при этом уже верный: RouterOS идёт по `chain=`,
и чужой `drop` внутри custom-цепочки не исполняется. Разрыв блока всё
равно замечание по разделу «Непрерывные цепочки firewall mikroconf».

Имя цепочки меняется на `chain-router-services-loop`. Comment accept
приводится к фразе, которую назвали в диалоге. Другие цепочки не
трогаем.

Правило середины списка и разбора пути до и после уже есть в
`USER-RULES.md` и в шагах 4–5 `.cursor/agents/verifier.md`. Его вес
в верификаторе поднимается. Отдельного правила «приёмка снимком
прокси-репо и проверочными запросами» в верификаторе нет: так закрывали
007, но в инструкцию это не перенесено.

## Что меняется

- На anna, только три правила этой цепочки. `jump` остаётся
  `in-interface=lo`. Accept tcp/80 остаётся `in-interface=lo`,
  `protocol=tcp`, `dst-port=80`. Имя цепочки и `jump-target` —
  `chain-router-services-loop`. Имени `chain-router-services-local` не
  остаётся.
- Порядок в полном списке filter: блок стоит в середине, между цепочкой
  SSH и цепочкой Winbox. Сразу перед `jump` — `passthrough` forward
  comment `DUMMY3`. Дальше `jump`, accept, `return` подряд. Сразу после
  `return` — `passthrough` forward comment `DUMMY4`, затем jump Winbox.
  Финальный `drop` input остаётся в конце списка и к этому блоку не
  примыкает. Чужие цепочки не разрезаны. Перенос был `move`, не `add`
  без `place-before`.
- Comment accept — `Self-services over SNI via reverse-proxy`. Jump
  `Jump to router loop services`. Return
  `Return from chain-router-services-loop`.
- Запись на anna входит в шаги. После неё `doBackup` отдаёт снимок
  в прокси-репо. Агент сам `src/config/*.safe.rsc` не правит. Без записи
  снимок не меняется и критерий нечем закрыть.
- `.cursor/agents/verifier.md`: проверка порядка и пути становится
  замечанием выше остальных. Верификатор сам строит путь по полному
  списку снимка, включая перенос и переименование. Туда же постоянное
  правило приёмки: снимок прокси-репо и проверочные запросы из критериев.
  Запрет подключения снимается только для этих запросов.
- `.cursor/skills/sdd-verify/SKILL.md`: родительская команда сессию не
  открывает. В поручение subagent verifier входят проверочные запросы
  из критериев. Subagent их выполняет.
- Для этого изменения запросы такие: `https://webfig.anna.home` без
  учётных данных и `/tool fetch` с anna на `http://192.168.90.1/`
  (tcp/80, вход с `lo`). `doBackup` остаётся шагом apply, не верификатора.

## Вне рамок

- Comment других цепочек и шаблон `<service> clients to server` на accept
  этой цепочки.
- Матчеры и состав `chain-router-services-lan`, www-ssl, DHCP, NTP, SNMP,
  SMB, SSH, Winbox, telnet, RDP.
- Записи `/ip reverse-proxy`, сертификат, `available-from`.
- Новые accept, другие порты, постфикс ` (w/o guest)`.
- Правка текста `USER-RULES.md`. Раздел непрерывности уже требует середину
  списка и путь до и после. Раздел «Внешние операции mikroconf» не
  ослабляется: на подключении остаются ритуал и согласие.
- Ручная правка `src/config/*.safe.rsc`.
- Другие устройства, `006-container-http-doors`, push.

## Затрагиваемые capabilities

- `firewall-input-services` — см. [`specs/firewall-input-services/spec.md`](specs/firewall-input-services/spec.md).

Постоянное правило верификатора в capabilities не заводится. После
архивации оно остаётся в `.cursor/agents/verifier.md`.

## Критерии приёмки

- [x] В снимке прокси-репо блок непрерывен и стоит между SSH и Winbox:
  сразу перед `jump` — `passthrough` forward comment `DUMMY3`, затем
  `jump` `in-interface=lo` `jump-target=chain-router-services-loop`,
  accept tcp/80 `in-interface=lo`, `return`, сразу затем `passthrough`
  forward comment `DUMMY4` и jump Winbox. Между `jump` и телом нет
  чужого правила. Финальный `drop` input к блоку не примыкает. Имени
  `chain-router-services-local` нет. SSH, Winbox и
  `chain-router-services-lan` не разрезаны.
  Проверка: полный список filter в пришедшем снимке.
- [x] Comment трёх правил: `Jump to router loop services`,
  `Self-services over SNI via reverse-proxy`,
  `Return from chain-router-services-loop`.
  Проверка: те же правила в снимке.
- [x] Путь до и после назван в `design.md` и сходится со снимком.
  Tcp/80 с `lo` принимает accept этой цепочки. Прочий input с `lo`
  после `return` попадает на jump Winbox, а не сразу в финальный
  `drop` input. Input не с `lo` этот `jump` пропускает. Мостовой tcp/80
  по-прежнему доходит до `#DROP UNKNOWN (INPUT)`.
  Проверка: верификатор строит путь по полному списку, не по пересказу
  design.
- [x] Агент не менял `src/config/*.safe.rsc`. Снимок пришёл после
  `doBackup`.
  Проверка: `git status` и история `src/config`; правки агента в этом
  файле нет.
- [x] Verifier сам открыл `https://webfig.anna.home` без секретов.
  TLS дошёл до reverse-proxy, соединение не оборвано и не ушло
  в таймаут. Учётные данные не вводились.
  Проверка: отчёт verifier. Требует подтверждения на `/sdd-verify`.
- [x] Verifier сам выполнил с anna `/tool fetch` на `http://192.168.90.1/`
  одной SSH-сессией. Соединение до www установлено. Содержимое страницы
  не критерий.
  Проверка: отчёт verifier. Требует подтверждения на `/sdd-verify`.
- [x] В `.cursor/agents/verifier.md` разрыв блока и неназванный сдвиг пути
  выше остальных замечаний; перенос проверяется так же, как новая
  цепочка; приёмка записи на устройство — снимок прокси-репо плюс
  проверочные запросы из критериев, и эти запросы выполняет verifier.
  В `.cursor/skills/sdd-verify/SKILL.md` родитель сессию не открывает,
  а поручение verifier эти запросы содержит.
  Проверка: чтение обоих файлов.
- [x] `git diff --check` без замечаний.

## Открытые вопросы

- Нет.
