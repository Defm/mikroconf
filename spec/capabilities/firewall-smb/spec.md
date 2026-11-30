# firewall-smb

Политика SMB filter на anna: input только TCP 445 внутри
`chain-router-services-lan`, без NetBIOS allow и без forward
`chain-smb-staged-control`.

## Requirements

### Requirement: Input SMB только TCP 445 в chain-router-services-lan

На anna входящий доступ к `/ip smb` принимается только accept внутри
`chain-router-services-lan`: TCP 445,
`in-interface=!guest-infrastructure-br`. Адреса источника нет. Списка
`alist-fw-smb-allow` нет. Цепочки `chain-smb-control` нет. Accept на
NetBIOS 137–139 в input отсутствуют. Comment —
`smb clients to server (w/o guest)`.

#### Scenario: Accept 445 в зонтике

- WHEN пакет уже в `chain-router-services-lan`, протокол `tcp`,
  `dst-port=445` и вход не `guest-infrastructure-br`
- THEN правило делает `accept`
- AND comment равен `smb clients to server (w/o guest)`

#### Scenario: Нет отдельной SMB-цепочки

- WHEN проверяют filter на anna
- THEN нет правил с `chain=chain-smb-control`
- AND нет jump с `jump-target=chain-smb-control`

#### Scenario: Нет NetBIOS allow в input

- WHEN смотрят filter input на anna
- THEN нет `action=accept` с `dst-port` 137–139 для SMB
- AND new к 137–139 без другого accept уходит к финальному input drop

#### Scenario: Список адресов снят

- WHEN смотрят address-list на anna
- THEN списка `alist-fw-smb-allow` нет

### Requirement: Имена control vs staged-control

Новые custom-цепочки filter на anna для простой политики получают
постфикс `*-control`. Для ступенчатых проверок — `*-staged-control`.
Сервис, чей accept лежит в `chain-router-services-lan`, отдельную
цепочку `*-control` не получает.

#### Scenario: SMB без своей цепочки

- WHEN на anna есть accept `/ip smb`
- THEN он стоит в `chain-router-services-lan`
- AND имя `chain-smb-control` не используется
- AND имя `chain-smb-staged-control` не используется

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
