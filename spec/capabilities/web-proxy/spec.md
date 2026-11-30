# web-proxy

На anna веб-прокси выключен, висячие связи сняты. Chr этим снятием
не меняется.

## Requirements

### Requirement: На anna нет веб-прокси и его висячих связей

На anna `/ip proxy` выключен, access-правил нет, filter не принимает
и отдельно не режет tcp/8888. Сняты DNS-имена и объекты, которые
служили только этому прокси и не читаются другими правилами.

#### Scenario: Прокси выключен

- WHEN смотрят `/ip proxy` и `/ip proxy access` на anna
- THEN `enabled=no`
- AND список access пуст
- AND во filter нет правила с `dst-port=8888`

#### Scenario: Связи сняты

- WHEN смотрят DNS, address-list, адреса и интерфейсы anna
- THEN нет static `grafana`, `grafana.home`, `grafanasvc.home`,
  `influxdb`, `influxdb.home`, `influxdbsvc.home`
- AND нет forwarder `Blackhole`
- AND нет листов `alist-nat-grafana-server`, `alist-nat-grafana-service`,
  `alist-nat-influxdb-server`, `alist-nat-influxdb-service`
- AND нет адресов `172.16.0.16/30` и `172.16.0.17/30`
- AND нет моста `ip-mapping-br` и его членства в `list-trusted`
- AND в `alist-fw-local-subnets` и `alist-nat-local-subnets` нет
  `172.16.0.16/30`

#### Scenario: Чужие имена целы

- WHEN смотрят DNS anna после снятия
- THEN `minialx.home` и `nas.home` на месте
- AND запись bogon `172.16.0.0/12` на месте

### Requirement: Chr не меняется этим снятием

Снятие веб-прокси anna не трогает chr. Порт 8888 на chr остаётся
службой www. Четыре пустых листа grafana/influx на chr остаются.

#### Scenario: Chr вне шага

- WHEN изменение выполнено
- THEN filter и `/ip service www` на chr не менялись этим изменением
- AND листы `alist-nat-grafana-*` и `alist-nat-influxdb-*` на chr
  не удалялись
