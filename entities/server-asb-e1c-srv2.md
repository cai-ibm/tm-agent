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
- **sysadmin**: `sa` / `C@ipass2025sql` (единственный; доменные админы и SYSTEM прав не имеют)
- **Права в SSMS**: `CAI\hermes` — guest@master, только `master`, баз не видит

### Базы
| База | Размер | Режим | Примечание |
|---|---|---|---|
| `cai-erpwe-w` | ~24 ГБ | SIMPLE | 1С:ERP WE 2.5.12.95, рабочая копия |
| `cai-it-inv-w` | ~1.8 ГБ | **FULL** (с 04.12.2026) | Управление ИТ, тестовая для бэкапов |
| `gilev-test` | ~336 МБ | SIMPLE | тестовая |

## 1С:Предприятие
- **Платформа**: 8.3.25.1560 (`C:\Program Files\1cv8\8.3.25.1560\bin`)
- **Кластер**: `ffb968e2-077e-4c60-a366-eb4cc84c2d45`, «Локальный кластер», порт 1541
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
- **Цель**: `\\tm-backup1\backup\SQL\<база>\{DAILY|WEEKLY|MONTHLY|LOG}` (адрес шары уточняется)
- **Правила**: DAILY 7 дней · WEEKLY 8 шт. (вс) · MONTHLY 12 шт. (1-е число) · LOG каждые 15 мин, 48 ч
- **Задания SQL Agent** — включены 04.12.2026, работают, прогоны `run_status = 1`:
  `1C backup DAILY` (23:00), `1C backup WEEKLY` (вс 23:30), `1C backup MONTHLY` (1-е 23:45), `1C backup LOG` (каждые 15 мин)
- **Схема доставки:** SQL пишет в `D:\SQLBackup` (движок ходит под `ASB-E1C-SRV2$`, а Samba на tm-backup-1
  знает только локального `backup` → напрямую в шару писать не может), затем задание планировщика
  **«SQL backup to tm-backup-1»** (SYSTEM, каждые 30 минут + при загрузке) выполняет
  `net use \\192.168.40.43\backup /user:.\backup` + `robocopy D:\SQLBackup \\192.168.40.43\backup\SQL /MIR`
  и отключает сессию. Скрипт `C:\sql-backup\push-sqlbackup.ps1`, учётка в `C:\sql-backup\nas.cred`
  (ACL: только SYSTEM и Администраторы), лог `C:\sql-backup\push.log`
- **Проверено 04.12.2026:** на шаре `\\tm-backup-1\backup\SQL\cai-it-inv-w\{DAILY,LOG}` лежат копии
  (5 DAILY по 478 МБ + 5 журнальных), robocopy exit=3, задание вернуло 0
- **Расписание журнальных копий — только Пн-Пт 08:00-18:00, каждые 15 минут** (по просьбе).
  Следствие: вне окна журнал не усекается и растёт; для ERP 24 ГБ это надо держать в голове
- **Грабли SQL Agent:** прямой `UPDATE msdb.dbo.sysjobsteps` агент не видит (кеш) — только `sp_update_jobstep`;
  `@on_success_action = 3` означает «перейти к шагу 2», из-за чего задание падает с
  «JobManager попытался выполнить несуществующий шаг (2)» даже при успешном бэкапе. Нужен `1`.
  Имя задания не может содержать `>` (ошибка 0x8007007b) — «SQL backup -> …» не регистрируется
- Скрипты развёртывания: `~/sql-backup/{install-procs.sql,create-jobs.sql}` на хосте агента
- **Тест на `cai-it-inv-w`** (D:\SQLBackup): полная 477.6 МБ за 4 с (201 МБ/с), `RESTORE VERIFYONLY` OK,
  журнальная 0.01 МБ, ротация сработала
- **Права**: писать на шару будет компьютерная учётка `ASB-E1C-SRV2$` (SQL под NT Service)
- Скрипты развёртывания: `~/sql-backup/{install-procs.sql,create-jobs.sql}` на хосте агента

## Брандмауэр
Все профили **выключены**. Правила для 1С созданы заранее (группа «1C:Enterprise 8.3»).
При включении Domain-профиля понадобятся также 80/443, 1437→1433 (если нужно), 5985, 445, 3389.

## DNS
- A `asb-e1c-srv2` → 192.168.40.40 (динамическая, регистрирует сам хост)
- **AAAA удалена**, IPv6 на адаптере выключен (`ms_tcpip6` = disabled) — был link-local `fe80::…`
- Старая A-запись `asb-1c-srv1` из зоны ушла при переименовании (остаётся в кэше Pi-hole .44 по TTL)
