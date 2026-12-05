---
title: ASB-1XS — HPE ProLiant DL380 Gen9 (192.168.40.107)
created: 2026-11-23
updated: 2026-11-24
type: entity
tags: [server, hardware, hpe, ilo, inventory, 40-net]
sources: [ilo-redfish-api, ilo-iml]
confidence: high
---

# ASB-1XS — HPE ProLiant DL380 Gen9 (iLO 192.168.40.107)

Новый сервер на площадке ASB, инвентаризация снята через iLO 4 (Redfish `/redfish/v1`, XML `/xmldata?item=All`,
журнал IML). На момент съёмки (23.11.2026) машина **выключена**, ОС не развёрнута (в BIOS `ServerName`
осталось `MININT-9BGQPLN` от установки Windows), Smart Array не сконфигурирован. Связанные узлы:
[[entities/server-asb-0cj]] (виртуализация), [[entities/server-asb-dc2]] (домен ca-ibm.org).

## Платформа

| Параметр | Значение |
|---|---|
| Модель | HPE ProLiant DL380 Gen9, 2U rack |
| Product / SKU | 823843-B21 |
| Серийный номер | CZ360821XS |
| UUID (System) | 38333238-3334-5A43-3336-303832315853 |
| Состояние | Power **Off**, Health OK (`Status.State = Disabled`) |
| Потребление / ёмкость | 0 Вт из 2800 Вт (замер при выключенном) |
| Блоки питания | 2 слота, модель 720620-B21 (Flex Slot); iLO показывает оба как **Absent / Health Warning**, 0 В на входе |
| iLO серийник / UUID | ILOCZ360821XS / 7ceeb08c-5717-5303-b5c6-7db4833a197e |

## Процессоры и память

| Параметр | Значение |
|---|---|
| CPU | 2× Intel Xeon E5-2643 v4 (6 ядер / 12 потоков, 3.4 ГГц, турбо до 3.7, TDP 135 Вт) |
| Hyper-Threading | **Enabled** (24 потока, `nproc = 24`) |
| RAM | **128 GiB**: 4× 32 GB DDR4-2400 2Rx4 (сняты с asb-07d), слоты P1/P2 DIMM 9 и 12; все четыре — не HPE SmartMemory |
| Прочее | AMP (Advanced Memory Protection) — `None`, режим не настроен |

Проблемы из POST 04.11.2026:
- `228-DIMM Configuration Error` — Processor 1 **и** Processor 2, Channel 2, DIMM 8: канал заполнен не по порядку
  (DIMM 8 пуст, а DIMM 9 занят). Модули стоят в девятых слотах, из-за чего теряется 4-канальная производительность.
- `Processor 1/2, DIMM 9 could not be authenticated as genuine HPE Memory` — модули не опознаны как HPE SmartMemory
  (неоригинальные либо с битым SPD), расширенные функции SmartMemory отключены.

## Сеть

| Интерфейс | MAC | Примечание |
|---|---|---|
| HP Ethernet 1Gb 4-port 331i (embedded LOM) | 14:02:ec:3d:ac:9c … 9f | 4 порта 1 GbE, `EmbNicEnable = Enabled` |
| HP InfiniBand FDR/Ethernet 40Gb 2-port 544+FLR-QSFP | 48:0f:cf:f2:2a:e1, …e2 | FlexLOM 40 Гбит/с (IB FDR или 40GbE), прошивка не проверялась |
| iLO 4 dedicated, порт 1 | 14:02:ec:39:40:0c | 192.168.40.107/24, static |
| iLO 4, порт 2 | 14:02:ec:39:40:0d | Disabled |

iLO: GW 192.168.40.254, DNS 192.168.40.28 / 40.66.162.225 / 40.66.162.223, домен `ca-ibm.org`, DDNS выключен.
**Записи `asb-1xs` / `asb-1xs.ca-ibm.org` в зоне ca-ibm.org нет** (NXDOMAIN с 192.168.40.2) — резолва нет ни у iLO-имени, ни у будущего хоста.

## iLO 4

| Параметр | Значение |
|---|---|
| Версия | **iLO 4 v2.82** — прошит 23.11.2026 (было 2.80; пакет CP053894, `ilo4_282.bin`) |
| Лицензия | iLO Advanced, Perpetual (ключ в iLO, здесь не приводится) |
| Имя | `ILO-ASB-1XS` / `ILO-ASB-1XS.ca-ibm.org` (с 23.11.2026; подчёркивание iLO 4 отвергает) |
| Сервисы | HTTP 80, HTTPS 443, SSH 22, SNMP 161 (trap 162), Virtual Media 17988, Remote Console 17990 |
| Отключено | IPMI 623, Remote Syslog, AlertMail (SMTP не задан) |
| XML API | `XMLResponseEnabled = true`, AES/3DES — Enforce |
| Время | NTP `192.168.40.2` + `192.168.30.9`, TZ Asia/Ashgabat (+05), `PropagateTimeToHost = Yes` (с 23.11.2026) |

Часы iLO были сброшены в epoch — после настройки NTP время корректно; сам сброс — признак умершей
батареи CMOS/RTC на системной плате (iLO берёт время у хоста).

## Накопители

- Контроллер: **HP Smart Array P840** в PCIe-слоте 3 (определён 23.11.2026 через System Utilities → System Configuration;
  iLO 4 модель не отдаёт, видно только как «Slot 3 Drive Array»).
- Диски: **2× 1 TB SATA SSD** — Port 2I, Box 4, Bay 1 и Bay 2 (оба были Unassigned).
- **23.11.2026 создан Logical Drive 1 = RAID 1**, 953.84 GiB (1024.18 GB), 100 % ёмкости массива,
  «HP SSD Smart Path is enabled». Создано через SSA (iLO Remote Console → F9 → System Configuration →
  Slot 3: Smart Array P840 → Launch HPSSA).
- До этого: `1785-Slot 3 Drive Array Not Configured` на каждом POST (01.04.2025, 04.11.2026, 23.11.2026 10:21 и 11:00);
  один раз было `No Drives Detected` — тогда диски ещё не были установлены.
- `Smart Storage Battery pre-failure` (апрель 2020) — батарея кэша контроллера; сейчас в POST пункт
  «Smart Storage Battery» отображается, состояние требует отдельной проверки (SmartCache для SSD не критичен).

## BIOS

| Параметр | Значение |
|---|---|
| Версия | **P89 v3.40 от 29.08.2024** — прошит 24.11.2026 из Linux (было 2.30 от 13.09.2016) |
| Режим загрузки | **UEFI** (с 24.11.2026, при установке PVE) |
| Secure Boot | Disabled, TPM 1.2 присутствует и выключен |
| Питание | Power Regulator = Static High Performance, Power Profile = Custom, Thermal = Optimal Cooling |
| Автозапуск | `AutoPowerOn = RestoreLastState`, `PostF1Prompt = Delayed20Sec` |
| Часовой пояс BIOS | Utc0 (для площадки нужно UTC+5) |
| Прочее | Intelligent Provisioning включён, Boot order NIC 1–5 = NetworkBoot, `ServerName = MININT-9BGQPLN`, `ServerPrimaryOs` пуст |

## Журнал IML (225 записей с 2018 г., ключевое)

- 17.11.2018 — `PCI Bus Error, Slot 3` + `1719` сбой контроллера массива (lock up 0x13).
- 14.01.2020 — `Drive Array Controller Failure (Slot 3)`; 05–06.04.2020 — pre-failure батареи кэша,
  `1793` потеря данных в write-back кэше, `1797` кэширование отключено.
- 15.06.2022 — повторный `PCI Bus Error, Slot 3` (тот же слот с контроллером).
- 2023 — серия прошивок BIOS/ILO (2.61 → 2.70 → 2.82 → 2.80).
- 01.04.2025 — массив не сконфигурирован, диски не обнаружены (машина, похоже, стоит без дисковой части).
- 04.11.2026 — включение, настройка BIOS (Windows Setup, `MININT-9BGQPLN`), ошибки DIMM 228 на обоих процессорах,
  неаутентифицированная память, `Input Power Loss` по **обоим** БП, `1624` (БП 1 отключён).
- 23.11.2026 10:21 и 11:00 — два POST, снова `1785-Slot 3 Drive Array Not Configured`; после этого машина выключена.
- После потери питания часы iLO ушли в 1970 — запись `1970-01-01 ... Server Critical Fault (Input Power Loss, PS1, PS2)`.

## Порядок заселения DIMM (HPE DL380 Gen9 User Guide)

Слоты нумеруются 1–12 на каждый процессор. **Буквы = порядок заполнения**, цифры = номер слота:

| Канал | Порядок | Номера слотов |
|---|---|---|
| 1 | **A** E I | 12 11 10 |
| 2 | **B** F J | 9 8 7 |
| 3 | **C** G K | 1 2 3 |
| 4 | **D** H L | 4 5 6 |

Белые слоты (первые в канале) — **12, 9, 1, 4** = A, B, C, D. Заполнять строго A → B → C → D …
При двух процессорах память балансируется между ними (по одинаковому набору на каждый).

- 2 модуля на процессор (4 всего): **слоты 12 и 9** (каналы 1 и 2) — сейчас модули стоят только в слоте 9,
  отсюда ошибка 228.
- 4 модуля на процессор (8 всего): слоты **12, 9, 1, 4** — все четыре канала, полная пропускная способность.
- Не смешивать RDIMM и LRDIMM, ставить модули одного типа/ранга/объёма на оба процессора.

## План подготовки (23.11.2026, до сборки)

Целевые версии: **iLO 4 v2.82** (финальная, пакет CP053894 → `ilo4_282.bin`, 12.02.2023) и
**BIOS P89 3.40 от 29.08.2024** (SHA-256 `907f09f86840c8524c140a5c4bf66c14987a697993a610cd64dba5e3f105e050`).
BIOS на Gen9 не прошивается через iLO (нет UpdateService в Redfish) — только SPP/ISO через virtual media
или из установленной ОС; iLO прошивается из веб-интерфейса.

Удалённо, до сборки:
1. iLO: hostname → `ILO_ASB-1XS` (по образцу `ILO_ASB-07D` на 192.168.40.102), домен ca-ibm.org,
   NTP → 192.168.40.2 / 192.168.30.9, часовой пояс UTC+5, флаг «передавать время хосту».
2. Прошить iLO 2.80 → 2.82 (хост выключен — безопасно).
3. DNS: `A ILO_ASB-1XS → 192.168.40.107`; отдельно решить имя/IP для ОС (сейчас iLO занял имя `asb-1xs`).
4. BIOS через Redfish `PATCH /redfish/v1/Systems/1/Bios/Settings` (применится при следующем старте):
   Hyper-Threading = Enabled, PostF1Prompt = Disabled (чтобы POST не вставал на ошибках памяти),
   ServerName/ServerPrimaryOs, режим загрузки (UEFI — если ОС это позволяет), TZ UTC+5.
5. PRTG: завести iLO (SNMP 161 / IPMI), настроить AlertMail или SNMP-trap на 192.168.40.29.

При сборке: проверить БП и кабели, заменить батарею CMOS, поставить память по таблице выше,
убедиться в наличии корзин/дисков, проверить батарею кэша Smart Array.

## Выполнено 23.11.2026 (удалённо, через iLO)

- **iLO 2.80 → 2.82**: файл `ilo4_282.bin` (CP053894) раздан по HTTP и залит через SSH-CLI
  `load /map1/firmware1 -source http://…/ilo4_282.bin`. Раздатчик обязан отвечать `206 Partial Content`
  на Range-запросы — простой `python -m http.server` iLO отвергает («Unable to retrieve a valid image»).
- **Имя**: `ILO-ASB-1XS.ca-ibm.org` (подчёркивание, как у `ILO_ASB-07D`, iLO 4 не принимает:
  «DNS_NAME must contain only letters, numbers and non-hanging hyphens»).
- **NTP/время**: `192.168.40.2`, `192.168.30.9`; TZ `Asia/Ashgabat`; `PropagateTimeToHost = Yes`;
  после синхронизации время верное (сверено с локальным UTC).
- **BIOS (pending, применится при первом старте)**: `ProcHyperthreading = Enabled`,
  `PostF1Prompt = Disabled`, `ServerName = ASB-1XS`, `TimeZone = UtcP5`.
  `BootMode` оставлен `LegacyBios` — меняется после решения по ОС.
- **RAID 1 создан** на Smart Array P840 (2× 1 TB SATA SSD → Logical Drive 1, 953.84 GiB) через
  Remote Console: F9 → System Configuration → Slot 3 → Launch HPSSA → Configure → Create Array → RAID 1.
  После перезагрузки POST проходит без ошибки 1785.
- **Network Boot отключён** (`NicBoot1..5 = Disabled`, `NetworkBootRetry = Disabled`) — машина больше не
  висит в PXE-цикле, пробует HDD и пишет `No bootable devices detected` (ОС ещё нет).
- **Сеть:** FLR-карта воткнута в CRS354 `SW.B2.Mod3.Server.CRS354.HG909V1GC61` (mgmt 192.168.100.6),
  порт **qsfpplus2-1**: 40G, DAC Molex 1110402304 3 м, untagged PVID 1 — тот же VLAN 1, что у iLO (ether16).
  На свиче выучен MAC **48:0F:CF:F2:2A:E2** — это второй порт карты, а PXE ходил с первого (`…:E1`),
  откуда и «Link:down». Побочный эффект: каждый retry FlexBoot сбрасывал PHY, и линк 40G флапал
  каждые ~30 с (`link-downs` до 58). После отключения Network Boot флап прекратился — линк стабилен.

Осталось (в работе): DNS-запись iLO/хоста, смена пароля и отключение HTTP, PRTG/AlertMail,
BIOS P89 3.40 через SPP, замена батареи CMOS, память по таблице DIMM.

## Что сделать перед вводом в эксплуатацию
1. **Питание:** проверить кабели/PDU обоих БП (iLO видит оба как Absent, в журнале Input Power Loss 04.11.2026,
   `1624` по БП 1). Без этого сервер не поднимется под нагрузкой.
2. **Батарея CMOS/RTC** — заменить (часы iLO в 1970, BIOS TimeZone = Utc0).
3. **Память:** поставить модули в слоты **12 и 9** каждого процессора (сейчас занят только 9 — отсюда 228);
   проверить, что модули HPE SmartMemory — иначе останутся предупреждения аутентификации.
4. **Диски:** установить корзины/накопители и создать массив на Smart Array в слоте 3 (ошибка 1785 — томов нет),
   оценить состояние батареи кэша контроллера.
5. **Прошивки:** BIOS P89 2.30 (2016) и iLO 4 2.80 устарели — обновить (в iLO Advanced SPP/онлайн-каталог доступны),
   затем выставить NTP и корректное время.
6. **BIOS под сервер:** при необходимости — UEFI + Secure Boot вместо Legacy, включить Hyper-Threading
   (сейчас выключен — теряется половина потоков), TZ UTC+5.
7. **DNS:** добавить `A`-запись `asb-1xs` → 192.168.40.107 в зоне ca-ibm.org (сейчас NXDOMAIN), либо включить DDNS.
8. **iLO-безопасность:** сменить пароль Administrator, отключить HTTP (оставить HTTPS), решить по SNMP (161 открыт),
   настроить AlertMail/Remote Syslog на PRTG/почту.

## 24.11.2026 — установка Proxmox VE 9.2 и прошивка BIOS 3.40

Итог дня: машина введена в строй — PVE 9.2.2, `192.168.40.8/24`, **штатная загрузка без recovery**.

**Что было не так (диагноз)**
- BIOS 2.30 не содержал микрокода новее `0xb000020`, который требует ядро: `TSC_DEADLINE disabled due to Errata`,
  `BIOS has corrupted hw-PMU resources (MSR 38d is 330)`, и MCE-шторм при загрузке ОС
  (банки `0x03/0x04/0x07/0x12/0x13`, оба сокета, 18 записей в IML за один момент).
- Рабочий обход был `dis_ucode_ldr` в cmdline: ОС грузилась, микрокод не применялся (`0xb00001e`), машина жила,
  но с отключёнными митигациями. Любая загрузка **без** этого флага падала.
- Официальный changelog HPE это подтверждает: 2.60 («uncorrectable QPI errors… system would become unresponsive
  during boot with no indication»), 2.64 («unexpected reset/shutdown with no errors logged… Xeon 2600 v4»),
  2.74 («machine check… only impacts Xeon v4»), 2.90 (микрокод `0x0B00003E` для CPUID 406F1).

**Как прошили (без iLO-UpdateService, без SPP, без флешки)**
1. Из каталога HPE (после регистрации в Support Center) взят **RPM-компонент**
   `firmware-system-p89-3.40_2024_08_29-1.1.i386.rpm` (SHA-256 `509836923ac32c218a91fee9135a4fb1e69c27bf317e4d0573a5adae40272373`)
   — публичный путь `downloads.hpe.com/pub/softlib2/software1/sc-linux-uefi-sys/...`, отдаётся без логина.
2. RPM распакован вручную (RPM → cpio+gzip, `tail -c +<offset> | gzip -dc | cpio -idm`), внутри:
   `P89_3.40_08_29_2024.signed.flash` (тот же SHA-256 `907f09f8…`), обёртка `setup` и бинарь `.setup`
   (ELF 32-bit **статический** — на amd64 работает без i386-библиотек).
3. Архив залит на сервер по SSH, запуск через `systemd-run` (чтобы не зависеть от SSH-сессии):
   `printf "y\n\ny\n" | ./setup` → `Flash in progress do not interrupt` → ~4 мин → авторебут.

**Результат (проверено)**
- `dmidecode -s bios-version/date` → **P89, 08/29/2024**; IML: `Firmware flashed (System BIOS - P89 v3.40)`.
- `/proc/cmdline` → `ro quiet` — **без** `single` и `dis_ucode_ldr`; загрузка штатная, `systemctl --failed` пусто.
- `microcode: Current revision: 0x0b000041` (пакет Debian 3.20251111), `TSC_DEADLINE` больше не ругается.
- PVE 9.2.2, ядро `7.0.2-6-pve`, `vmbr0 = 192.168.40.8/24`, VG `pve`: root 96G, swap 8G, data 816G (LVM-thin на HW RAID1).
- Новых `1719`/MCE после прошивки в IML **нет**.

**Что осталось**
- Контроллер P840: **прошивка 6.88** (не 6.00, как считалось ранее — проверено флешером 7.20).
  Апгрейд до **7.20** подготовлен (`firmware-smartarray-ea3138d8e8-7.20`, sha256 `6fa64e64…`), но **не прошивали**:
  решение Романа — сначала наблюдать. Кандидат на прошивку, если `1719 lock up 0x12` повторится
  (трижды 24.11 до обновления BIOS). Прошивать только офлайн с загрузочного ISO: корень системы лежит
  на этом же массиве, онлайн-флеш рискует сорваться на сбросе контроллера.
- Вернуть процессоры **E5-2690 v4** (2×14C) вместо 2643 v4 — микрокод от модели не зависит, ядра лишними не будут.
- Репозитории PVE (отключить `pve-enterprise`, включить `pve-no-subscription`), timezone `Asia/Yekaterinburg` (UTC+5),
  DNS-запись `asb-1xs` в зоне ca-ibm.org, PRTG/SNMP, заметка про VM-плейсмент.

**Настройка ОС (25.11.2026, ночь)**
- Репозитории: `pve-enterprise.sources` и `ceph.sources` → отключены (`.disabled`), подключён `pve-no-subscription`
  (`http://download.proxmox.com/debian/pve trixie`). `apt full-upgrade` — 225 пакетов, `pve-manager 9.2.2 → 9.2.32`,
  установлено ядро **7.0.14-30-pve** (активируется после ребута; сейчас работает 7.0.2-6-pve).
- Время: `Asia/Yekaterinburg` (+05), chrony синхронизирован с `192.168.40.2` (`System clock synchronized: yes`).
- DNS: `asb-1xs.server` и `asb-1xs` → `192.168.40.8` (записи уже есть, резолв проверен).
- PRTG — Роман заводит сам.

**Стресс-тест платформы (25.11.2026, 00:17–00:28)**
`stress-ng 0.19.02` через `systemd-run` (юнит `stresstest`, лог в journal), три фазы подряд:
A) `--cpu 0 --cpu-method matrixprod` 4 мин; B) `--vm 4 --vm-bytes 24G --vm-method all` 4 мин;
C) `--cpu 0 --vm 2 --vm-bytes 12G` 3 мин.
Результат: `passed: 26 (cpu 24, vm 2)`, **`failed: 0`**, 3 ч 02 мин CPU-time, память до 96 ГБ.
Температуры под нагрузкой: ядра **45–54 °C**, VR P1/P2 45 °C, Chipset 36 °C, PCI 3 (P840) 60 °C, вход 19 °C — без троттлинга.
IML после теста — **по-прежнему 27 записей**, новых MCE и `1719` нет; `dmesg` без `hpsa reset/lockup` и ошибок ФС.

**Часовой прогон (25.11.2026, 07:25–08:25)**
Перед запуском IML очищен (чистая база), затем `stress-ng --cpu 0 --cpu-method all --vm 2 --vm-bytes 16G --hdd 2 --hdd-bytes 2G --timeout 3600s`.
Итог: `passed: 28 (cpu 24, vm 2, hdd 2)`, **`failed: 0`**, `rc=0`, «successful run completed in 1 hour».
Температуры под нагрузкой: ядра **52–57 °C** (пик 57), VR 30–45 °C, P840 56 °C, вход 18 °C — троттлинга нет.
**IML после часа нагрузки — 1 запись (сама очистка): ни одного MCE и ни одного `1719`.** `dmesg` чистый.
Вывод: платформа стабильна, замена/перепрошивка сняла MCE-шторм; P840 7.20 пока не требуется.

## Массив под файлы и S3 (25.11.2026)

Собран **LD2: RAID 6 (ADG)** из 10× Seagate `ST3000NM0023` 3 ТБ SAS 7.2k (fw BC5C),
stripe 256 KiB / full-stripe 256 KiB, sectors 32, parity init — **Online (default)**. Ёмкость **21.83 TiB (24 ТБ)**.
P840 держит LD1 (RAID1 953 ГБ, ОС) и LD2 одновременно; кэш-модуль 4 ГБ, backup power source `Present`.

Разложено так (гибкая схема, размеры — «максимумы», место расходуется по факту):
```
VG data              21.83 TiB  (/dev/sdb)
└─ thin pool "thin"  21.30 TiB  chunk 256 KiB, metadata 8 GiB   → PVE storage data-thin (images, rootdir)
   └─ lv_s3           2.00 TiB  thin → XFS → /srv/s3           → под MinIO (LXC)
   (диск Windows-ВМ — из data-thin, до ~19 ТБ виртуально)
```
Монтирование: `UUID=4bd8de49-… /srv/s3 xfs defaults,noatime,discard 0 2`.

**Грабли, которые поймали:** `lvcreate -T -L 21.3T` без явных параметров выбрал **chunk 16 МиБ** и метаданные
88 МиБ (LVM подгоняет chunk под дефолтный размер метаданных). Для S3/мелких файлов это означало бы
выделение 16 МиБ на любую запись в 4 КБ. Пересоздали с `--chunksize 256k --poolmetadatasize 8G`
(как у штатного `pve/data`): пул адресует до 63.5 TiB, метаданные 8 ГиБ.
Правило: на больших пулах **всегда задавай `--chunksize` и `--poolmetadatasize` явно** и сверяй
`lvs -o chunk_size,metadata_size`, иначе LVM молча выберет мегабайтные чанки.

Резерв места: в VG оставлено ~0.5 ТБ; пороги оповещения по пулу — 75% / 85%.

### SMART дисков LD2 (25.11.2026)

`smartctl -d cciss,N /dev/sda` — единственный способ достать SMART за P840 (в RAID-режиме физические диски
не видны как блочные устройства).

| id | модель | serial | power-on | grown defects | non-medium | t° |
|---|---|---|---|---|---|---|
| 0 | ST3000NM0023 | Z1Y34D0A0000C530H4XS | 1:48 | 0 | 0 | 42 |
| 1 | ST3000NM0023 | Z1Y35NCT0000C53145FF | 2:06 | 0 | 0 | 41 |
| 2 | ST3000NM0023 | Z1Y35ZP10000C5322SJV | 2:18 | 0 | 5 | 39 |
| 3 | ST3000NM0023 | Z1Y35MYF0000C5314544 | 2:05 | 0 | 9 | 41 |
| 4 | ST3000NM0023 | Z1Y35Z5M0000R528FLBN | 2:17 | 0 | 7 | 40 |
| 5 | ST3000NM0023 | Z1Y34TSC0000R530X8UZ | 1:54 | 0 | 0 | 42 |
| 6 | ST3000NM0023 | Z1Z8XX7P0000R545Y55K | 1:56 | 0 | 0 | 42 |
| 7 | ST3000NM0023 | Z1Y355W40000R530XJAD | 1:55 | 0 | 0 | 40 |
| 10 | ST3000NM0023 | Z1Z879KM0000R533LJLG | 2:18 | 0 | 5 | 42 |
| 11 | ST3000NM0023 | Z1Y35N210000C531386X | 1:58 | 0 | 0 | 38 |
| 8 | Lexar NS100 1TB | QJL522R0044700S326 | 28 | 0 (realloc) | — | — |
| 9 | Lexar NS100 1TB | QJL522R0044440S326 | 28 | 0 (realloc) | — | — |

Вывод: 3-ТБ диски **новые** (~2 часа наработки), grown defect list везде 0, health OK, прошивка BC5C у всех
одинаковая. Особенность: вендор в SMART — `IBM-A040`, то есть OEM-вариант Seagate от IBM; HPE-прошивок для них нет,
SSA может помечать как non-HPE. Non-medium error count 5–9 на четырёх дисках — типично для первых часов
(раскрутка + parity init), но за ним стоит следить: рост = тревожный признак.

## Служебное по PVE

- Окно «No valid subscription» убрано правкой `/usr/share/javascript/proxmox-widget-toolkit/proxmoxlib.js`
  (обе проверки статуса подписки сведены к `false`). Правка **слетает при обновлении** `proxmox-widget-toolkit`,
  поэтому сохранён идемпотентный скрипт **`/root/fix-subscription-nag.sh`** — после апгрейда запускать его.
  Бэкап оригинального файла рядом: `proxmoxlib.js.bak-YYYYMMDD`. В браузере нужен hard-reload (Ctrl+Shift+R).
- `ssacli` поставлен из HPE MCP (`deb [trusted=yes] https://downloads.linux.hpe.com/SDR/repo/mcp/Debian trixie/current non-free`)
  — ключ из репозитория не совпал с подписью, поэтому репозиторий помечен `trusted=yes` (HPE по HTTPS).

### Массив пересобран и инициализирован (26.11.2026, 01:08)

**Что было с bay 8.** Диск `Z1Y35MYF0000C5314544` (bay 8) на инициализации отвалился с шины
(`Last Failure Reason: Write retries failed`, исчез из инвентаря — 11 дисков вместо 12). При этом
`Elements in grown defect list = 0`: поверхность цела, копились только `non-medium` (транспортные) ошибки.
**Aux Power Cycle через iLO** (`POST /redfish/v1/Systems/1/Actions/Oem/Hp/ComputerSystemExt.SystemReset/`
с `{"ResetType":"AuxCycle"}`; сервер предварительно выключить) поднял диск — вернулись все 12,
`1I:1:8: OK`. То есть дело было в питании/линке слота, а не в накопителе.

**Инициализация.** LD2 пересоздан с `parityinitializationmethod=rapid`; при rapid HPE держит LD
**offline для ОС** до конца инициализации (в `dmesg` — `hpsa ... RAID-6 offline`), прогресс ~0.3 %/мин,
полный цикл 21.83 ТБ — **6 ч 10 мин** (18:58 → 01:08). После завершения: `Parity Initialization Status:
Initialization Completed`, `Status: OK`, bay 8 всё это время `OK`, non-medium остался **11** (не вырос) —
подтверждение, что диск и слот живы.

**Итоговая раскладка (пересоздана после пересборки):**
```
VG data 21.83 TiB → thin pool "thin" 21.30 TiB (chunk 256 KiB, metadata 8 GiB) → PVE storage data-thin
                   → lv_s3 2.00 TiB → XFS → /srv/s3 (noatime,discard)  → под MinIO (LXC)
```
Резерв: ~0.5 ТБ в VG. Пороги оповещения по тонкому пулу — 75 % / 85 %.

## Сеть: bond active-backup (28.11.2026)

Второй порт 40G (`nic5`, MAC `48:0f:cf:f2:2a:e2`) был воткнут, но PVE держал его в `down` — поднял `ip link set up`,
линк 40G/DAC поднялся сразу. **В один бридж со вторым портом того же свича добавлять нельзя — петля**, поэтому сделан bond.

```
nic4 + nic5 → bond0 (active-backup, miimon 100, primary nic4) → vmbr0 (192.168.40.8/24)
```
- MAC бриджа не изменился (`48:0f:cf:f2:2a:e1` = MAC nic4) — ARP/свич не переучивались, разрыва при переходе не было.
- Конфиг в `/etc/network/interfaces` (постоянный), бэкап — `/root/interfaces.bak.<epoch>`.
- **Тест отказа:** `ip link set nic4 down` → активный слейв за секунды стал `nic5`, шлюз продолжил отвечать
  (40 пакетов, 38 доставлено — потеря ~0.4 с на переключение); после `up` бонда вернулся на `nic4` благодаря
  `bond-primary-reselect always`. Суммарной полосы нет — это чистое резервирование, как и требовалось.
- Скрипты на хосте: `/root/bond-setup.sh` (с авто-откатом по пингу шлюза), `/root/failover-test.sh`.

## Мониторинг дисков (cron, ежедневно 09:00)

Задача Hermes: **`01fb059b9123`** — «asb-1xs — диски (SMART), изменения», `no_agent`, доставка в
`telegram:6959133434`, снимок состояния в `~/.hermes/state/asb1xs_disks.json`.
История по каждому диску с датами (включая снятый 03.12.2026) — заметка [[asb-1xs-disks]],
пересобирается тем же скриптом при каждом прогоне.

Скрипт: `~/.hermes/scripts/asb1xs_disk_daily.py` — снимает SMART всех 12 дисков через
`smartctl -d cciss,N /dev/sda` плюс статусы LD/PD через `ssacli`, сравнивает со снимком и **молчит,
если изменений нет** (watchdog). Алерты: рост grown defects (любой), non-medium +5 и более, смена health,
пропажа/появление диска, любой диск не в OK по мнению контроллера. В отчёте всегда строка про LD2
(статус, parity init, unrecoverable media errors).

**Базовая линия на 28.11.2026:** 12 дисков, LD2 OK, init Completed; проблемные точки для наблюдения —
`1I:1:8` (Z1Y35MYF…, grown defects 4, был отвал с шины) и `2I:2:1` (Z1Z879KM…, non-medium 29).

**История (добавлено 29.11.2026):** каждый прогон дописывает строку в
`~/.hermes/state/asb1xs_disks_history.csv` — `ts,idx,serial,model,poh,grown,nonmed,temp,health`.
По ней отвечаем на вопрос «когда выросло»: алерт о росте grown defects теперь содержит и дату первого
ненулевого замера (`впервые зафиксировано …`). Проверено моделированием: `grown 0 → 4` дало алерт
с датой из истории.

**Реконструкция по bay 8 (`Z1Y35MYF…`):** 25.11 ~14:40 — 0; 25.11 ~18:10 (после aux-cycle) — 0;
**26.11 ~01:10 (сразу после инициализации) — 0**; **28.11 14:55 — 4**; 29.11 13:04 — 4 (без роста).
То есть дефекты появились в окне 26.11–28.11 **в простое**, без нагрузки и без записей `medium error`
в журнале ядра/IML (диск переназначил сектора сам, в фоне).

## 30.11.2026 — восстановление ВМ и чистка пула

ВМ **102 `asb-fs1-restored`** поднята из Veeam (UEFI/OVMF, 8 vCPU, 16 ГБ, virtio-scsi, диски 40G / 2036G / 5T / 1T
на `data-thin`, `onboot: 1`). Сеть: IP **192.168.40.5**, MAC `00:0c:29:49:f5:70`, RDP 3389 отвечает.
Гостевой агент не установлен — `qm shutdown` будет жёстким до установки `qemu-guest-agent`.

**Инцидент с кворумом:** после включения сервера (BIOS отдал время +5 ч, RTC исправлен `hwclock --systohc`)
`pmxcfs` залип на «времени из будущего» — `qm start` отвечал `cluster not ready - no quorum?` при
`pvecm status: Quorate: Yes`. Лечение: `systemctl restart pve-cluster`.

**Чистка пула (было 38.69% → стало 27.14%, свободно ~15.5 ТБ):**
- удалены 5 снапшотов `snap_vm-102-disk-*_before-virtio` (~70 ГБ);
- удалён `keep102-disk-3` (5 ТБ, 58%) — освободил почти ничего: блоки общие с `vm-102-disk-3`;
- удалены `keep101-5t-2232` и `keep101-5t-2302` — **освободили ~2.4 ТиБ**; это старые копии несуществующей
  ВМ 101, в конфигах ВМ/CT ссылок нет.

**Методическая заметка:** сумма `data_percent` по видимым томам дала «неучтённые» 2.4 ТиБ — потому что у
деактивированных thin-томов (`lv_attr` с флагом `k`) `data_percent` пустой. Читать реальную занятость —
активацией на чтение (`lvchange -ay -K data/<lv>`) либо по `dmsetup status` каждого тома
(поле mapped-секторов) и по `dmsetup status data-thin-tpool` (блоки 256 КиБ).

## 01.12.2026 — PegaProx в CT 200

Развёрнут **PegaProx 1.5.1** (AGPL-3.0, отдельный сервис, не плагин PVE) — веб-морда над несколькими кластерами
Proxmox VE / XCP-ng.

| Параметр | Значение |
|---|---|
| CT | **200 `pegaprox`**, Debian 13, unprivileged, `onboot 1` |
| Ресурсы | 4 cores, 4 ГБ RAM, 16 ГБ диск на **`local-lvm` (LD1, RAID1 SATA SSD, `/dev/sda3`)** |
| Сеть | **192.168.40.110/24**, gw 192.168.40.254, DNS 192.168.40.28, домен ca-ibm.org |
| Порты | 5000 (веб/HTTPS), 5001 (VNC), 5002 (SSH); `http://…:5000` → 301 на https |
| Установка | официальный `deploy.sh` (тег `v1.5.1`), `/opt/PegaProx`, systemd-юнит `pegaprox`, venv |
| Ключ | `/etc/pegaprox/secret.key` (0640 root:pegaprox), БД шифруется SQLCipher |
| Сертификат | самоподписанный, `CN=PegaProx` без SAN → браузер ругается на любой адрес |

Проверено: `systemctl is-enabled/active pegaprox` = enabled/active, HTTPS 200, порты слушают, RAM ~180 МБ,
`/` 1.5 ГБ из 16, `unprivileged 1`, `features nesting=1,keyctl=1`. Лог установки — `/root/pegaprox-install.log` на хосте.

**Осталось:** создать админа в мастере первого запуска (`https://192.168.40.110:5000`) — пароль задаёт человек,
дефолтных кредов нет; добавить кластер (API-токен или `root@pam`); DNS-запись `pegaprox` → .110; PRTG.

## 03.12.2026 — замена диска 2I:2:1 и восстановление после серии перезагрузок

**Замена:** диск в слоте `2I:2:1` (Z1Z879KM…, 53 non-medium, PHY `Unknown`) заменён на новый 3 ТБ SAS.
Контроллер подхватил автоматически — IML `1778-Slot 3 Drive Array resuming Automatic Data Recovery (Rebuild)`.
Ребилд идёт, на 18:40 — `Recovering, 59.64%`.

**Отказ №1 — загрузка в emergency.** После замены хост несколько раз падал в emergency mode:
`Activation of logical volume data/thin is prohibited while data/thin_tpool (thin_tmeta) is active` →
`0 logical volume(s) in volume group "data" now active` → `/srv/s3` не смонтировался →
`local-fs.target` failed. Причина: udev активировал внутренние устройства пула, а сам пул LVM не поднял;
состояние залипло в LVM (в `dmsetup ls` устройств `data-*` уже не было, поэтому `dmsetup remove` бесполезен).
Лечение: `vgchange -an data` → `vgchange -ay --noudevsync data` (без `--noudevsync` висит на udev).
Активация отдельных томов: `lvchange -ay --noudevsync data/<lv>`.

**Отказ №2 — сети нет.** `bond0` в `NO-CARRIER`, `Cannot find device 'nic5'`. Имена портов 40G-карты
съехали: было `nic4`/`nic5`, стало `eno49` (порт 1, линк есть) и `nic4` (порт 2, линка нет) — оба на одной
PCI-функции `0000:04:00.0` (ConnectX-3 Pro). Плюс `nic4` остался административно опущен.
Быстрый возврат: `ip link set eno49 up` → `ip link set eno49 master vmbr0` (MAC моста не изменился).

**Постоянные фиксы:**
- `/etc/systemd/system/lvm-data-activate.service` — активирует VG `data` (`vgchange -an` + `-ay --noudevsync`)
  до `pve-guests.service`, если пул не активен; при активном пуле — no-op;
- `/etc/fstab`: `/srv/s3` теперь с `nofail` — отсутствующий том больше не валит `local-fs.target`;
- `/etc/network/interfaces` переписан на `bridge-ports eno49` (bond убран, резерв потерян до ремонта
  второго порта); применено скриптом `/root/net-fix.sh` с автооткатом, бэкап `interfaces.bak.1796304834`.

**Итог 18:45:** ВМ 102 `running` (RDP 192.168.40.5:3389 отвечает), ВМ 110 `running`, `/srv/s3` смонтирован
(XFS, 40 ГБ занято), пул 28.5%, сеть через `eno49`, ребилд LD2 59.6%.

**Осталось:** проверить кабель/модуль второго 40G-порта (без него нет резервирования сети) и дождаться
окончания ребилда; проверить, что после следующей перезагрузки LVM поднимается сама (юнит обходчика).

