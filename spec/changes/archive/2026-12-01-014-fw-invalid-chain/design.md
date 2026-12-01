# 014-fw-invalid-chain: проектное решение

## Контекст

Снимок anna от 2026-12-01, RouterOS 7.25.1. Первые два правила
`/ip firewall filter`:

- drop `chain=input`, `connection-state=invalid`,
  `in-interface-list=list-drop-invalid-connections`,
  `log-prefix="#DROP INVLD(input)"`;
- drop `chain=forward`, `connection-state=invalid`,
  `dst-address-list=!alist-fw-vpn-subnets`,
  `log-prefix="#DROP INVLD(forward)"`.

В `list-drop-invalid-connections` один член: `wan A`. Сразу после пары
стоит accept forward `connection-state=established,related`.

Дальше по forward, уже без проверки `connection-state`, лежат accept
discovery (UDP broadcast 5678) и два accept comment `VPN` по
`alist-fw-vpn-subnets`. Финальный drop forward —
`#DROP UNKNOWN (FWD)`.

Исключение VPN записано в capability `firewall-vpn`. Это изменение его
снимает, поэтому дельта `firewall-vpn` обязательна.

## Решение

Блок стоит в начале filter. Якорь вставки — accept forward
established/related. `add` без `place-before` ставит правило в конец
и этот порядок ломает. Старые два drop удаляются, а не выключаются.

Итоговый порядок:

1. jump `chain=input` `connection-state=invalid`
   `in-interface-list=list-drop-invalid-connections`
   `jump-target=chain-drop-invalid` comment `chain-drop-invalid`.
2. jump `chain=forward` с теми же `connection-state`,
   `in-interface-list` и `jump-target`, comment `chain-drop-invalid`.
3. drop `chain=chain-drop-invalid` `log=yes`
   `log-prefix="#DROP INVLD"` comment `chain-drop-invalid`.
4. return `chain=chain-drop-invalid` comment
   `Return from chain-drop-invalid`.
5. Прежний accept forward established/related.

> **Важно!** Два jump стоят подряд, тело начинается сразу после
> второго. Это согласованное исключение из правила «тело сразу после
> каждого jump»: входов два, тело одно. Между drop и return чужих
> правил нет. `return` последний.

Повторный `add` с тем же `place-before` встаёт непосредственно перед
якорем и разворачивает порядок. Проверять нужно итог, а не число
команд `add`.

Состав `list-drop-invalid-connections` не меняется.

### Путь трафика

До блока правил нет: это начало filter. После блока стоит accept
forward established/related. Пакет чужой chain правила блока
пропускает.

- Invalid input с `wan A`. Jump input совпадает, drop в теле,
  префикс `#DROP INVLD`. Раньше тот же пакет резал отдельный drop
  input с префиксом `#DROP INVLD(input)`.
- Invalid input не с `wan A`. Jump не совпадает. Раннего drop нет,
  как и раньше: старое правило input тоже смотрело только этот список.
- Invalid forward с `wan A`, в том числе с назначением из
  `alist-fw-vpn-subnets`. Jump forward совпадает, drop в теле.
  Раньше назначение из VPN-списка ранний drop не брал, и пакет мог
  дойти до accept `VPN`, если источник лежал в
  `alist-fw-local-subnets` или в `alist-fw-vpn-subnets`. До финального
  drop такой пакет не доходил. Новый drop как раз для этого случая.
- Invalid forward не с `wan A` и с назначением, которое берут accept
  `VPN`. Jump не совпадает. Оба accept `VPN` стоят ниже и по-прежнему
  без `connection-state`, поэтому забирают пакет, как забирали при
  старом исключении.
- Invalid forward не с `wan A`, UDP broadcast 5678. Jump не совпадает.
  Accept discovery стоит ниже и забирает пакет. Раньше ранний drop
  forward стоял выше discovery и резал этот invalid: назначение
  broadcast в `alist-fw-vpn-subnets` не входит.
- Прочий invalid forward не с `wan A`. Jump не совпадает, accept
  established/related и `Accept New Connections` требуют другой
  `connection-state`. Пакет доходит до `#DROP UNKNOWN (FWD)`.
  Раньше его резал ранний drop с префиксом `#DROP INVLD(forward)`.

## Отвергнутые альтернативы

- Оставить два отдельных drop. Список короче, общего префикса и одной
  цепочки нет. Оператор выбрал цепочку.
- Один drop на весь invalid input и forward, без списка интерфейсов.
  Срезает invalid с LAN до accept `VPN` и discovery и расширяет input
  дальше `wan A`.
- Сохранить на forward исключение `!alist-fw-vpn-subnets`. Оператор
  его снял.
- Добавить в `list-drop-invalid-connections` все интерфейсы. Оператор
  оставил в списке только `wan A`.
- Две отдельные цепочки, по одной на input и forward. Drop и префикс
  снова двоятся.
- Выключить старые правила вместо удаления. Выключенное остаётся
  в списке.

## Риски

- Invalid forward с LAN больше не пишется как `#DROP INVLD`. Его либо
  забирает discovery или accept `VPN`, либо финальный drop
  `#DROP UNKNOWN (FWD)`. Это согласованный путь, его сверяют по порядку
  правил в снимке, не по счётчикам.
- Invalid с `wan A` в адрес VPN-подсети теперь режется рано, даже если
  источник подделан под локальный или VPN-список. До финального drop
  он и раньше не доходил.
- Ошибка `place-before` уносит блок в конец filter. Приёмка смотрит
  полный список: блок первый, сразу за `return` стоит established
  forward.
