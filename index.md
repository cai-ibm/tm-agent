# Wiki Index

> Каталог страниц. Каждая страница вики — с ссылкой и кратким описанием.
> Читать первым при любом query.
> Обновлено: 2026-12-23 | Всего страниц: 275

## Entities

- [[asb-rds-e1c-remote-access]] — 🔒 **Удалённый доступ asb-rds-e1c (DMZ, VLAN 101) — настройки безопасности** (18.12.2026): цепочка клиент → CHR-HZ-01 `94.130.51.188:3389` dst-nat (White list) → OSPF/wg → Router.asb.b2 `192.168.101.254` mangle `asb-rds-e1c` → table4-HZ → CHR; firewall Proxmox `cluster.fw`/`102.fw` (ipset'ы dc/dns/e1c/smb/broker, policy_out DROP, ipfilter 192.168.101.10, macfilter), правила OUT/IN; грабли 18.12: порядок mangle (185.10.45.0/24 → SL4 перехватывал SYN-ACK) и vlan101 в LAN list; открыто: policy_in ACCEPT → вернуть DROP, TZ UTC+3
- [[codex-reestr-dostupov]] — 🗝 **Единый реестр доступов** `git.ca-ibm.org/cai/codex` (12.12.2026): 59 хостов + 42 сервиса с учётками, `inventory.yaml` для агентов, `ACCESS-MATRIX.md` одной таблицей, `networks.md` с картой домен→IP; собрано из памяти агента и этой вики
- [[password-rotation-2026-12-15]] — 🔑 **Реестр ротации паролей после инцидента Babuk (15.12.2026)**: `CAI\hermes`, `CAI\veeam` (Domain Admins), `hermes` на CCR2004, `cai` на tm-backup-1 — что заменено, чем проверено, что сломается; значения только в `~/.hermes/secrets/` (600), очередь: `sobolevrv`/`y.matsera`/`n8n`, `prtg`/`hikcentral`/`esxi`, `krbtgt`
- [[192-168-50-240-icx6610]] — 🟢 **ICX6610-48-HPOE** (192.168.50.240, площадка 50.x): FastIron 08.0.30u (final), стек выключен; 26.11.2026 — **анлок 10G**: серийник/LID переведён на community (`2ax5o2jk68e`/`H4CKTH3PLN8`, родной S/N `BXK2514K006` сохранён), лицензии 10G-POD(8)/ADV/MACSEC Active по TFTP, передние SFP-порты `1/3/1-8` переведены в `speed-duplex 10g-full`, `write mem` сделан; 19.12.2026: `ip dhcp-client disable` — L3-порт 1/3/6 получал 192.168.30.x у DHCP и ломал egress у asb-07d
- [[192-168-40-8-asb-1xs]] — 🟢 **новый гипервизор Proxmox VE 9.2.32**, узел `asb-1xs` (кластер `asb`, 1 узел) на HP ProLiant **DL380 Gen9** (S/N `CZ360821XS`, P840): 2×Xeon E5-2643 v4/24 потока, 125 ГиБ, RAID1 953 ГБ (SSD) + RAID6 21.8 ТБ (10×3 ТБ SAS); iLO `192.168.40.107`. 25.11.2026: **подключён в Prometheus** по схеме `asb-ocj` (node_exporter 1.9.0 + `pve-metrics-exporter.py` → `kvm_vm_*`/`lxc_container_*`, job `asb-1xs`, `up=1`) + дашборд `ahjdxd` переведён на переменную `$host`; 26.11: RAID6 инициализировался (01:07 OK) → VG `data` 21.83 ТБ + thin pool `thin` 21.30 ТБ, `data-thin` **active**, ВМ 100 `asb-1xs-veeam-worker` (Linux, 6 vCPU/6 ГиБ) **загрузилась** с этого хранилища, ВМ 110 `asb-1c-srv1` (8 vCPU/98 ГиБ) на `local-lvm`
- [[192-168-40-46-minio]] — 🟢 **S3-хранилище MinIO** в LXC 201 на `asb-1xs`: Debian 13, 2 vCPU/2 ГиБ, данные — том `data/lv_s3` (XFS 2,0 ТБ) через bind-mount `/srv/s3`→`/data`; API `:9000`, консоль `:9001`, версия RELEASE.2025-09-07 (последний community-релиз — проект закрыт, обновлений не будет)
- [[entities/server-asb-214]] — 🟢 **HP DL380 Gen9** (S/N `CZ36082214`), iLO 4 v2.80 на **192.168.40.106**, хост **192.168.40.7** (`asb-214.ca-ibm.org`): 2× Xeon E5-2690 v4 (56 потоков), 64 ГиБ, P840 + RAID1 237 ГБ (2× Acer SSD), 2 БП OK; 14.12.2026 **BIOS P89 2.30 → 3.40 прошит через iLO 4 `Managers/1/UpdateService/InstallFromURI`** (лицензия Standard, хост включён, без SPP/ОС); PVE 9.2→**9.3.1** (ядро 7.0.14-33-pve) с USB-флешки (Virtual Media недоступна без Advanced); при установке был подключён в кластер `asb` (2 узла без QDevice) и **сразу выведен** — кластер снова одиночный

- [[192-168-40-106-proxmox-cisco]] — 🟢 **новый гипервизор Proxmox VE 9.2.24** на Cisco UCS C200 M2 (S/N `QCI1621A17R`), 30.10.2026: инвентаризация, SSH-ключ `proxmox-cisco_ed25519`, починка apt (enterprise-репы без подписки → 401, отключены), `full-upgrade` 191 пакет + reboot в ядро 7.0.14-26; 2×Xeon E5620/16 vCPU, 32 ГБ, RAID1 из 2×SSD Acer RE100; **хранилища объединены в одно `local`** (`lvremove` пустого thin pool → root 228 ГиБ, одна папка `/var/lib/vz` для дисков/ISO/бэкапов; LXC-снапшоты при этом недоступны); гостей нет, назначение не задано; 31.10.2026: DR-реплики CHR `CHR.DHCP` (201) и `CHR.CAPsMAN` (202) работают по таймеру `pve-esxi-replica.timer` (02:30, проверены загрузкой консоли); ISO-склад для внешних образов не подключён — вопрос открыт (NFS/SMB/URL)

- [[pg-core-postgresql]] — 🟢 **БД консолидированы на `hz-db-core` 192.168.2.100 (PostgreSQL 17.11, PGDATA `/dev/sdb1`), 27–28.10.2026** (ESXi id 30, Ubuntu 24.04.2, 4 vCPU/16 ГБ; доступ `ssh -i hz-db-core_ed25519 cai@192.168.2.100`, sudo с паролем): scanopy 12 МБ, paperless 15 МБ, openconstructionerp (`openestimate`) 323 МБ, twenty 16 МБ — роли перенесены SCRAM-хешами, приложениям менялся только хост. **28.10.2026 старые контейнеры БД (scanopy-postgres-1, paperless-db-1, openconstructionerp-postgres-1, supabase-db) остановлены и удалены после проверки приложений, тома/каталоги данных сохранены**; **08.11.2026 старые данные БД удалены (2,4 ГБ: scanopy_postgres_data, espocrm_espocrm-db, /opt/paperless/db, openconstructionerp_pg_data, ~/supabase), осиротевшие тома убраны из compose**; сервис БД отключён в compose (`*.bak-20261028`). Плюс: Veeam-джоба с app-aware + лог-бэкапом, логические `pg_dump` 01:30, дашборд Grafana `hz-db-core`, mysqld_exporter для Espo. Открыто: DNS `hz-db-core.ca-ibm.org`, Backup Copy в S3, алерты

- [[bw-ca-ibm-org]] — Vaultwarden (менеджер паролей) на **https://bw.ca-ibm.org**: hermes-host 192.168.2.34:8087 + NPM hz-host1 (proxy host 19, LE cert 33), 1.37.4, SQLite, SMTP-релей, бэкап 7 дней; развёрнут 24.10.2026, сквозная проверка (регистрация, логин, WS 101) пройдена
- [[inventar-infrastruktury-grafana]] — Инвентарь инфраструктуры в Grafana: коллектор (docker inspect + systemctl show + ss + nsenter) → Postgres `inventory-db` → дашборд `/d/infra-inventory`; **выведен из эксплуатации 26.10.2026** (дашборды, datasource, БД, таймер, скрипты и ключ сбора удалены, бэкап `/home/cai/inventory-cmdb-backup-2026-10-26/`); архивный раздел про Scanopy в той же заметке актуален
- [[aiib-baku-metro]] — AIIB: Baku Metro Expansion (Phase I Approved, Phase II Proposed); 21.10.2026 — Amendment No. 2 к SPN CW-01: дедлайн подачи тендеров сдвинут 26.10 → **03.11.2026**; монитор v6 с diff-отчётом
- [[Инвентаризация/cai-main-b2-tm]] — Сервер виртуализации (QEMU/KVM, LXC, Docker), 7 VM + 11 LXC (проверено 20.10.2026)
- [[inventory/tm-host3]] — 🟢 **tm-host3 (192.168.40.13)**: инвентаризация 04.12.2026 — 8 vCPU/23 ГиБ/145 ГБ (68 %), 15 контейнеров все Up, прод Paperless на форке `c63808a`, 55 документов/142 учётки, синк учёток `skipped=92`; риски: **открытый Docker API на :2375** (socat, весь 192.168.0.0/16), **нет бэкапов прода**, песочница :8001 по HTTP
- [[192-168-30-23-scan-server2]] — LXC scan-server2 (192.168.30.23) на asb-0cj: приём сканов по FTP, раскладка по SMB-шарам, POST в 1С; 20.10.2026 — разобран завал файлов в `/mnt/omts.orders` (NameError `event_info` в `move_to_backup`)
- [[claude-code-container]] — Docker-контейнер Claude Code CLI на hermes-eu
- [[prtg-ca-ibm-org]] — PRTG Network Monitor (192.168.40.29, ВМ 73): мониторинг всей инфраструктуры; 14.10.2026 **перенесён с SMR на SSD со сжатием диска 500 → 100 ГиБ** (C: расширен до 99.4 ГиБ), веб :80 → https :7660
- [[192-168-2-39-coolify-wordpress]] — coolify(wordpress) (192.168.2.39): Coolify, WordPress
- [[192-168-2-2-dc]] — Domain Controller (AD, домен cai), полный аудит 26.06.2026 + аудит политик 03.08.2026; 15.09: починен dc-audit-shipper + Security-лог (Circular); 01.10: **стандарт ведения AD v3.0** (реестр регионов TM/UZ/KZ/EU, правила имён компьютеров/групп/GPO); 14.10: проверена репликация AD — отказов нет, форс-синхронизация проходит в обе стороны, SYSVOL идентичен (все 5 FSMO на этом DC)
- [[192-168-30-9-gc1]] — GC1 (192.168.30.9): Windows Server 2022, DC/DNS зоны ca-ibm.org (второй DC — gc-eu 192.168.2.2), LDAP-сервер для BookStack; 14.10.2026: несколько часов лежал (stale-кэш на Pi-hole, нерабочий LDAP BookStack) — **поднят 05:47 UTC, возвращён первым таргетом форварда зоны**; репликация с GC-EU после подъёма проверена — 0 отказов; 14.10 (вечер): разобран план переименования DC `gc1` → `asb-ad1` — не выполнен (нужна доменная админка); вручную потребуются цель DFS-неймспейса `\\ca-ibm.org\tm-public` и 3 сертификата с SAN `GC1.ca-ibm.org`; попутно выяснено: на GC1 поднят **NPS (IAS)**, RADIUS на MikroTik CCR смотрит на него по IP; **14.10 (вечер): диск перенесён с SMR на SSD** — ВМ 63 → **72**, папка `gc1-ssd/`; `uuid.bios`, MAC и `ddb.uuid` диска сохранены, репликация после переезда — 0 отказов; старая папка 30.1 ГБ на SMR ждёт разрешения на снос
- [[192-168-2-45-veeam-bp-eu]] — Veeam Backup & Replication BP-EU (192.168.2.45): v13.0.1.180, REST API, 25 джобов
- [[192-168-2-22-hermes-host2]] — hermes-host2 (192.168.2.22): агент Hermes Руслана Сарыбаева, dashboard :9119; 01.10: восстановлен профиль srv-assist (EIO на rclone-маунте Storage Box) + **healthcheck-таймер rclone-маунтов** и лимит journald (400M); 26.10: перезапущены оба gateway (default висел с 25.09 на старом коде), 409-конфликта нет — у default нет платформ; диск 75 %
- [[dag01-recovery-2026-05-18]] — Восстановление DAG01 после потери кворума 18.05.2026
- [[doc-ca-ibm-org]] — Paperless-ngx: документооборот, OCR, хранение
- [[drawdb-ca-ibm-org]] — drawDB: онлайн-редактор ER-диаграмм и SQL-генератор (⚠️ удалён 21.08.2026)
- [[192-168-2-36-eu-sg-securitygateway]] — EU-SG: SecurityGateway 11.0.3, фильтрация почты, Let's Encrypt
- [[192-168-2-34-hermes-host]] — hermes-host (192.168.2.34): Hermes Agent, Supabase, NFS, Firecrawl; 02.09: диагностика белого экрана OpenJarvis UI :5173, сломанный CAMOFOX_URL в .env (фикс не применён); 04.09: OpenJarvis удалён, hermes update (chown через Docker), дашборд оповещений Grafana acvxwm; 10.09: RAM → 47 GiB, починка sudo, NFS отключён (fstab); 06.10: Grafana-уведомления — вернулись сообщения «ВОССТАНОВЛЕНО» (снят флаг `disableResolveMessage` у Telegram- и email-получателя); 01.11: **GitLab CE 19.5.1 → 19.5.3** (критический патч безопасности, бэкап 8 ГБ, простой 4 мин); 23.11: **GitLab CE 19.5.3 → 19.5.8** (критический патч, инстанс git.ca-ibm.org с внешней БД 192.168.2.100, бэкап 3.8 ГБ, простой 4 мин)
- [[94-102-123-7-hpsrv]] — hpsrv (94.102.123.7): новый сервер Hetzner, Docker, Node Exporter, cAdvisor; ✅ RAID5 восстановлен 12.08 [3/3], инцидент сети решён (dst-nat MikroTik); 26.08: перезапуск сервисов Hermes, контейнер hermes-agent остановлен (мёртвый токен), появился backrest :9898; GitLab фактически развёрнут на hermes-host; 28.08: Grafana-дашборд «Бэкапы (Backrest) и RAID5» + oplog exporter
- [[94-102-123-7-hpsrv-restore]] — Runbook восстановления hpsrv из restic-бэкапа (GitLab → БД → файлы → конфиги → hermes)
- [[169-58-40-89-vmi3450355]] — vmi3450355 (169.58.40.89): МаксБелый VPS, Ubuntu 24.04, Hermes Agent v0.18.2, SSH key-only
- [[94-130-51-150-eu-exsi]] — eu-exsi.server (94.130.51.150): ESXi 8.0.2 на Hetzner, сертификат от доменного CA
- [[185-10-45-85-ibt-atlex-vm-1]] — ibt-atlex-vm-1 (185.10.45.85): Firecrawl, Docker, мониторинг; 14.09: диск почищен (87% → 30.9%)
- [[185-10-45-86-ru-ibt-atlex-x-ray]] — ru-ibt-atlex-x-ray (185.10.45.86): панель 3x-ui v3.8.5 + Xray 26.9.9 на :37132 (30.09, чистая переустановка с 2.4.1); 🟢 UDP :40123 (WireGuard) открыт снаружи и рабочий (проверен хендшейком) — у клиента asb.b2 неверные ключи; 🔴 TCP :443 не проброшен; 01.10: **исходящий AmneziaWG `awg-ht2`** до HT2 поднят и подтверждён E2E (корень: в БД панели не было `xrayTemplateConfig`), ждёт routing-rule и IPv4-fix
- [[46-29-118-96-vdc356-vm-1]] — vdc356-vm-1 (46.29.118.96, до 06.11.2026 — 185.10.46.56): Ubuntu, Docker, мониторинг; iptables-файрвол (INPUT DROP + allowlist hpsrv/hermes-host/ht2-vpn) с 30.08; Amnezia WG туннель ↔ ht2-vpn (split-tunnel, только Telegram) с 09.09
- [[46-29-118-96-msk-f996]] — 🟢 **гипервизор Proxmox VE 9.2.25** (тот же IP 46.29.118.96, Москва/Plussigma): 12 CPU/62.7 ГиБ, ZFS, 1 VM (`vdc356-vm-1`) + 6 LXC (db-core, prefect, npm, gitlab, vpn-panel, avtoskop); 02.12.2026 подключён к мониторингу — `node_exporter` **:9101** (9100 занят DNAT на VM) + сборщик `kvm_vm_*`/`lxc_container_*` по cron, job `pve-msk-f996`, дашборд `msk-f996-pve` в папке RU; SSH `root` по ключу `msk-f996_ed25519`, файрвол — цепочка `HOST_ACCESS` через `/etc/network/if-up.d/zz-host-access`
- [[188-124-56-126-ht2-vpn]] — HT2: **30.09/2: 3x-ui обновлён 3.6.0 → 3.8.5** (без потери конфига, панель :2001 сохранена); **12 пиров AmneziaWG перенесены из контейнера `amnezia-awg2` в нативный инбаунд 3x-ui id=4 `in-30558-udp`** (клиентские конфиги не менялись — ключи/PSK/обфускация скопированы; проверено живым трафиком: `vdc-vm-1` 519 МБ, `Jadan-A` online); **актуальный состав инбаунда — 5 клиентов** (владелец удалил 7 в панели 30.09–01.10: CZ-belov, CZ-dragun-vf, CZ-vyazov-s, ru-hpsrv, vm-sr.ibtmos, vyazov-pc, hpsrv-wg); контейнеры `amnezia-xray` (был мёртвый) и `amnezia-awg2` удалены вместе с образами; **диск 90% → 72%** (884 МБ → 2,4 ГБ, задача с 22.08 закрыта: −444 МБ образ отката, −393 МБ backup-AmneziaVPN, −107 МБ старое ядро 6.8.0-139); исправлена ошибка вики от 27.09 (3x-ui — Docker, не systemd; `docker ps` на ht2 только через `sudo`); **03.10: загадка `sudo -n` закрыта** — правило NOPASSWD в `/etc/sudoers.d/cai-reboot` живо, но покрывает только `reboot`/`shutdown`/`systemctl reboot` (проверено `sudo -n -l`; ребут 02.10 прошёл чистым `sudo -n reboot`), задача владельцу снята), **04.10 00:00: плановый ребут ok** (`sudo -n systemctl reboot`, SSH назад ~30 с, новый `boot_id f32ba8fb`, панель :2001 → 200, 5 контейнеров up, диск 75%); **05.10 00:03: плановый ребут ok** — впервые чистым `sudo -n` (exit 0, SSH назад ~45 с, новый `boot_id 6548948b`, 0 сбойных юнитов, панель 200, 5 контейнеров up, диск 74%); **06.10 00:00: плановый ребут ok** (SSH назад ~10 с, новый `boot_id 970ee1df`, панель 200, 5 контейнеров up, диск 74%); **07.10 00:00: плановый ребут ok** (чистый `sudo -n reboot`, SSH назад ~20 с, новый `boot_id 09634f60`, панель 200, 5 контейнеров up, диск 75%); **08.10 00:00: плановый ребут ok** (`sudo -n` запросил пароль → `sudo -S shutdown`, SSH назад ~25 с, новый `boot_id 06106412`, панель 200, 5 контейнеров up, диск 75%); **09.10 00:00: плановый ребут ok** (SSH назад ~25 с, новый `boot_id dfdde7e4`, панель 200, диск 76%); **10.10: плановый ребут ok** (SSH назад ~20 с, новый `boot_id 41a71f10`, панель 200, 5 контейнеров up) — ⚠️ диск вырос с 76% до **81%** (6,7G/8,8G, свободно 1,7G; до алерта 85% ~4 п.п., нужна чистка docker/журналов); **11.10: плановый ребут ok** (SSH назад ~20 с, новый `boot_id a8722455`, панель 200, 5 контейнеров up; диск **81%** — как 10.10, без роста; ядро 6.8.0-146); **12–15.10: по одному плановому ребуту каждые сутки ok** (boot_id `3de3dca4` → `b1323fc3` → `61b7bd7c` → `1f0b114b`, 15.10 — чистым `sudo -n` без пароля; живой замер 15.10: `systemctl --failed` пусто, панель 200, диск 81% без роста); **16.10: плановый ребут ok** (новый `boot_id a30e2f35`, SSH назад ~30 с, ядро **6.8.0-147**, 5 контейнеров up — список снят через `sudo -S docker ps`); живой замер 16.10 20:00 +05: `journalctl --list-boots` — цепочка 08.10→16.10 без пропусков, `systemctl --failed` пусто, панель 200, диск **82 %**; **17.10: два boot за сутки** — плановый 00:00 ok и **незапланированный в 12:32 +05 без записи о штатном shutdown** (Prometheus: 1 отказ скрейпа из 289, длинного простоя не было), плюс **journald на хосте ослеп после планового ребута** — persistent-журнал пуст с 16.10 19:01, до починки разбирать по rsyslog; 22.10: плановый ребут ok (`boot_id d4bcc37b`, 5 контейнеров up, панель 200), диск 68% → **72%** — вернулись кэши apt (`lists` 204M); 27.10: плановый ребут ok, но `sudo -n` снова просит пароль — ребут через `sudo -S` со stdin, диск 73%
- [[91-228-218-110-vm177691]] — vm177691.xxvps.net (91.228.218.110): 🪦 старый VPS XXVPS (офлайн с 01.10.2026) — Docker, 3x-ui, SSH 55222 key-only; заменён на [[159-200-237-63-vm185155]]
- [[159-200-237-63-vm185155]] — vm185155.xxvps.net (159.200.237.63): 🆕 VPS XXVPS на Debian 13, **замена 91.228.218.110** (01.10.2026); SSH 55222 key-only (тот же ключ vm177691), sudo доустановлен, 3x-ui **v3.8.5 нативно (systemd)**, панель :2001 по корню (`adm`/`Superp@ss20203xui`) только с HZ1, UFW, fail2ban; **WG нативный инбаунд `in-51820-udp` (10.9.0.0/24, клиент asb.b2, живой трафик)**
- [[192-168-2-37-hz-host1]] — hz-host1 (192.168.2.37): n8n, NPM, OnlyOffice, Paperless
- [[meshcentral]] — 🆕 **MeshCentral 1.3.2** на hz-host1 (16.12.2026): self-hosted удалённый доступ/RMM, контейнер `meshcentral`, `127.0.0.1:4430` (в NPM пока не проброшен), закалка (plugins off, force2factor, sessionRecording, autoBackup), Web-RDP; чек-лист публикации через NPM
- [[nvr-telegram-notify]] — NVR → Telegram: события камер через n8n (поток, ноды, инцидент дублей 04.12.2026)
- [[94-130-51-161-hz1]] — hz1 (94.130.51.161): сервер n8n/NPM/Paperless/ОСERP; n8n **3.5.6** (апгрейд с 2.23.4 10.12.2026), бэкап и порядок откката
- [[192-168-2-31-hz-host2]] — hz-host2 (192.168.2.31): Twenty, Scanopy, Coolify Traefik
- ~~[[192-168-40-21-asb-timelapse]]~~ — **ВЫВЕДЕНА 01.12.2026** (VM удалена) asb-timelapse (192.168.40.21): сервер приёма видеопотока камеры Uniview 192.168.0.14 — MediaMTX v1.15.5 + ffmpeg нативно под systemd, H.264/WebRTC для браузера, HEVC-архив по SRT, кадры таймлапса; камера держит максимум 2-3 RTSP-сессии
- [[192-168-20-253-asb-prtsrv]] — ASB-PRTSRV (192.168.20.253): сервер печати домена, Windows Server 2022, 44 общие очереди (Canon/Konica/HP); 28.10.2026: подключение принтера по CNAME-алиасу `printer.server` не работало — виноват спулер (MS KB979602), включён `DnsOnWire=1` + строка в `hosts` сервера, проверено `rpcclient` (44 очереди по алиасу) и ✅ подтверждено с клиента; в заметке — чек-лист под готовящийся репликант сервера печати; 31.10.2026: VM перенесена с деградированного RAID5 (22 ТБ) на SSD-массив `asb-07d-raid-ssd` (vmid 76, 40 ГиБ flat), в заметке — рабочая процедура копирования для VM без CBT (dd чанками + `skip/seek`) и грабли
- [[ibt-files-nfs]] — NFS-шара 192.168.3.253:/IBT-files → /mnt/ibt-nfs (32T)
- [[interbudmontazh-ch]] — Сайт-портфолио Interbudmontazh на WordPress/Coolify
- [[interbudmontazh-com]] — Прод interbudmontazh.com (fozzy) + песочница: обзор, статус, эксплуатация; 07.10: AT+BL перенесены на прод (рубрик 48→32, журнальное оформление), 11.10 — переезд хостинга fozzy (78.140.140.218 → 78.140.185.135)
- [[interbudmontazh-com-access]] — 🔑 Доступы и секреты сайта (SSH, БД, Coolify-токен, лицензия ACF Pro)
- [[interbudmontazh-com-changelog]] — 📋 Журнал изменений сайта (аудит, песочница, обновления, инциденты)
- [[interbudmontazh-com-transfer]] — 🔁 Правила переноса песочница → прод (пошаговый тест с критериями)
- [[interbudmontazh-com-transfer-package]] — 📦 Пакет переноса AT+BL: состояние и результат (✅ перенесено на прод 07.10.2026)
- [[interbudmontazh-proekty-reestr]] — 🗂 Реестр «Проекты для сайта» (22 объекта, 19.10.2026): разложен по задачам GitHub — эпик PJ0 (#85), PJ1–PJ22 (#62–#83), материалы PJ23 (#84), метка `этап-7-проекты`
- [[interbudmontazh-mail-router-plan]] — 📧 План почтового маршрутизатора заявок: сайт → Twenty (CRM) → автоответы → перевод на 8 языков; движок — n8n (30.09.2026, ждёт решения по ящику приёма)
- [[interbudmontazh-com-backups]] — 💾 Правила и состояние бэкапов сайта (хранение: 14 дней + месячные копии 1-го числа); 21.10: снапшот `2026-10-21` ok (5/5 файлов, БД 2,3 МБ, uploads 725,3 МБ, прод занято 1 095 МБ), снимков 15 (`10-07…10-21`) + monthly 09/10, прод на новом хосте fozzy `78.140.185.135`
- [[interbudmontazh-com-tally-forms]] — 🧪 Формы Tally вместо Contact Form 7: проба снова в песочнице с 10.11.2026 (только RU; задачи T1–T7 = issues #54–#60); 14.10 откатывали, файл вернули без правок БД и темы; статус `active`
- [[interbudmontazh-com-ceo-audit]] — 📊 Аудит прода 24.09.2026 и план CEO-оптимизации: скорость (mobile 32, LCP 42,5 с), SEO (0/204 description), конверсия, юр. блок, безопасность; план A–E
- [[interbudmontazh-com-ceo-optimization]] — 🗂 **Доска задач CEO-оптимизации: 47 задач в GitHub Issues** — прогресс 18/47 (+AT #53 и BL #52 на проде 07.10, E6 #41 08.10). Каждый issue с метками, критерием приёмки и граблями
- [[mail-dkim-spf-auth]] — 🔐 SPF/DKIM исходящей почты (12.10.2026): кто реально подписывает (SecurityGateway), правило «селектор по конверту» и где подпись теряется; ключи SG сверены с DNS, `dkim1._domainkey.*` — сироты; панель Google «Требуется доработка» по ca-ibm.org
- [[domeny-i-registrator-namecheap]] — 🆕 **Инцидент 28–29.10.2026: NameCheap заблокировал аккаунт (fraud) → `ca-ibm.org`, `cai-ibm.com`, `techbau.org` в `clientHold`** с 28.10 21:07 UTC — домены исчезли из зон (NXDOMAIN с 4 резолверов), входящая почта на `@ca-ibm.org` встала; зона в Cloudflare цела, Exchange и исходящая через шлюз здоровы. Разблокировка — только через `security@namecheap.com` + форма верификации личности. Попутно: MX `interbudmontazh.ch` переведён с нерезолвящегося `mail.ca-ibm.org` на `mail.interbudmontazh.ch` (A `94.130.51.188`, DNS only) — проверено снаружи 29.10 20:00
- [[mail-ca-ibm-org]] — Exchange Server 2019 CU15 (MAIL-SRV1), standalone, прямой NAT, hardening; 08.09: мониторинг почтового трафика (exch-exporter :9360, дашборд Grafana arqbrr); 10.09: фильтр по IP источника SMTP (дашборд v10); 15.09: алерт 421 переведён на exchange_smtp_errors_by_ip_total; 10.10: крон-проверка автообновления сертификата штатно (задача 09.10 23:00 → `LastTaskResult=0`, маркер `DONE`, NAT-14 закрыто), серт `D32DBCB5` до 17.11.2026, окно продления с 13.10 → след. прогон 16.10
- [[mail-srv1-incident-2026-10-15]] — 🚨 Инцидент 15.10.2026: OWA «MailboxOfflineException» + остановка доставки; корень — собственное имя сервера резолвилось в `::1` (IPv6-приоритет), `MapiExceptionNetworkError 0x80040115`; вылечено приоритетом IPv4 + перезагрузкой сервера; после — база смонтирована, доставка и OWA работают, планировщик ожил
- [[mail-srv2-decommission-checklist]] — 📋 Чек-лист вывода MAIL-SRV2 из организации Exchange: серверный объект с поддеревом из 44 объектов + база `DB02` (в ней только служебные ящики, пользовательских данных нет — 216 ящиков в базе MAIL-SRV1); требует доменного админа
- [[192-168-100-254-mikrotik]] — MikroTik RouterOS 7.24.2 (CCR2004-16G-2S+), основной шлюз
- [[192-168-2-1-chr-hz-01]] — CHR-HZ-01 (192.168.2.1): MikroTik **CHR** (VMware, RouterOS 7.24.2) — шлюз отделения 192.168.2.0/24 (публ. 94.130.51.188); wg-asb.b2 (в Ашхабад), L2TP/IPsec-сервер для QNAP-NAS, dst-nat Exchange/SG/RDP
- [[ocerp-ca-ibm-org]] — OpenConstructionERP: тестовая **v18.5.0** на hz-host1:3002 (обновлена 12.10.2026 с v15.2.0; бэкап БД 73 МБ, health ok, 195/195 модулей), демо для партнёра
- [[openconstructionerp-repo]] — разбор кода OpenConstructionERP v19.0.0: 225 модулей / 851 таблица / 457 миграций, single-tenant, порядок внедрения, ответственные (Artem Boiko / DataDrivenConstruction)
- [[onlyoffice-docx-readonly]] — OnlyOffice .docx read-only: редактор не активируется
- [[paperclip]] — Paperclip (control plane для AI-агентов) на hermes-eu: перенесён из Docker на хост 03.09, :3100, systemd-юнит в fail-loop (незакрытый хвост)
- [[pki-ca-ibm-org]] — Двухуровневая PKI: Root-CA + Issue-CA, OCSP
- [[qnap-ts-832px]] — QNAP TS-832PX (Вена, за NAT): ARM/AL324, L2TP/IPsec-клиент к 192.168.2.1 (172.16.1.2); асимметрия скорости us→NAS ~10 МБ/с vs NAS→us ~1.3 МБ/с
- [[192-168-2-31-scanopy]] — Scanopy: автоматическая документация сети (L2/L3/Workloads/Apps); 01.11: **0.19.1 → 0.19.5** (теги запинены, API-пути переехали в `/discoveries/*`), разобрано почему контейнер GitLab в модели называется `SSH` (generic-определение по порту 22, якорный фингерпринт)
- [[mail-gw-eu]] — 🆕 **Шлюз почты и 443 в DMZ (192.168.9.10, eu-exsi, Ubuntu 24.04.2)**: HAProxy TCP/SNI-passthrough 443→Exchange 192.168.2.50:443 + stats UI `:8404` (развёрнут 21.12); Postfix+rspamd и карантин с UI ещё не перенесены; NAT/фильтр — на MikroTik CHR-HZ-01, боевой NAT 25/443 не переключён
- [[smtp-relay-ca-ibm]] — Анонимный SMTP-релей 192.168.2.50:2526
- [[starlink]] — Starlink: аккаунт (Австрия, тарелка в Туркменистане), 5 ТБ-кап откачен 11.09 (но лимит жив: Кения 18.09, Ирак 06.10, 500 ГБ/сутки), 30-дневный роуминг без обхода, Travel Registration до 15.10; 01.10: V5 без Standby-паузы; 07.10: программа «Starlink for Communities» (пассы час/день/неделя, бета хостов); 08.10: PCMag — Албания/Малайзия/Ирак, второе срабатывание 5 ТБ вне US/EU; 11.10: Венесуэла лицензирована (Conatel 09.10) — «серая зона» сжимается, Перу в списке капнутых; 12.10: Индия — лицензия есть, старт блокирован security clearance (локальные ЦОД, отчёты о терминалах), Ирак — третий месяц ограничений; 13–15.10: сводки — SpaceX ограничила военный Starshield в Украине без предупреждения (14.10), Австрия в списке рынков только с Roam 50GB, дедлайн Travel Registration 15.10 (продления нет), новых кейсов капа 5 ТБ нет; 16.10: приказ «замедлить» Starshield пришёл изнутри Белого дома (Reuters/CNBC), связь в движении восстановлена до 160 км/ч, 10 сенаторов требуют расследования от Пентагона (ответ до 01.11), пост-дедлайн Travel Registration без последствий; 21–22.10: апгрейд после 30 дней теперь только на **Global Business** (страница Roam), WSJ — приказ о торможении Starshield отдал лично Маск (старт 14.10), Travel Registration принимает «passport or other government-issued photo ID», флаг «professional use» не снимается сам; **26–27.10: в статье Roam появился прямой запрет** использовать международный роуминг для обхода налогов/регистрации бизнеса — санкция вплоть до **расторжения договора** и юр. последствий; кейс ЮАР — сервис ограничили до прохождения Travel Registration, лимит там 7 дней; план после 30 дней переименован в Global Business
- [[bookstack-ca-ibm-org]] — BookStack: корпвикипедия, LDAP-аутентификация через AD; 22.10: обновлён до v26.09.2 (PHP 8.5.12) в рамках реакции на PHP2Shell, контент почти пуст — 1 книга «IT инструкции» + 1 страница, 5 пользователей, vhost `wiki.ca-ibm.org` без TLS
- [[stargate-ca-ibm-org]] — Nextcloud 35.0.3, S3, OnlyOffice, ~2.5M файлов; 07.09: перезагрузка + DHCP-fail на ens35 (netplan static fallback)
- [[nextcloud-content-index]] — 🔎 Проект индексации СОДЕРЖИМОГО Nextcloud: OCR сканов + полнотекстовый поиск в UI + MCP-доступ агентам с правами пользователей NC; в S3 ~205 тыс. файлов, план из 40 работ (~81 ч), ждёт апгрейда хоста (16 vCPU / 32 ГБ / +150 ГБ)
- [[nextcloud-content-index-log]] — 📋 Журнал проекта ncindex: замеры S3, отклонённые варианты, решения владельца
- [[192-168-2-34-supabase]] — Self-hosted Supabase на hermes-eu
- [[192-168-40-28-pihole]] — Pi-hole DNS (192.168.40.28): DNS-сервер с блокировкой рекламы, нативный сервис; 12.10: собран локальный аналог фильтра — файл `hosts` для Adobe (84 записи) для ПК вне сети; 14.10: инцидент зоны ca-ibm.org — форвард шёл только на мёртвый gc1, переведён на gc-eu, после подъёма gc1 возвращён на него первым таргетом; 15.10: доступность проверена, найден rate-limit на клиенте-шлюзе 192.168.40.254 (~50 700 REFUSED/час) — **лимит отключён (0/0) на обеих Pi-hole**, проверено живым A/B (503 REFUSED → 0)
- [[192-168-40-40-asb-1c-srv1]] — 🟢 **сервер 1С 8.3.25 + SQL Server 2022** (192.168.40.40, ВМ на `asb-1xs`). 01.12.2026 подключён к Grafana тремя слоями: `windows_exporter` :9182, второй `mssql-exporter-asb1c` (68 метрик), техжурнал 1С (logcfg.xml → `E:\1c-logs`, парсер каждые 60 с → `onec_techlog_*`), дашборд `asb1c-mon`; попутно выключен `AUTO_CLOSE` у баз 1С
- [[192-168-40-28-3x-ui]] — 3x-ui v3.10.0 на tm-host1 (192.168.40.28): панель :2001, host-network, Xray 26.7.28; 27.10: подписка на **:8443** (Happ-профиль маршрутизации, DNS 192.168.40.28 через `subJsonDns`), фикс `DirectIp` (приватные сети — в туннель), DNS клиентов принудительно в Pi-hole (outbound `dns-pihole`); ждёт dst-nat :8443 на роутере
- [[192-168-40-44-tm-host2]] — tm-host2 (192.168.40.44): Pi-hole резервный DNS (нативный сервис); 14.10: развёрнута **Nexora Panel v0.0.3** (VPN-панель, systemd+SQLite, порт 19999, мастер установки не пройден); 14.10: та же история с форвардом зоны ca-ibm.org (сейчас первым таргетом снова gc1 192.168.30.9)
- [[192-168-40-35-tm-host4]] — tm-host4 (192.168.40.35, бывший **asb-his**, переименован 23.10.2026): Hermes-агент + хранилище хендоффов `~/handoffs`; node_exporter v1.8.2 :9100 (нативно, без Docker), таргет `tm-host4` в Prometheus up, дашборд `hosts` показывает хост
- [[192-168-40-13-tm-host3]] — tm-host3 (192.168.40.13): **Paperless-ngx 3.3.3** в Docker — прод https://tm-doc.ca-ibm.org (nginx 80/443, fullchain от Issue-CA, RequestID 10776) + **песочница для доработок http://192.168.40.13:8001** (отдельный compose-проект, свои volumes/БД); SSH только по ключу (ключи в Nextcloud `АШБ/keys`); **раздел «Доступы и креды» в начале страницы** — для работы с любого профиля; мониторинг (node/cadvisor/docker-exporter), SMTP через релей, версии файлов + reprocess, OCR `rus+ukr+tur+eng`; **с 22.10.2026 берём в доработку: форк `cai-ibm/paperless-ngx`, ветка `cai/main`, свой образ `paperless-cai:<версия>-cai<N>`** (сборка на hermes-host, доставка `ship.sh` со сверкой Id, выкатка `deploy.sh` с автооткатом; песочница уже на образе форка, прод — пока на официальном); 22.10: замер нагрузки после подъёма песочницы — load 0,74/0,97, CPU 18% (среднее за сутки 14,6%, пик 77,4%), RAM 2,6/7,8 ГБ, диск 27%, 13 контейнеров up, главный «шумный» потребитель — cadvisor (40–55% в пиках)
- [[192-168-40-43-tm-backup-1]] — tm-backup-1 (192.168.40.43): хранилище бэкапов Veeam, физический сервер Gigabyte
- [[192-168-40-43-ubuntu]] — ubuntu (192.168.40.43): ранняя страница того же хоста (обнаружение 18-20.07)
- [[192-168-40-9-asb-07d-esxi]] — asb-07d ESXi (192.168.40.9): DL360 Gen9, P440ar, LD1 RAID1 / LD2 RAID5; 14.10: у ВМ 46 `ec.ca-ibm.org` снят флаг `consolidationNeeded` (корень — хроническая деградация записи на SMR-томе `asb-07d-22TB`; диск перенесён на SSD); снесены OPNsense/OpManager/vm-adm (~400 ГБ), стало 21 ВМ; **30.10.2026: прошивка P440ar 3.56 → 7.00 (полное снятие питания), после старта VM LD2 RAID5 упал в `Failed` — диск bay 5 (ST5000LM000, DM-SMR) заменён (S/N WCJATZ65 → WCJB0JEZ), Veeam-джобы `asb-fs1`/`asb-nps`/`tm-hosts` отключены до конца rebuild**; 31.10.2026: `asb-prtsrv` перенесён на SSD (vmid 76), `tm-host3` восстановлен из Veeam (vmid 79), rebuild LD2 **перезапущен с нуля** после извлечений диска `2I:1:7` (SEL iLO 12:49 и 13:32 UTC; в 12:38 было 22.4 %, в 14:59 — 10.4 %); 19.12.2026: хост на **PVE 9.3.1** — `vmbr0` не ходил в сеть, на порту ICX6610 `1/3/6` висел L3-адрес от DHCP-клиента свитча; адрес снят, `ip dhcp-client disable`, сеть вернулась
- [[ec-ca-ibm-org]] — `ec.ca-ibm.org` (ВМ 71 на asb-07d): ManageEngine Endpoint Central / UEMS — управление рабочими станциями; 14.10.2026 **перенесён на SSD целиком** (диск 100 GiB + конфиг + swap; старая папка 99.6 ГБ удалена), флаг консолидации снят
- [[192-168-40-17-cloud-ca-ibm-org]] — cloud.ca-ibm.org (192.168.40.17): 3x-ui, Xray, multi-VLAN routing
- [[twenty-crm]] — Twenty CRM на Coolify
- [[espocrm]] — EspoCRM 10.0.9 на hz-host2, espo.ca-ibm.org: данные подключения (веб/API-ключ/БД), версии и ресурсы; 27.10: тюнинг MariaDB (buffer 2G через compose-mount) + живые замеры API на 200 тыс. контактов; ⚠️ в базе лежат 200 тыс. тестовых контактов — ждут команды на удаление
- [[herenknekht-tbm-network]] — Herrenknecht EPB3000AH: сетевая топология PROFINET/Ethernet (ТПМК, Туркменистан)
- [[192-168-0-20-1c-employees]] — 192.168.0.20: HTTP-сервис 1С «Сотрудники» (справочник ФИО + телефон, анонимный доступ, лимит 10 строк без пагинации); 13.10.2026 — разбор встраивания в Notion, решение не принято
- [[wifi-cai-corp-machine-auth]] — 🖧 **Машинная авторизация ПК в Wi-Fi `CAI Corp` (EAP-TLS, 19–20.11.2026)**: NPS-политика `tm-Wi-Fi Machine EAP-TLS` (EAP-TLS, без VSA → без VLAN), шаблон `CAI-Computer` `0x08000000 → 0x18000000` + перевыпуск (250 отозвано, 88 с CN), лечение отказа 295 публикацией Root-CA/Issue-CA в NTAuth через LDAP + рестарт IAS, профиль в GPO `tm - Wi-Fi CAI Corp` (`authMode=machine`, `OU=PC,OU=TM` — 203 ПК); грабли: групповые условия для `host/`-identity не совпадают, PEAP-MSCHAPv2 ломается на KB5127648; после 15.12 машинная политика не воссоздана

- [[168-119-38-246-pve-hz]] — 🆕 **pve-hz (168.119.38.246) — Proxmox VE 9.3.1 на Hetzner Auction #3134418** (23.12.2026): i7-6700/32 ГиБ, 2×480 SSD Samsung RAID1 (md0 /boot + LVM vg0: root 40G, swap 8G, vz 427G), публичный IP на `vmbr0`, внутренний `vmbr1` 192.168.3.0/24 + dnsmasq (DHCP .100–200, DNS .1) + NAT MASQUERADE, DNAT 3389 → ВМ 100; вход root по ключу/паролю, 2FA позже; открыто: RDP (firewall Hetzner + RDP в Windows), boot order с ISO, нет бэкапов
- [[192-168-3-102-veeam-vm100]] — 🆕 **ВМ 100 `veeam` на pve-hz** (192.168.3.102): Windows Server 2022 (VL-медиа, hostname WIN-98FBEE2QMHS), 4 vCPU/16 ГиБ/200 ГиБ qcow2, e1000e на vmbr1, ISO WinServer2022_EN.iso; Veeam ещё не установлен, RDP выключен, активация за владельцем

## Продукты и проекты

- [[petmap]] — 🆕 **PetMap: сервис помощи животным на Кипре** — безопасная карта наблюдений + объявления о пропавших питомцах в Telegram Mini App; пилот в Лимасоле, стек этапа 1 принят, код не начат, канон `git.ca-ibm.org/cai/petmap` (15.11.2026)
- [[petmap-smeta-razrabotki]] — 💰 Смета разработки PetMap: 11 статей в часах (775–1 120 ч ≈ 35–50 тыс. € при 45 €/ч), коммерческий вариант с Telegram Stars отдельно, инфраструктура 60–90 €/мес, юр. контур 2–6,5 тыс. €, скрытые статьи (модерация, антидубли, i18n, push)

## Партнёрства

- партнерства/электромонтаж-компания-подготовка (архивировано 20.08.2026) — Подготовка к партнёрству с электромонтажной компанией (вопросы для встречи, карта ИТ-услуг)
- партнерства/электромонтаж-компания-предложение (архивировано 20.08.2026) — Предложение о сотрудничестве: дорожная карта, формат, стоимость (поэтапно)

## Concepts

- [[baza-kontaktov-nextcloud-benchmark]] — Ёмкость базы контактов Nextcloud (CardDAV/sabre-dav над MariaDB): замеры на живом stargate — 20 тыс. контактов: выгрузка книги 2.8 с, поиск 3.2 с; 120 тыс.: 21.9 с и 22.1 с (интерфейс мёртв); предел для веба 5–20 тыс. на книгу, дробить по отделам; сравнение с EspoCRM (типизированные поля, массовые операции, права, но нет нативного CardDAV)

- [[perevod-prezentacii-cai-fr]] — Перевод презентации CAI Interbudmontazh на французский (64 слайда, правка OOXML, рендер-проверка)
- [[Baku-Metro-Phase-I]] — Baku Metro Phase I (Approved, USD 212.4M)
- [[Baku-Metro-Phase-II]] — Baku Metro Phase II (Proposed, ~USD 826.6M); детальная страница AIIB с 18.08 (P001107, E&S Cat A)
- [[exchange-extended-protection]] — Exchange Extended Protection: настройка, состояние
- [[exchange-iis-headers]] — Управление HTTP-заголовками Exchange через IIS URL Rewrite
- [[interbudmontazh-article-typography]] — Типографика статей interbudmontazh.com: 7 проблем, 3 варианта оформления, разбор картинок и мобильной вёрстки
- [[starlink-bez-licenzii-iran]] — Как Starlink работает в странах без лицензии (кейс Ирана): запрет и наказания, контрабанда+роуминг, GPS-глушение и контр-меры, детект, трек ITU
- [[gpo-windows-update-servers]] — GPO «Серверы - Windows Update - без автоустановки» (18.10.2026): `NoAutoUpdate=1` на `OU=Servers` (15 серверов) и `OU=Domain Controllers` — защита от повтора регрессии KB5126655 на Exchange

## Comparisons

- [[comparisons/render-farm-video-compositing|Рендер-ферма для видео (композитинг)]] — Deadline / Afanasy / Fusion Studio: что выбрать для 2–3 машин, Win+Linux, бесплатно

## Queries

*(пусто — результаты запросов будут сохраняться здесь)*

## Мониторинг

- [[monitoring/index|Мониторинг — сводка]] — все активные мониторинги; добавлен дашборд DC Audit (Loki a8cvh8), 15.09: починка shipper и Security-лога
- [[UNGM Parser]] — мониторинг тендеров ООН (UNGM) + проектов AIIB (единый прогон)
- [[monitoring/PLK Parser]] — парсер тендеров PKP PLK (platformazakupowa.plk-sa.pl), ТЗ — [[monitoring/Таблица «Лоты PLK»]]
- [[monitoring/МЭКС Parser]] — парсер закупок ЭПЗ МЭКС (Самрук-Казына, Казахстан), 26.09: разведка площадки, код (`meks_client.py`+`meks_main.py`), первый прогон, крон пн–пт 13:00, ТЗ [[monitoring/Таблица «Лоты МЭКС»]]
- [[monitoring/stargate-log-monitor]] — Stargate Log Monitor: мониторинг лога Nextcloud (каждые 2 часа)
- [[monitoring/AIIB Parser]] — Парсер проектов AIIB (Python)

## Серверы (доп.)

- [[серверы/188-124-56-126]] — Дополнительный сервер
- [[серверы/eu-e1c-ca-ibm-org]] — Сервер EU E1C

## Hermes Agent

- [[llm-wiki/Hermes cron status fix]] — Диагностика и починка ложного баннера `cron status` (3 дефекта + кросс-профильный PID), 26.09.2026
- [[llm-wiki/Hermes_Agent]] — Расположение, установка, обновление Hermes Agent
- [[llm-wiki/Messaging_Gateway]] — Мост Hermes → Telegram (основной чат, бот)
- [[llm-wiki/Obsidian_Vault]] — Вики-хранилище: путь, GitHub, git-пользователь
- [[llm-wiki/Сеть_и_подсети]] — Подсети и шлюзы инфраструктуры
- [[llm-wiki/Сервер_asb-0cj]] — asb-0cj / cai-main-b2-tm (192.168.30.12), KVM-гипервизор
- [[llm-wiki/Сервер_asb-07d_(ESXi)]] — asb-07d (192.168.40.9), ESXi-гипервизор
- [[llm-wiki/KVM_Виртуальные_машины]] — Работающие ВМ на asb-0cj
- [[llm-wiki/TMCELL_Аккаунты]] — Учётные записи my.tmcell.tm
- [[llm-wiki/TMCELL_К3_(64602289)]] — Личный кабинет К3 (64602289)
- [[llm-wiki/TMCELL_Мониторинг]] — Автопроверка балансов TMCELL каждые 30 минут

## Сертификаты

*(пусто — сертификаты перенесены в entities)*

## Скрипты

- [[scripts/exchange-cert-renew-script]] — Скрипт обновления Exchange-сертификата (WACS + MikroTik)

## Навыки Hermes

- [[Навыки Hermes/Навыки Hermes]] — Список навыков, установленных у агента
- [[Навыки Hermes/server-admin]] — Администрирование серверов (devops)
- [[Навыки Hermes/virtualization]] — Виртуализация (devops)
- [[Навыки Hermes/kvm-to-esxi-migration]] — Перенос VM с KVM/libvirt на VMware ESXi
- [[Навыки Hermes/add-user-sudo-asb0cj]] — Добавление пользователя в sudo на asb-0cj
- [[Навыки Hermes/TMCELL Balance]] — Проверка баланса и остатка интернета TMCELL
- [[Навыки Hermes/tmcell-balance]] — Правки скрипта tmcell-balance (11.06.2026)
- [[Навыки Hermes/wasender-service]] — Управление wasender в LXC на cai-main-b2-tm

## Снимки и процедуры (серверы)

- [[серверы/94-102-123-7-hpsrv-snapshot]] — hpsrv: авто-снимок конфигурации (ежедневно)
- [[серверы/192-168-20-253-asb-prtsrv-printers-2026-10-28]] — ASB-PRTSRV: инвентарь очередей печати (44 очереди, 45 TCP/IP-портов RAW 9100, 5 драйверов) — исходные данные для репликанта
- [[серверы/94-102-123-7-hpsrv-raid-replace]] — hpsrv: замена диска RAID5 (sdd failed → новый 2TB)

## Тендеры (Туркменистан)

- [[turkmengaz-t-gaz-037]] — ГК «Туркменгаз» T/GAZ-037: печи, техоборудование (ГНБ, вагоны-самосвалы), лот 5 СИЗ; приём до 20.11.2026 15:00; только производители/офиц. представители, сбор 1500 USD/лот (расхождение с 500 USD); экспертиза в Nextcloud

## Тендеры (Польша)

- [[Польша/PLK-LK622-Gdow-Szczyrzyc-9090-IRZR1-02920-02858-26-P]] — Разбор тендера PLK: LK 622 Gdów–Szczyrzyc

## SQL

- [[cai-it-inv-w]] — SQL-запрос инвентаризации ИТ
- [[ibt-kbl-w-contacts-espocrm]] — 1С `ibt_kbl_w` («КБ», биллинг/кадры) → EspoCRM: где лежат физлица и контакты, целевая схема, **этап 1 (28.10.2026) — 2707 контрагентов перенесены, сущности `Country`/`CounterpartyType`, грабли API (maxSize>200 → 403, префикс `c`, контроллер для новой сущности, i18n без внешнего ключа)**; §10 — карточка контакта: поля, объём (31 182 лица, 26 366 телефонов), привязка к ООО «ИБТ»
- [[contact-card-espocrm]] — Карточка контакта 1С `ibt_kbl_w` → EspoCRM `Contact`: маппинг полей, справочники, layouts, правила импорта (28–30.10.2026)
- [[accounts-duplicates]] — Контрагенты Espo: итог двух проходов чистки дублей (2707 → 2429), что удалено и почему (госорганы с дублирующимся ИНН, записи без ИНН, мусор)
- [[accounts-merge-plan]] — План склейки контрагентов по ИНН на согласование (24 группы: 11 склеить, госорганы удалить)
- [[grade-suggestions]] — Грейды для 52 должностей без грейда: предложения по шкале 05–97

## Прочее

- [[СДЭК и доверенность]] — СДЭК, доверенность на получение