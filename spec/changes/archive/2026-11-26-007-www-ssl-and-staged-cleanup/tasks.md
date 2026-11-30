# 007-www-ssl-and-staged-cleanup: задачи

## 1. Зонтик сервисов

- [x] 1.1 В `chain-router-services-lan` снять `in-interface-list` у DHCP
  и NTP, заменить SNMP `port=161` на `dst-port=161` и поставить ему
  `in-interface=!guest-infrastructure-br`. У tcp/443 и tcp/445 тот же
  матчер без адреса источника. Сужение SNMP до main не делать.
  Добавить accept tcp/4443 с тем же матчером перед `return` через
  `place-before`. Привести comment accept к шаблону из proposal.
  Снять `alist-fw-smb-allow`, если ссылок не осталось.
  Проверка: полный print блока. Jump, тело и return подряд. Правило
  4443 не после финального drop. SSH, Winbox, VPN, FTP и ICMP не
  разрезаны.
  Требует подтверждения: запись на anna.

## 2. Telnet и RDP

- [x] 2.1 Снять jump, тело и списки `chain-telnet-staged-control`, а
  также drop `alist-fw-telnet-ban` на input и forward. Политики групп
  пользователей не менять.
  Проверка: print filter и address-list без этих имён. Соседние
  manual-block и port-scanner остаются подряд.
  Требует подтверждения: запись на anna.
- [x] 2.2 Снять jump, тело и списки `chain-rdp-staged-control`, включая
  `alist-fw-rdp-allow`.
  Проверка: print filter и address-list без этих имён. VPN перед блоком
  и FTP после него не смешаны.
  Требует подтверждения: запись на anna.

## 3. Приёмка по снимку

- [x] 3.1 После записи шагов 1.1, 2.1 и 2.2 запустить `doBackup` и
  сверить пришедший снимок прокси-репо с design: путь до и после для
  4443, SMB, SNMP, telnet и RDP. Без этой записи снимок нечего
  принимать. Агент не правит `src/config/*.safe.rsc`.
  Проверка: `git diff --check`. `git status` по `src/config` не
  показывает правку `*.safe.rsc` от агента. Снимок содержит блок из
  шага 1.1 и не содержит цепочек из шага 2.
  Требует подтверждения: `doBackup` на anna и чтение пришедшего снимка.
