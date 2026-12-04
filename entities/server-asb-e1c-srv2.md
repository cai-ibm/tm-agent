---
title: asb-e1c-srv2 (1С:ERP + MS SQL + MCP)
created: 2026-12-04
updated: 2026-12-04
type: entity
tags: [сервер, windows, 1c, mssql, iis, mcp, backup]
sources: []
confidence: high
---

# asb-e1c-srv2 (бывший asb-1c-srv1) — 1С:ERP + SQL + MCP

## Общая информация
- **IP**: 192.168.40.40 (DHCP, резервация по MAC `bc:24:11:23:58:16`)
- **FQDN**: `asb-e1c-srv2.ca-ibm.org`
- **OS**: Windows Server 2022, домен ca-ibm.org
- **ВМ**: 110 на Proxmox `asb-1xs` (192.168.40.8), 12 vCPU, 64 ГБ RAM
- **Переименована 04.12.2026** из `asb-1c-srv1` → `asb-e1c-srv2`

## Доступ
- **WinRM 5985**: cai\hermes (доменная, Superp@ss2020hermes), NTLM ✅
- **IIS 80**: публикация 1С `/erp` ✅
- **1С кластер**: 1540/1541 + 1560-1591 ✅ (правила брандмауэра «1C:Enterprise 8.3»)
- **Сервер администрирования ras**: 1545 (только из 192.168.40.0/24 и 192.168.30.0/24), автозапуск заданием `1C ras (administration server)`
- **MS SQL 1433**: правила нет — SQL и 1С на одной машине

## MS SQL Server
- **Версия**: SQL Server 2022 RTM-CU28, `16.0.4325.4`
- **Инстанс**: MSSQLSERVER, служба под `NT Service\MSSQLSERVER`
- **SQL Agent**: Running, автозапуск
- **sysadmin**: `sa` / `C@ipass2025sql`. Доменные админы и SYSTEM прав не имеют
- **Для Veeam**: рабочий вариант — доменный `CAIeeam` (под ним ходит плагин на сервере; службы Veeam тут LocalSystem,
  учётку передаёт консоль BP-EU). Альтернатива — SQL-логин `veeam_bak` (тоже sysadmin, создан 04.12.2026).
  Пароль — в Vaultwarden, запись «SQL asb-e1c-srv2 / veeam_bak». В визарде Veeam на шаге Credentials
  нужна галка «Use SQL Server authentication»
- Смешанная аутентификация включена (`IsIntegratedSecurityOnly = 0`), SQL 2022 `16.0.4325.4`
- **Права в SSMS**: `CAI\hermes` — guest@master, только `master`, баз не видит

### Базы
| База | Размер | Режим | Примечание |
|---|---|---|---|
| `cai-erpwe-w` | ~24 ГБ | SIMPLE | 1С:ERP WE 2.5.12.95, рабочая копия |
| `cai-it-inv-w` | ~1.8 ГБ | **FULL** (с 04.12.2026) | Управление ИТ, тестовая для бэкапов |
| `gilev-test` | ~336 МБ | SIMPLE | тестовая |

## 1С:Предприятие
- **Платформа**: 8.3.25.1560 (`C:\Program Files\1cv8\8.3.25.1560\bin`)
- **Кластер** (пересоздан 04.12.2026): `d0cf1ecd-2633-488e-a18a-77107a71fa58`, «Локальный кластер», порт 1541,
  host `asb-e1c-srv2`, рабочий сервер «Центральный сервер», диапазон 1560:1591
- **Базы зарегистрированы заново** (GUID изменились): `cai-it-inv-w` = `62288ab7-dc8b-4c0e-9e38-97a2e73aebe2`,
  `cai-erpwe-w` = `ddf8b84a-db0b-4594-a446-0437f24e2f0a`, `gilev-test` = `d8dacda0-c8c1-4854-a782-582d9ff8fe42`
- **Важно про переименование:** конфиг кластера 1С хранит не только в `reg_1541\1CV8Clst.lst`, но и в
  `srvinfo\1cv8wsrv.lst` — этот файл заблокирован агентом, и пока в нём старое имя, кластер поднимается
  со старым `host` и не стартует `rmngr` (1С отдаёт 502). Править только при остановленной службе;
  бэкапы: `1cv8wsrv.lst.bak-1csrv1`, `1cv8wsrv.lst.bak2-*`, `1CV8Clst.lst.bak-1csrv1`, `.bak-20261204-1459`,
  `reg_1541\snccntx*.old-*`, `STT.old-*`
- **Залипший `ragent`** не убивается `taskkill /F` (рапортует успех, процесс жив) — помогает только
  WMI `Invoke-CimMethod Win32_Process Terminate`. Два `ragent` одновременно = старый держит порт 1540,
  новый не может стартовать. Также: `rac` отвечает через `ras.exe`, и `ras`, запущенный из WinRM-сессии,
  умирает вместе с сессией — поднимать заданием `1C ras (administration server)`
- **Служба**: `1C:Enterprise 8.3 Server Agent (x86-64)`
- **Переименование кластера 04.12.2026**: в `C:\Program Files\1cv8\srvinfo\reg_1541\1CV8Clst.lst` заменены 8 вхождений
  `asb-1c-srv1` → `asb-e1c-srv2` (бэкап `1CV8Clst.lst.bak-1csrv1`, файл вырос 2657 → 2666 байт)
- **Учётка 1С с правами**: `adm` / `bOrOda7318` (ОС-аутентификация для CAI\hermes снята)

## Веб-публикация и MCP
- **IIS**: роль Web-Server + ISAPI, `webinst -publish -iis -wsdir erp`, каталог `C:\inetpub\wwwroot\erp`
- **default.vrd**: `ib="Srvr=asb-e1c-srv2;Ref=cai-erpwe-w;"`, `<httpServices publishExtensionsByDefault="true"/>`,
  OData включён, но состав пустой (пустой `$metadata`)
- **Расширение**: `MCP_HTTPService` 0.4.10 (из mcp-1c v1.25.0). Загружено с правкой языка:
  `DefaultLanguage Language.Русский → Language.Английский` (база ERP WE с основным языком «Английский»),
  иначе `UpdateDBCfg` падает с кодом 101 и сервис отдаёт 404
- **HTTP-сервис**: `http://asb-e1c-srv2.ca-ibm.org/erp/hs/mcp-1c` (`/version` → 0.4.10)
- **Со стороны агента**: `~/.hermes/secrets/mcp-1c-erp.sh` + `1c-erp.env` (600), сервер MCP `erp`,
  17 инструментов, `execute_query` только `ВЫБРАТЬ`

## Бэкапы SQL (средствами SQL Server)
- **Процедуры** в `msdb`: `usp_1c_full_backup (@db, @mode, @root)`, `usp_1c_log_backup (@db, @root, @keephours)`
- **Назначение**: шара `\\tm-backup-1\backup\SQL\<база>\{DAILY|WEEKLY|MONTHLY|LOG}` (tm-backup-1 = 192.168.40.43)
- **Задания SQL Agent** — включены 04.12.2026, работают, прогоны `run_status = 1`:
  `1C backup DAILY` (23:00 ежедневно), `1C backup WEEKLY` (вс 23:30), `1C backup MONTHLY` (1-е 23:45),
  `1C backup LOG` (**Пн-Пт 08:00-18:00, каждые 15 мин**)

### Ротация (старые копии удаляются)
Механика — `master.dbo.xp_delete_file` в конце каждой процедуры: фильтр по расширению и **по возрасту файла**,
только в своём каталоге, вглубь не лезет.

| Набор | Что | Порог | Итог |
|---|---|---|---|
| DAILY | `*.bak` | 7 дней | 7 ежедневных |
| WEEKLY | `*.bak` | 56 дней | ~8 недельных |
| MONTHLY | `*.bak` | 365 дней | ~12 месячных |
| LOG | `*.trn` | 48 часов | ~2 суток журналов |

- **Проверено 04.12.2026:** подложил реальный журнальный бэкап с датой `01.01.2020`, запустил задание — файл удалён.
- **Ротация по возрасту, а не по счётчику**: пропущенный запуск даёт 7 недельных вместо 8; месячных за первый
  год будет меньше 12, пока не наберётся.
- **На шаре своей ротации нет** — удаления приезжают через `robocopy /MIR` (зеркало локальной папки).
  Побочный риск: если `D:\SQLBackup` опустеет, `MIR` вычистит и шару.
- **Журналы**: ротация идёт только когда идёт задание, т.е. в окне Пн-Пт 08-18 — за выходные файлы старше 48 ч
  удалятся в понедельник 08:00, фактический срок хранения журналов до ~3 суток по календарю.
- Файлы, не являющиеся бэкапами SQL, `xp_delete_file` может не тронуть.

### Доставка на шару
- SQL пишет в `D:\SQLBackup` (движок ходит под `ASB-E1C-SRV2$`, а Samba на tm-backup-1 знает только
  локального пользователя `backup` → напрямую в шару писать не может, `xp_create_subdir` даёт ошибку 161).
- Задание планировщика **«SQL backup to tm-backup-1»** (SYSTEM, каждые 30 минут + при загрузке):
  `net use \\192.168.40.43\backup /user:.\backup` → `robocopy D:\SQLBackup \\192.168.40.43\backup\SQL /MIR`
  → отключение сессии. Скрипт `C:\sql-backup\push-sqlbackup.ps1`, учётка в `C:\sql-backup\nas.cred`
  (ACL только SYSTEM и Администраторы, ставится по SID `*S-1-5-32-544`), лог `C:\sql-backup\push.log`.
- **Проверено 04.12.2026:** на шаре в `\backup\SQL\cai-it-inv-w\{DAILY,LOG}` лежат копии
  (5 DAILY по 478 МБ + журнальные), robocopy exit=3, задание вернуло 0.
- Samba на tm-backup-1: `[backup] path=/backup, valid users=backup, force user=root, read only=No`,
  домена нет (`realm` пуст, winbind неактивен) — поэтому AD-учётки и машинная учётка там не проходят.

### Прочее
- **Тест на `cai-it-inv-w`**: полная 477.6 МБ за 4.1 с (201 МБ/с), `RESTORE VERIFYONLY` OK, журнальная 0.01 МБ.
- **Грабли SQL Agent:** прямой `UPDATE msdb.dbo.sysjobsteps` агент не видит (кеш) — только `sp_update_jobstep`;
  `@on_success_action = 3` означает «перейти к шагу 2» → задание падает с «JobManager попытался выполнить
  несуществующий шаг (2)» даже при успешном бэкапе, нужен `1`; имя задания не может содержать `>`
  (ошибка 0x8007007b).
- **Грабли расписаний:** `sp_delete_schedule` отказывается, пока расписание висит на задании (сначала
  `sp_delete_jobschedule` или сразу `sp_update_jobschedule`); у `freq_type=8` обязателен
  `@freq_recurrence_factor` ≥ 1; имя расписания на кириллице брать из `sysschedules` в переменную, не литералом.
- Скрипты развёртывания: `~/sql-backup/{install-procs.sql, create-jobs.sql}` на хосте агента.

## Брандмауэр
Все профили **выключены**. Правила для 1С созданы заранее (группа «1C:Enterprise 8.3»).
При включении Domain-профиля понадобятся также 80/443, 1437→1433 (если нужно), 5985, 445, 3389.

## DNS
- A `asb-e1c-srv2` → 192.168.40.40 (динамическая, регистрирует сам хост)
- **AAAA удалена**, IPv6 на адаптере выключен (`ms_tcpip6` = disabled) — был link-local `fe80::…`
- Старая A-запись `asb-1c-srv1` из зоны ушла при переименовании (остаётся в кэше Pi-hole .44 по TTL)
