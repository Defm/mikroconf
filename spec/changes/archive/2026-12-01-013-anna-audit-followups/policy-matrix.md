# Матрица policy: scheduler anna (013)

Источник: снимок `src/config/anna.safe.rsc`, тела — `src/scripts/<name>.rsc.txt`.

**Текущий policy у всех scheduler ниже (одинаковый):**
`ftp,reboot,read,write,policy,test,password,sniff,sensitive,romon`
(далее «FULL»).

Эффективные права при `/system script run` — пересечение policy
scheduler и script. Почти все скрипты вызывают `$globalNoteMe` /
`$globalTgMessage` → `$globalSecret get` (ppp secret) и часто
`/tool fetch` (Telegram). Поэтому **sensitive** (и обычно read/write)
нужны даже «простым» job; без натурной проверки сужение до узкого
набора не помечаем как доказанное.

| Scheduler | Семьи команд (канон) | Предложенный минимум (гипотеза) | Статус для 3.3 |
|---|---|---|---|
| doCloudBackup | cloud backup upload; secrets | read,write,sensitive,password,ftp? | не доказано |
| doFreshDNSAddressLists | fetch, file, dns static, address-list | read,write,sensitive,ftp | не доказано |
| doUpdateExternalDNS | DNS/external IP, RPC/ssh-exec helpers | read,write,sensitive,password,ftp,test | не доказано |
| doUpdateStaticDNSviaDHCP | dhcp leases → dns static | read,write | не доказано |
| doRandomGen | password rotate, email/telegram | read,write,password,sensitive,ftp | не доказано |
| doBackup | file, export show-sensitive, sftp, secrets | read,write,sensitive,password,ftp | не доказано |
| doHeatFlag | system health, beep; Tg on fail | read,write,sensitive | не доказано |
| doCollectSpeedStats | bandwidth/stats; secrets? | read,write,test,sensitive | не доказано |
| doCheckPingRate | ping/rate; Tg | read,write,test,sensitive | не доказано |
| doLEDoff / doLEDon | `/system leds`; Tg on fail | read,write,sensitive | не доказано |
| doCreateTrafficAccountingQueues | queue simple from DHCP | read,write,sensitive | не доказано |
| doIPSECPunch | ipsec policy, l2tp, ppp | read,write | не доказано |
| doCoolConsole | console/login banner | read,write | не доказано |
| doFlushLogs | logging action clear memory | read,write,sensitive (Tg fail) | не доказано |
| doStartupScript | orchestrates many scripts; reboot path | FULL | не доказано |

**Кандидаты на будущее (лаб/CHR):** у LED/Heat/Flush/CoolConsole снять со
scheduler `sniff`, `romon`, `policy`, `reboot`, если пересечение с script
после прогона без permission denied это подтвердит.

**В этом change (шаг 3.3):** строк со статусом «доказано» **нет** —
policy на anna **не сужаем**.
