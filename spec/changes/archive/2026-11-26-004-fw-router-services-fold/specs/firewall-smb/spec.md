# firewall-smb: дельта

## ADDED Requirements

### Requirement: Input SMB только TCP 445 в chain-router-services-lan

На anna входящий доступ к `/ip smb` принимается только accept внутри
`chain-router-services-lan`: TCP 445, источник из `alist-fw-smb-allow`.
Цепочки `chain-smb-control` нет. Accept на NetBIOS 137–139 в input
отсутствуют.

#### Scenario: Accept 445 в зонтике

- WHEN пакет уже в `chain-router-services-lan`, протокол `tcp`,
  `dst-port=445` и источник в `alist-fw-smb-allow`
- THEN правило делает `accept`
- AND comment в духе `clients to smb`

#### Scenario: Нет отдельной SMB-цепочки

- WHEN проверяют filter на anna
- THEN нет правил с `chain=chain-smb-control`
- AND нет jump с `jump-target=chain-smb-control`

#### Scenario: Нет NetBIOS allow в input

- WHEN смотрят filter input на anna
- THEN нет `action=accept` с `dst-port` 137–139 для SMB allow-list
- AND new к 137–139 без другого accept уходит к финальному input drop

## MODIFIED Requirements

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

## REMOVED Requirements

### Requirement: Input SMB только TCP 445 через chain-smb-control

Причина: accept TCP 445 переехал в `chain-router-services-lan`.
Ограничение источника `alist-fw-smb-allow` и запрет NetBIOS 137–139
сохранены новым требованием.
