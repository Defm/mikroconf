# firewall-smb: дельта

## MODIFIED Requirements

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
