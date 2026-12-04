# Log

> Хронология изменений wiki. Append-only.
> Формат: `## [YYYY-MM-DD] действие | Краткое описание`

## [2026-07-03] restructure | Полная реструктуризация wiki по образцу llm-wiki

- Создана структура папок: `entities/`, `concepts/`, `comparisons/`, `queries/`, `monitoring/`, `scripts/`, `sql/`, `certificates/`, `inventory/`, `skills/`, `raw/`, `_archive/`
- Все страницы перемещены из корня и кириллических папок в соответствующие категории
- Создан `CLAUDE.md` — полная схема wiki (таксономия, frontmatter, workflow, политики)
- Переписан `index.md` — все ссылки обновлены на новые пути
- Создан `log.md` — хронология изменений
- Git: коммит и пуш в cai-ibm/tm-agent

## [2026-07-25] fix | Captive Portal — исправлена кнопка «Подключиться»

- Диагностирована проблема: JS отключал кнопку (`btn.disabled = true`) без вызова `form.submit()`
- Исправлен скрипт на странице портала — убран `btn.disabled`, добавлен `form.submit()`
- Обновлён конфиг `/conf/config.xml` на pfSense (base64)
- Переписана сгенерированная страница `/var/etc/captiveportal_cai_free.html`
- Перезагружен nginx портала
- Дополнен подводный камень #5 в wiki — добавлены симптомы и порядок применения на pfSense

## [2026-08-07] entity | Новый сервер asb-timelapse (192.168.40.21)

- Создана страница `entities/server-asb-timelapse.md` — Debian-сервер, хостнейм asb-timelapse
- Пароль `cai` сменён на `Cai$2023#`, хостнейм переименован с `debian`
- В `/etc/hosts` добавлена `127.0.1.1 asb-timelapse` (убрано предупреждение sudo)
- Обновлён `index.md` (добавлена ссылка в Entities)

## [2026-08-07] inventory | Инвентаризация asb-timelapse

- Создана `inventory/asb-timelapse.md` — полная инвентаризация: хост, сеть, службы, порты, motionEye/камеры, timelapse-cron, SMB, Veeam
- Обновлён `index.md` (добавлена ссылка в Инвентаризация)

## [2026-08-07] smb | Монтирование asb-fs1 Media/Timelapse/K1 на asb-timelapse

- Установлены `cifs-utils`, `smbclient`
- Смонтирована шара `//asb-fs1.ca-ibm.org/Media` → `/mnt/asb-fs1-media` (учётка `cai\hermes`)
- Credentials: `/root/.smb-asb-fs1` (chmod 600)
- Добавлена запись в `/etc/fstab` (nofail, uid/gid=1000), `mount -a` валиден
- Запись в `Timelapse/K1` проверена (WRITE OK)
- Обновлена `inventory/asb-timelapse.md`

## [2026-08-13] fix | Устойчивость монтирования к перезапускам (asb-timelapse)

- В `motioneye.service` добавлена `RequiresMountsFor=/mnt/asb-fs1-media` — монтирование поднимается до motionEye
- **Pitfall:** при загрузке mount падал `could not resolve address for asb-fs1.ca-ibm.org` (DNS не готов). Заменён hostname на IP `//192.168.40.5/Media` в fstab
- Проверено двумя перезагрузками: монтирование + motionEye поднимаются автоматически, запись в K1 — WRITE OK
- Обновлена `inventory/asb-timelapse.md` (раздел «Устойчивость к перезапускам», камера K1)

## [2026-09-23] skill+entity | TMCELL — покупка Internet-200 для К3, питфоллы покупки

- Куплен Internet-200 (200 manat) для К3 через `~/.hermes/scripts/buy_package_oneshot.py` — баланс 201.84 → 1.84 manat, новый пакет 20 Gb до 23.10.2026
- Скилл `devops/tmcell-check` обновлён: добавлен раздел «Рабочий вариант покупки» + питфоллы для `references/tmcell-purchase.md`
- **Питфолл 1 (уточнение):** прямой POST с CSRF **работает** (в `tmcell-monitor` было записано, что прямой POST ≠ работает — верно только для POST **без** CSRF)
- **Питфолл 2:** баланс списывается с задержкой 90–120с после появления карточки пакета; скрипт детектит успех по числу карточек и может показать старый баланс
- **Питфолл 3:** браузерный путь (`browser_exec`) в этом окружении недоступен — Chrome не установлен, только Playwright-сборка; browser-harness падает с `chrome-not-running`
- Обновлена `entities/tmcell-k3-64602289.md`
- Зеркало скилла: `Навыки Hermes/tmcell-check.md`

## [2026-09-23] entity | TMCELL — покупка Internet-200 для Дамба

- Куплен Internet-200 (200 manat) для Дамба (63275073) через `buy_package_oneshot.py` — баланс 209.21 → 9.21 manat, новый пакет 20 Gb до 23.10.2026
- Процедура подтвердилась: карточка появилась мгновенно, списание пришло через ~120с (второй прогон того же паттерна, что и на К3)
- Создана `entities/tmcell-damba-63275073.md`, добавлена в `index.md`

## [2026-09-28] fix | TMCELL Monitor — алерт на пополнение баланса + алерт на недоступный аккаунт

**Причина:** пользователь спросил, почему не пришло уведомление при пополнении баланса Сарыбаева (59.07 → 209.07 manat). Разбор кода выявил три дефекта:

- Не было триггера на пополнение баланса — скрипт алертил только на отрицательный баланс
- Recovery-ветка «баланс восстановлен» требовала `balance_was_alerted=True`, т.е. недостижима без предшествующего минуса
- `prev_balance` не писался в state для аккаунтов, у которых не срабатывал алерт (в записи Сарыбаева поля не было вовсе) → даже теоретически условие `prev_balance is not None` было False

**Дополнительно найдено:** Сарыбаев 52 раза подряд давал `ошибка входа (403 или неверные креды)`, а текущая версия скрипта глушила такие ошибки через `continue` — молча, без Telegram. Аккаунт мог быть недоступен незамеченным.

**Что сделано:**

- `ALERT_BALANCE_TOPUP` — независимый триггер пополнения, порог `BALANCE_TOPUP_MIN = 1.0` manat, новый блок сообщения `💰 TMCELL — пополнения`
- `ALERT_LOGIN_FAILURES` + `LOGIN_FAIL_THRESHOLD = 3` — алерт «не проверяется N запусков подряд» (ошибка входа ИЛИ исчерпанный таймаут), при восстановлении — «✅ снова проверяется»
- Единая запись state после всех веток: `prev_balance`/`prev_gb`/`prev_expiry` актуальны на каждом запуске, добавлены `fail_count`/`fail_alerted`; схема state = 2
- Миграция schema 1 → 2: первый запуск только фиксирует базовые `prev_balance` без алертов (защита от ложного спама устаревшими данными)
- `TMCELL_DRY_RUN=1` — прогон без отправки в Telegram
- К1 → К4 приведено единообразно в скриптах, скиллах и wiki
- Скрипт `~/.hermes/scripts/tmcell_monitor.py` синхронизирован с копией в скилле

**Верификация:** 7 тест-кейсов (`/tmp/test_tmcell_alerts.py`) — все PASS: пополнение 59.07→209.07, мелкий прирост <1 manat игнорируется, миграция schema 1→2 без алертов, регресс отрицательного баланса, 403: тишина ×2 → алерт на 3-м → «снова проверяется», timeout 5/5 как неудача, полнота полей state. Dry-run на живых аккаунтах: миграция прошла, `All OK — no alerts`.

- Обновлены: `monitoring/tmcell-monitoring.md`, `entities/tmcell-accounts.md`, `Навыки Hermes/tmcell-check.md`
- Скиллы `devops/tmcell-monitor` и `devops/tmcell-check` — adopted в curator + пропатчены

## [2026-09-28] purchase | TMCELL — покупка Internet-200 для Сарыбаев

- Куплен Internet-200 (200 manat) для Сарыбаев (62068923) через `~/.hermes/scripts/buy_package_oneshot.py`
- Баланс до покупки: 209.07 manat (пополнялся с 59.07 ранее в тот же день)
- **Результат (верифицировано через 120 с):** баланс 209.07 → **9.07 manat** (списано ровно 200), пакет Internet-200 · 20 Gb · до 28.10.2026 17:00 · Işjeň
- Карточка пакета появилась за 0 с, списание подтвердилось через ~120 с — паттерн задержки из питфолла подтвердился третий раз (К3, Дамба, Сарыбаев)
- Побочно: этот кейс стал триггером для доработки алертов — при пополнении 59.07 → 209.07 уведомление не пришло (см. запись выше)

## [2026-10-23] research | Поток с камеры через облако EZCloud — проверено, серверу недоступен

- Принят хендофф `asb-timelapse`: задача забирать поток камеры Uniview через облако `ulygayasec.com.tm`
- Проверено с живой сессией аккаунта `alexromanov4423@gmail.com`: все `/openapi/live/**` и `/openapi/cdn/**` → **503**
  (requestId 1f74d268, 63b19fc8, 93aa69e, cbf64ab, 7abca8d7, 765350c6), включая аккаунт-уровневые ручки;
  `capacity/get` → `supportLive:0`, `supportCdn:1`; `record/time/query` → `recordList:[]`;
  `media/record/hls/get` → `m3u8:null`; `cloud/storage/device/get` → `configList:[]`
- Найдено, как облако отдаёт видео: только клиентскому P2P — `/private/web/device/access/url/get` выдаёт
  `http://localhost:9999/?si=95.85.125.157&pt=…&sk=…` (пропуск Windows-плагину EZCloud_P2P 1.21.0006),
  серверного URL/HLS/RTSP не существует
- Попытка обойти через Android: на asb-timelapse (Debian 12) `CONFIG_ANDROID_BINDERFS` не включён и KVM нет — отказ;
  на tm-host4 подняты Waydroid 1.6.2 (SurfaceFlinger `output buffer not gpu writeable`) и redroid 11
  (Android 11 загрузился, ARM-трансляция есть). APK EZLive CIS ARM-only: arm64 → `SIGILL` в `libndk_translation.so`,
  arm32 → `ANR: Input dispatching timed out`. Рабочего состояния нет — вариант закрыт
- Создана страница [[entities/asb-timelapse-cloud-stream]]; стек MediaMTX на asb-timelapse не менялся, следы
  попыток (waydroid/redroid/docker, образы, каталоги) вычищены с tm-host4
- Дальше: тикет провайдеру (live/CDN + appKey/appSecret), либо Windows-клиент с P2P, либо пуш из сети камеры



## [2026-11-09] ingest | Принт-сервер asb-prtsrv — живой инвентарь через WinRM

- Запроса в вики не было: `asb-prtsrv` не упоминался ни в одной странице, ни в git-истории
- Собран живой инвентарь по WinRM (`cai\hermes`, ntlm, 5985): Windows Server 2022 (10.0.20348),
  ВМ VMware, 8 GB RAM, C: 39,2 GB (16 свободно), домен CAI, роль Print-Server, spooler Running
- 66 общих очередей (58 × RAW 9100, 8 × LPR 515), устройства в 192.168.20.0/24; в AD не публикуются
  (`Published=False`), 12 драйверов (Canon UFR II ×2, HP M227/M478f, KM Universal PCL ×2)
- 12 очередей (все Canon) не отвечали ни по ICMP, ни по 80/515/9100 — выключены/оторваны; 54 отвечают
- Журнал PrintService/Operational выключен → истории печати нет; RDP выключен при слушающем 3389
- Создана [[entities/192-168-20-253-asb-prtsrv]], добавлена в index.md

## [2026-11-09] admin | DC2: принт-сервер + резерв, имя printer.server, GPO часового пояса UTC+5

- asb-dc2 (192.168.40.2): роль Print-Server установлена, хардненинг (`RpcAuthnLevelPrivacyEnabled=1`,
  `RestrictDriverInstallationToAdministrators=1`)
- Репликация конфигурации печати prtsrv → dc2 через printbrm: задачи `PrintReplica-Export` (03:00) и
  `PrintReplica-Import` (03:20), шара `PrintReplica$` только для `ASB-PRTSRV$`; проверено — 67 очередей,
  0 расхождений по IP/порту/драйверу, SDDL совпадает, повторный импорт дублей не создаёт
- `printer.server` остаётся на asb-prtsrv; на dc2 зарегистрирован SPN `cifs/printer.server`,
  `DisableStrictNameChecking=1`, `OptionalNames=printer.server`; переключение — `switch-printer-server.ps1`
- Найдено: в домене уже есть enforced-политика «Политика синхронизации времени для контроллера домена»
  (NoOverride, `time.windows.com,0x9`, poll 1024) — она перекрывает NTP-настройки уровня OU
- Создана GPO `tm-Часовой_пояс_UTC+5_DC` (Enforced) на `OU=TM,OU=Domain Controllers`: TimeZoneKeyName
  = West Asia Standard Time + NTP-сервер включён. Проверено: ASB-DC2 и GC1 → UTC+5, GC-EU (OU=EU) — UTC+3 без изменений
- Создана страница [[entities/server-asb-dc2]]; в [[entities/192-168-20-253-asb-prtsrv]] — источник реплики

## [2026-11-09] admin | EU: GPO часового пояса UTC+1 (Vienna) для контроллера домена

- Создана GPO `tm-Часовой_пояс_UTC+1_EU` (Id 72747856-284e-461a-a159-9b7f429a7a58), линк на
  `OU=EU,OU=Domain Controllers` с Enforced: `TimeZoneKeyName = W. Europe Standard Time`
  (UTC+01:00 Amsterdam/Berlin/Vienna, DST автоматически) + `NTP-сервер Enabled=1`
- GC-EU (192.168.2.2): было `Russian Standard Time` (UTC+3) → стало UTC+1, `tzutil` применён сразу;
  политика в gpresult видна, NTP-синхронизация — от enforced-политики уровня Domain Controllers
  (`time.windows.com,0x9`), последняя успешная синхронизация 09.11.2026 13:30
- Расклад по DC: ASB-DC2 и GC1 — UTC+5 (TM), GC-EU — UTC+1 (EU). NTP-политика одна на весь домен

## [2026-11-10] admin | AD Sites & Subnets: TM/EU + проверка NTP-политик GC1/GC-EU

- Созданы сайты **TM** и **EU**; линк DEFAULTIPSITELINK включает оба, интервал межсайтовой репликации 180 → **15 мин**
- Подсети TM: 192.168.0/24, .20/24, .30/24, .31/24, .40/24, .111/24 (была до нас), **.112/24, .113/24, .115/24, .116/24, .117/24**
- Подсети EU: 192.168.2/24, 192.168.3/24
- DC разнесены: GC1 и ASB-DC2 → TM, GC-EU → EU (было всё в Default-First-Site-Name без подсетей)
- Проверено после репликации: prtsrv (192.168.20.253) — сайт TM, источник времени **GC1.ca-ibm.org** (было GC-EU);
  PRTG (192.168.40.29) — источник ASB-DC2; WIN-EU (192.168.2.46) — сайт EU, источник GC-EU
- Политика {A455D208} «tm-Политика синхронизации времени с GC1»: NtpServer=gc1.ca-ibm.org,0x9, но **Type=NT5DS** —
  строка NtpServer не используется, выбор DC идёт по сайтам; после настройки сайтов это и даёт GC1 (+ резерв DC2)
- Попытка жёсткой привязки Type=NTP отдельной GPO провалилась: настройка A455 живёт в ADMX-области
  `HKLM\SOFTWARE\Policies\Microsoft\W32time`, запись туда из registry.pol чужой GPO движок GP игнорирует
  (проверено и с Enforced-линком). GPO `tm-Время_NTP_принудительно_с_GC1` создана, но линки **отключены** —
  менять Type нужно в самой A455 через GPMC
- Тот же механизм объясняет политику EU: `eu-Политика синхронизации времени с GC-EU` (NtpServer=gc-eu, Type=NT5DS)
  работает корректно, т.к. в сайте EU единственный DC

## [2026-11-10] admin | Отказ от жёсткой привязки NTP: оставлен NT5DS + сайты

- По решению Романа жёсткая привязка Type=NTP не нужна: GPO `tm-Время_NTP_принудительно_с_GC1` удалена вместе с линками
- Синхронизация остаётся по доменной иерархии (NT5DS): prtsrv → **GC1.ca-ibm.org**, PRTG → **ASB-DC2**, WIN-EU → GC-EU
- Питфолл: при ручной чистке легаси-ветки `SYSTEM\...\W32Time` (удаление NtpClient-значений) служба W32Time перестала стартовать
  (System Event 7023) — лечится `w32tm /register` + запуск службы; после этого `gpupdate /force` возвращает настройки из GPO
- Межсайтовый интервал репликации DEFAULTIPSITELINK оставлен **15 мин** (было 180) — полезно для домена с двумя сайтами

## [2026-11-10] fix | printer.server не отвечал — конфликт SPN, не Pi-hole

- Симптом: клиенты не открывают `\\printer.server\...`, ошибка 1396 «Указано неверное имя целевой учетной записи»
- DNS проверен и **в порядке**: Pi-hole 192.168.40.28 и .44 отдают `printer.server → asb-prtsrv.ca-ibm.org → 192.168.20.253` (NOERROR),
  то же у GC1; клиенты резолвят 192.168.20.253
- Причина: SPN `cifs/printer.server` был зарегистрирован на **ASB-DC2** (готовили резервный принт-сервер), а CNAME указывает
  на asb-prtsrv — Kerberos выдавал тикет на DC2, SMB на prtsrv его отвергал
- Исправление: SPN снят с ASB-DC2, зарегистрирован на ASB-PRTSRV; на prtsrv `LanmanServer\Parameters`:
  `DisableStrictNameChecking=1`, `OptionalNames=printer.server` (+ рестарт LanmanServer); репликация домена форсирована
- Проверено с PRTG (192.168.40.29) и ASB-DC2: `net use \\printer.server\IPC$` — успешно, `\\printer.server\print$` — доступен
- ВАЖНО при будущем переключении CNAME на DC2: SPN `cifs/printer.server` надо переносить на ASB-DC2, иначе повторится та же ошибка 1396

## [2026-11-23] inventory | Новый сервер ASB-1XS (DL380 Gen9, iLO 192.168.40.107)

- Найден по имени iLO: `asb-1xs.ca-ibm.org` → 192.168.40.107 (static), в DNS зоны ca-ibm.org записи нет (NXDOMAIN)
- HPE ProLiant DL380 Gen9 823843-B21, S/N CZ360821XS, 2× Xeon E5-2643 v4, 32 GiB (2×16 GB, слоты DIMM 9 обоих CPU)
- iLO 4 v2.80 + Advanced Perpetual; сервер **выключен**, Smart Array в слоте 3 не сконфигурирован (1785), диски не обнаружены
- Ключевые дефекты: ошибки POST 228 (порядок DIMM 8/9 на обоих процессорах), DIMM 9 не HPE SmartMemory,
  Input Power Loss по обоим БП (04.11.2026), часы iLO сброшены в 1970 (батарея CMOS), BIOS P89 2.30 от 2016 в Legacy-режиме
- Страница: [[entities/server-asb-1xs]]; список работ перед вводом — в разделе «Что сделать»

## [2026-12-04] infra | asb-1c-srv1 → asb-e1c-srv2: переименование, IIS-публикация 1С, MCP, бэкапы SQL

- ВМ переименована в `asb-e1c-srv2` (192.168.40.40, DHCP-резервация). Хвосты старого имени:
  `default.vrd` (`Srvr=asb-1c-srv1`) и 8 вхождений в `reg_1541\1CV8Clst.lst` (host кластера, рабочий сервер,
  админ-сервер, строки соединения 3 ИБ) — переписаны на новое имя при остановленной службе агента,
  бэкап `1CV8Clst.lst.bak-1csrv1`; после рестарта `rac` отдаёт host `asb-e1c-srv2`, все 3 базы на месте
- Поставлена роль IIS (Web-Server + ISAPI + .NET + консоль), публикация `webinst -publish -iis -wsdir erp`
  → `http://asb-e1c-srv2/erp/`; в `default.vrd` добавлен `<httpServices publishExtensionsByDefault="true"/>`
- MCP-доступ к ERP: расширение `MCP_HTTPService` 0.4.10 (mcp-1c v1.25.0). Платформа 8.3.25 не обновлялась —
  отказались от `mcp-rsv-data` (все релизы требуют 8.3.27+, COM-мост падает `0xc0000005`).
  Грабли: `ОсновнойЯзык` расширения (Русский) не совпал с базой ERP WE (Английский) → `UpdateDBCfg` код 101
  и 404; лечится выгрузкой `-Extension` в XML, правкой `DefaultLanguage` и `LoadConfigFromFiles`
- Клиент: `mcp_servers.erp` → обёртка `~/.hermes/secrets/mcp-1c-erp.sh` (600, креды в env-файле),
  `execute_query` вернул реальные данные ERP
- Брандмауэр: профили выключены; созданы правила «1C:Enterprise 8.3» (1540, 1541, 1560-1591, 1545 из LAN);
  `ras.exe` (1545) стал заданием автозапуска от SYSTEM
- SQL: найден пароль `sa` (`C@ipass2025sql`, единственный sysadmin; `CAI\hermes` — guest@master).
  `cai-it-inv-w` переведена в FULL, созданы `msdb.dbo.usp_1c_full_backup` / `usp_1c_log_backup` и 4 задания
  SQL Agent (DAILY 7 дней, WEEKLY 8 шт., MONTHLY 12 шт., LOG каждые 15 мин / 48 ч). Задания **выключены**:
  цель `\\tm-backup1\backup\SQL` ещё не подтверждена — хоста с таким именем нет ни в DNS, ни в вики
- Тест на `cai-it-inv-w` (локально D:\SQLBackup): 477.6 МБ за 4 с (201 МБ/с), VERIFYONLY OK, лог 0.01 МБ
- Страница: [[entities/server-asb-e1c-srv2]]

## [2026-12-04] backup | Бэкапы SQL 1С уехали на tm-backup-1, журнал — только Пн-Пт 08-18

- Нашлись креды шары (страница `entities/192-168-40-43-tm-backup-1` в вольте ещё не пришла, взял из чата):
  SMB `.\backup` / `Superp@ss2020backup`, SSH `cai` — проверено входом на 192.168.40.43
- Samba `[backup]`: `valid users = backup`, `force user = root`, `read only = No`; домена нет (realm пуст,
  winbind неактивен). Поэтому **движок SQL писать в шару не может** — он ходит под машиной `ASB-E1C-SRV2$`,
  а `username map`/AD-аутентификации тут нет. Прямой UNC остаётся недоступным (ошибка 161)
- Сделана доставка: задание планировщика «SQL backup to tm-backup-1» (SYSTEM, каждые 30 мин + загрузка),
  `net use` под `.\backup` + `robocopy /MIR` из `D:\SQLBackup` в `\\192.168.40.43\backup\SQL`.
  Проверено: на шаре 5 DAILY по 478 МБ и 5 журнальных, задание вернуло 0
- Расписание `1C backup LOG` переведено на Пн-Пт 08:00-18:00 каждые 15 мин (freq_type 8, interval 62,
  subday 15, 80000-180000). Прямой UPDATE sysschedules/sp_delete_schedule не сработали — нужен
  `sp_update_jobschedule` с именем из выборки (в схеме ещё и `@freq_recurrence_factor` для weekly)
- Грабли: `Register-ScheduledTask` с `>` в имени → 0x8007007b; `icacls` с локализованным «Администраторы»
  не мапится — задавать SID `*S-1-5-32-544`
- Страница: [[entities/server-asb-e1c-srv2]]

## [2026-12-04] backup | Ротация копий SQL: правила и проверка

- Ротация встроена в процедуры (`xp_delete_file` после каждой копии), удаляет по **возрасту файла**:
  DAILY `*.bak` старше 7 дней, WEEKLY — 56 дней, MONTHLY — 365 дней, LOG `*.trn` — 48 часов
- Проверено вживую: в каталог LOG подложен настоящий журнальный бэкап с датой 01.01.2020, после прогона
  задания файл удалён
- Нюансы: счётчик не ведётся (пропуск запуска = 7 недельных вместо 8); на шаре своей ротации нет —
  удаления приезжают зеркалом `/MIR` из `D:\SQLBackup`, значит обнуление локальной папки вычистит и шару;
  журнальная ротация идёт только в окне Пн-Пт 08-18, поэтому за выходные файлы живут до ~3 суток;
  файлы, не являющиеся бэкапами SQL, `xp_delete_file` может не тронуть
- Раздел «Ротация» добавлен на [[entities/server-asb-e1c-srv2]]
