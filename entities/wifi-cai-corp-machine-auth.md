---
title: Машинная авторизация Wi-Fi CAI Corp (EAP-TLS, ноябрь 2026)
created: 2026-12-16
updated: 2026-12-16
type: entity
tags: [wifi, 802.1x, nps, radius, pki, certificate, gpo, eap-tls, mikrotik]
sources: [сессия Hermes 20261119_100954_7d3f62]
confidence: high
---

# Машинная авторизация доменных ПК в Wi-Fi `CAI Corp`

Настройка 19–20.11.2026: доменный ПК подключается к `CAI Corp` **до входа пользователя**, по сертификату
компьютера (EAP-TLS), без запроса логина и **без назначения VLAN**. Профиль раздаётся групповой политикой.

Участники: `asb-nps` 192.168.40.36 (NPS/IAS, WinServer 2022) → CHR.CAPsMAN 192.168.100.250 → DHCP 192.168.30.0/24;
PKI — [[entities/pki-ca-ibm-org]] (`Root-CA` / `Issue-CA` на 192.168.2.32); DC — [[entities/server-asb-dc2]].

## Цепочка аутентификации

```
ПК (профиль из GPO, authMode=machine, сертификат CAI-Computer)
  → AP/CAPsMAN (CHR.CAPsMAN, 192.168.100.250)
  → NPS asb-nps:192.168.40.36  →  политика `tm-Wi-Fi Machine EAP-TLS` (EAP-TLS, БЕЗ VSA)
  → Access-Accept без Tunnel-атрибутов  →  ПК остаётся в штатном VLAN 30, адрес по DHCP
```

Идентичность в журнале NPS — `host/<pc>.ca-ibm.org`, тип EAP — `Microsoft: смарт-карта или иной сертификат`.

## NPS: что настроено

| Политика | Состояние | Что делает |
|---|---|---|
| `tm-Wi-Fi Machine EAP-TLS` | Enabled, order 7 | машинные запросы: EAP-TLS (`0x0d`), `Tunnel-*` атрибутов **нет** → без VLAN |
| `gr-wpa-enterprise-vlan111…114,116,117` | Enabled, order 2–6 | пользовательские PEAP + EAP-MSCHAPv2 (телефоны, старые профили) — не тронуты |
| `CAI\Компьютеры дома` (черновик) | **Disabled**, order 9 | создавалась с условием `MACHINENTGROUPS` (S-1-5-21-…-515) — не срабатывает, оставлена как черновик |

Политика `tm-Wi-Fi Machine EAP-TLS` — это бывшая `WiFi-Certificate-Auth` (order 8), которую переименовали
и почистили: снят MikroTik-VSA `0200003A8C1A0600000001` (раньше отдавала VLAN 117/1), оставлен EAP-TLS.

## PKI: шаблон `CAI-Computer` и перевыпуск

| Параметр | Было | Стало |
|---|---|---|
| `msPKI-Certificate-Name-Flag` | `0x08000000` (только SAN, Subject пустой) | **`0x18000000`** = `SUBJECT_REQUIRE_DNS_AS_CN` + `ALT_REQUIRE_DNS` (как в эталонном шаблоне Machine) |

Пустой Subject мешал NPS сопоставить сертификат с учётной компьютера. Версию шаблона в этом домене сдвинуть
нельзя (`msPKI-Template-Minor-Version` отсутствует в схеме), поэтому перевыпуск — через
`certsrv.msc` → шаблон → **Reenroll All Certificate Holders** либо отзывом старых как Superseded.

Итог по базе Issue-CA: отозвано **250** старых сертификатов без CN; действующих **88 — все с правильным CN**;
срок новых — до мая 2027, EKU clientAuth+serverAuth, выдаёт `Issue-CA` (`7ED60786…`).

## Доверие: причина отказа 295 и её лечение

Машинные запросы падали в EAP с `reason 295` («цепочка обработана, но сертификат ЦС не доверенный»),
хотя цепочка `ПК → Issue-CA → Root-CA` строилась полностью.

Корень зла: **хранилище Enterprise Trust на NPS пустое (0 записей)** и `CN=NTAuthCertificates` в AD не
содержал корпоративных ЦС. `certutil -verifystore -enterprise NTAuth` валил все ЦС с `CERT_E_UNTRUSTEDCA`.

Лечение (сделано):

1. `Root-CA` (`875CFF5D…`) опубликован в `CN=Certification Authorities,CN=Public Key Services,…` (Enterprise Trust).
2. `Root-CA` + `Issue-CA` (`7ED60786…`) записаны в `cACertificate` объекта `CN=NTAuthCertificates`.
   Публиковали **напрямую через LDAP** (`System.DirectoryServices.DirectoryEntry`): `certutil -dspublish`
   из WinRM-сессии не может биндиться в LDAP.
3. `gpupdate /force` на NPS + перезапуск службы **IAS** — без переустановки роли.
4. В методе EAP-TLS политики отмечен доверенный корневой ЦС (`Root-CA`) и серверный сертификат
   `asb-nps.ca-ibm.org` (`D22BB998…`). Это **правится только в GUI**: в `msEAPConfiguration` список корней —
   недокументированный блоб, наугад вписывать хеш на боевом пути нельзя.

## Клиенты: профиль через GPO

| Что | Значение |
|---|---|
| GPO | `tm - Wi-Fi CAI Corp` (политика беспроводной сети **для Vista и новее**, иначе фильтр `.inf` от XP-политики) |
| Привязка | `OU=PC,OU=TM,DC=ca-ibm,DC=org` — 203 ПК, прямых GPO в OU не было; раскатку владелец делает сам |
| Профиль (резерв) | `\\ca-ibm.org\NETLOGON\wifi\CAI-Corp-EAP-TLS.xml` |
| Параметры | SSID `CAI Corp`, WPA2-Enterprise, AES, 802.1X, EAP-TLS, `authMode=machine`, доверенный корень `Root-CA`/`Issue-CA` |
| Проверка на ПК | `netsh wlan show profiles name="CAI Corp"` → «Параметры заданы групповой политикой»; `netsh wlan show interfaces` → `EAP type: … Smart Card or other certificate`, `auth credential: Machine credential` |

Проверено: на `00193-sb2` (192.168.30.138) GPO применился, профиль лёг политикой (`Applied: Group Policy Profile`),
учётные данные — машинные. До применения политики машина сидела в VLAN 117 под учёткой пользователя.

## Грабли (проверено на живом трафике)

- **Групповое условие для машинной сессии не работает.** Ни `MACHINENTGROUPS` («Компьютерные группы»),
  ни `USERNTGROUPS` («Группы Windows») не совпадают: CAPsMAN передаёт identity `host/<pc>.ca-ibm.org`,
  а SID компьютера NPS получает только после handshake, когда политика уже выбрана. Порядок политик
  (проверено на order 1 и order 9) не помогает. Ограничение по факту даёт **сам сертификат**: доступ
  получает только ПК с валидным сертификатом от корпоративного ЦС.
- **PEAP + MSCHAPv2 как машинная авторизация — тупик для будущего.** KB5127648 (окт. 2026) переводит
  `BlockNtlmv1SSO` в Enforce, и SSO/машинный PEAP-MSCHAPv2 ломается целиком (`0x80070285`). Отсюда выбор EAP-TLS.
- **Windows 11 не даёт «Использовать мою учётную запись Windows»** на экране входа — чекбокс убран
  с августа 2024 (CVE-2024-38143). До входа остаются только машинная авторизация или `singleSignOn/preLogon`
  в профиле.
- **VLAN на машинной сессии не назначать** — решение владельца; ПК получает адрес в штатной сети до входа.
- **Startup-скрипты по `gpupdate` не запускаются** (by design) — скриптовый вариант раскатки профиля
  отброшен в пользу нативной политики беспроводной сети.
- **`certutil -revoke` / `certutil -view`**: парсинг `-view` цепляет блок-схему колонок и даёт «лишнюю»
  запись без серийника — считать отозванные по `Request.Disposition`.

## Состояние после 15.12.2026 (Babuk)

Старый `asb-nps` зашифрован: `ias.xml` утрачен, конфиг восстанавливали из `Security.evtx` — там же видно
**476 успешных авторизаций** по `tm-Wi-Fi Machine EAP-TLS`. Подробности — [[entities/asb-nps-vosstanovlenie-2026-12-15]].

Роль NPS поднимали на [[entities/server-asb-dc2]] (`192.168.40.2`) — там только PEAP-политики,
машинная EAP-TLS **не воссоздана** (нет группы `tm-*`, не решён вопрос VLAN для ПК):
[[entities/nps-asb-dc2-vosstanovlenie-2026-12-15]].

⚠️ По записи [[log]] от 16.12 на `192.168.40.36` в NPS снова есть машинная политика, но называется
`PC — EAP-TLS` и висит на условии **Domain Computers, seq 1** — то есть ровно та конструкция, которая в ноябре
доказанно не совпадает с `host/`-идентичностью. При возврате к схеме проверять живым клиентом:
`6272 GRANTED` + `pol=tm-Wi-Fi Machine EAP-TLS` + IP из 192.168.30.0/24 (не 117).

## Связанные страницы

- [[entities/pki-ca-ibm-org]] — Root-CA / Issue-CA, шаблоны, OCSP
- [[entities/asb-nps-vosstanovlenie-2026-12-15]] — что уцелело от NPS (журнал, политики, 476 выдач)
- [[entities/nps-asb-dc2-vosstanovlenie-2026-12-15]] — NPS на DC2: PEAP-политики, машинная не воссоздана
- [[entities/server-asb-dc2]] — контроллер домена, NPS, AD
- [[entities/192-168-30-9-gc1]] — второй DC, резервный NPS (IAS на gc1)
- [[log]] — хронология работ
