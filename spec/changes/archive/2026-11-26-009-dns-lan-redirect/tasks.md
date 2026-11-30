# 009-dns-lan-redirect: задачи

## 1. Accept в зонтике

- [x] 1.1 На anna вставить в `chain-router-services-lan` перед `return`
  три accept: UDP `dst-port=53`, TCP `dst-port=53`, UDP `dst-port=5353`.
  Без интерфейса и без address-list. Comment `DNS clients to server` и
  `mDNS clients to server`. Порядок добавления — от `return` назад,
  через `place-before`.
  Проверка: print тела, три правила перед `return`, блок не разрезан.
  Требует подтверждения: запись filter на anna.

## 2. Снятие amp

- [x] 2.1 Снять jump и все правила `chain-dns-amp-attack` на anna.
  Снять записи списков `alist-fw-dns-allow` и `alist-fw-dns-amp-ban`
  только по имени списка.
  Проверка: в filter нет этой цепочки и jump в неё. Оба списка на anna
  пусты. Адрес из другого списка на месте.
  Требует подтверждения: запись filter и address-list на anna. Делать
  после шага 1.1.

## 3. Redirect

- [x] 3.1 Удалить два выключенных redirect. Сразу после ALICE и до jump
  `masq-docker-chain` поставить непрерывный блок `chain-dns-redirect`:
  jump с `in-interface-list=list-router-input-services`, redirect
  UDP/53, redirect TCP/53, `return`. Без исключения адреса. Ставить
  `place-before`, не в конец nat.
  Проверка: полный список nat. ALICE выше jump. Выключенных redirect
  нет. `wan A` в jump не входит.
  Требует подтверждения: запись nat на anna. Делать после шага 1.1.

## 4. Снимок

- [x] 4.1 `doBackup`. Снимок приходит в прокси-репо. Агент файл
  `src/config/*.safe.rsc` не пишет.
  Проверка: `git status` по `src/config` без правки агента. В пришедшем
  снимке критерии proposal по filter, nat и спискам.
  Требует подтверждения: `doBackup` на anna.

## 5. Проверка

- [x] 5.1 Путь из `design.md` сходится с пришедшим снимком: сосед до
  бывшего jump amp, тело зонтика, блок redirect между ALICE и
  `masq-docker-chain`, loop-блок не сдвинут.
  Проверка: сверка design и полного списка filter и nat в снимке.
- [x] 5.2 `git diff --check` без замечаний.
  Проверка: команда по дереву изменения.
