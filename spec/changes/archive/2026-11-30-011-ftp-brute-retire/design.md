# 011-ftp-brute-retire: проектное решение

## Контекст

### Блок filter на anna

Три правила подряд с одним comment `drop ftp brute forcers`, без
custom-цепочки. Сразу перед блоком — второй forward comment `VPN`
(`dst-address-list=alist-fw-local-subnets`,
`src-address-list=alist-fw-vpn-subnets`). Сразу после — jump input
`Allow router services on the lan` → `chain-router-services-lan`.

Тело:

1. input drop TCP/21 при `src-address-list=alist-fw-ftp-block`;
2. output accept при `content="530 Login incorrect"` и
   `dst-limit=1/1m,9,dst-address/1m`;
3. output `add-dst-to-address-list` в `alist-fw-ftp-block` на 3h при
   том же content.

Шаблон MikroTik: ответ FTP `530` → IP клиента в список → следующие
попытки на :21 режутся на входе.

### Почему блок почти мёртвый

После `002-remove-common-ports` на input нет accept TCP/21. Новый
SYN на :21 не встречает раннего accept, проходит поздние правила
и падает в `#DROP UNKNOWN (INPUT)`. Демон FTP пакет не видит,
ответ `530` не уходит, output-правила список почти не наполняют.
Ранний drop по списку нужен только для уже забаненных адресов.

В `002` служба ftp на anna была enabled, follow-up — выключить при
ненадобности. В текущем снимке строки
`/ip service set ftp disabled=yes` нет. На chr служба уже
`disabled=yes`, тройка filter там остаётся — вне этого изменения.

### Что не путать с FTP-службой

- `policy=ftp` у scheduler/script — бит прав RouterOS.
- SFTP upload бэкапов на CHR через `$globalCallSftp` — другой канал.
- DNS `ftpserver.org` — учёт публичного IP, не `/ip service ftp`.

## Решение

1. Удалить три правила comment `drop ftp brute forcers`. Не выключать
   и не дописывать замену в конец filter.
2. Удалить все записи `alist-fw-ftp-block`.
3. Выключить службу: `/ip service set ftp disabled=yes`.
4. Соседей VPN forward и jump LAN не сдвигать. После снятия они
   остаются соседями разных chain; разрыва чужого тела нет.

### Путь трафика

- Новый TCP/21 на input. Раньше: если источник уже в
  `alist-fw-ftp-block` — ранний drop; иначе путь тот же до финального
  drop (своего accept нет). После снятия раннего drop нет; пакет
  по-прежнему доходит до `#DROP UNKNOWN (INPUT)`, пока нет другого
  accept :21. Служба выключена — даже при будущем accept демон не
  слушает.
- Output с content `530 Login incorrect`. Раньше мог попасть в accept
  с `dst-limit` и в add-dst. После снятия этих правил пакет output
  идёт дальше по своим цепочкам без записи в `alist-fw-ftp-block`.
- Пакет input, который раньше шёл мимо блока (не :21 и не из списка):
  после снятия следующий input-правило — тот же jump LAN. Сосед до
  блока и сосед после него те же, между ними нет FTP-тройки.

## Отвергнутые альтернативы

- Только снять filter, службу не трогать. Оставляет follow-up из `002`
  и слушающий демон без нужды.
- Только выключить ftp, тройку оставить. Мёртвые правила и пустой
  смысл списка остаются в середине filter.
- Снять ту же тройку на chr в том же изменении. Оператор ограничил
  объём anna; chr — отдельный хвост.
- Переносить что-либо в `chain-router-services-lan`. FTP не LAN-сервис
  зонтика; accept :21 в зонтике не нужен.

## Риски

- Если позже понадобится входящий FTP на anna — вернуть службу и
  явный accept (или LAN-правило), не этот brute-шаблон вслепую.
  Проверка: в снимке `ftp disabled=yes`, accept :21 нет.
- Приёмка без `doBackup` смотрит старый снимок. Шаг записи и шаг
  снимка разделены, оба с подтверждением.
