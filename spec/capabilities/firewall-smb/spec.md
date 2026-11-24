# firewall-smb

Политика SMB filter на `anna`: input только TCP **445** через
`chain-smb-control`; без NetBIOS allow и без forward
`chain-smb-staged-control`.

## Requirements

### Requirement: Input SMB только TCP 445 через chain-smb-control

На `anna` входящий доступ к `/ip smb` принимается только через jump-цепочку
`chain-smb-control` (простая схема, постфикс `*-control`): TCP **445**,
источник из `alist-fw-smb-allow`. Accept на NetBIOS 137–139 в input
отсутствуют.

#### Scenario: Jump и accept 445

- WHEN пакет `input` `tcp` с `dst-port=445` и `src-address-list=alist-fw-smb-allow`
- THEN срабатывает jump в `chain-smb-control`
- AND правило цепочки делает `accept`
- AND comment accept в духе `clients to smb`, не `Accept SMB server`

#### Scenario: Нет NetBIOS allow в input

- WHEN смотрят filter input на anna
- THEN нет `action=accept` с `dst-port` 137–139 для SMB allow-list
- AND new к 137–139 без другого accept уходит к финальному input drop

#### Scenario: Непрерывный блок chain-smb-control

- WHEN смотрят полный `/ip firewall filter print`
- THEN правила `chain=chain-smb-control` идут подряд: после jump из input —
  тело — return, без вкрапления чужой цепочки

### Requirement: Имена control vs staged-control

Новые custom-цепочки filter на anna для простой политики получают постфикс
`*-control`; для ступенчатых проверок — `*-staged-control`.

#### Scenario: Имя SMB input-цепочки

- WHEN на anna есть input jump-цепочка для `/ip smb`
- THEN её имя — `chain-smb-control`, не `chain-smb` и не
  `chain-smb-staged-control`

### Requirement: Нет chain-smb-staged-control на anna

На `anna` во filter firewall нет цепочки `chain-smb-staged-control` и jump
в неё из `forward`.

#### Scenario: Forward staged отсутствует

- WHEN проверяют filter на anna
- THEN правила с `chain=chain-smb-staged-control` отсутствуют
- AND jump с `jump-target=chain-smb-staged-control` отсутствует

### Requirement: Traffic-destiny при смене SMB-правил

Любое remove или modify SMB-правил filter сопровождается явной картой:
какой трафик матчил раньше и какое правило/цепочка/final-drop принимает
его после изменения.

#### Scenario: Destiny задокументирован

- WHEN выполняют шаг remove/modify SMB в tasks
- THEN в design или в результате шага есть строка destiny для этого шага
