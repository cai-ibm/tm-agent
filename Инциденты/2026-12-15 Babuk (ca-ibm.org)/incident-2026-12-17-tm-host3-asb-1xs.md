---
title: tm-host3 (192.168.40.13) + asb-1xs (192.168.40.8) — разбор и запуск, 17.12.2026
created: 2026-12-17
updated: 2026-12-17
type: incident
tags: [incident, babuk, ransomware, tm-host3, asb-1xs, proxmox, docker, velociraptor, cloudflared, forensics]
confidence: high
---

# tm-host3 + asb-1xs — разбор после Babuk, 17.12.2026

Карточки: [[entities/192-168-40-13-tm-host3]] · [[entities/192-168-40-8-asb-1xs]] · Индекс: [[00 Индекс]] · IOC: [[IOC и поиск]]

> Все времена — локальные **UTC+5**. ⚠️ На tm-host3 системный TZ = `Etc/UTC`: `auth.log`, `syslog`, `dpkg.log`
> пишутся в UTC (+5 ч к локальному), а journal при чтении с asb-1xs отображается уже в +05.
> В таблицах ниже всё переведено в UTC+5, в скобках — исходная метка из лога.

## Кратко

| Параметр | tm-host3 (192.168.40.13) | asb-1xs (192.168.40.8) |
|---|---|---|
| Роль | ВМ 101 на asb-1xs, Ubuntu 24.04, Docker-хост Paperless-ngx (`tm-doc.ca-ibm.org`) | PVE 9.2.32, гипервизор (кластер `asb`, 12 ВМ) |
| Компрометация | **да**, вход через неаутентифицированный Docker API → root | **да**, root по украденному паролю с tm-host3 |
| Малварь | `velociraptor-client 0.77.4` (C2 `api3.rapidseven.org`), `cloudflared` (туннель `48d4342e…`), контейнеры `vcsso-inspect`, `vcsso-u2404` | `velociraptor_client` (C2 `api2.rapidseven.org`), `cloudflared` (туннель `a664f2c4…` → `asb1xs-i6721.rapidseven.org`), 2 ключа `vc` в `/root/.ssh/authorized_keys` |
| Зашифровано | **0** файлов `.babyk`; Paperless/PostgreSQL целы | **0** (Linux; шифровальщик Windows на хосте не запускался) |
| Состояние на 17.12 | остановлена (сдерживание 15.12 11:09), **почищена оффлайн, запущена** | работает с 15.12 16:51, почищен 15.12 12:20 |

## Как получили доступ (вектор)

1. На tm-host3 с **26.10.2026** крутится контейнер `scanopy-docker-proxy` (`alpine/socat`):
   `TCP-LISTEN:2375,bind=192.168.40.13,range=192.168.0.0/16` → `UNIX-CONNECT:/var/run/docker.sock`.
   Это **Docker API без аутентификации**, открытый всей `192.168.0.0/16`.
2. **15.12 00:13:57** через этот API создан контейнер `vcsso-inspect` (`alpine`, `sleep 86400`, `net=host`) —
   root на хосте без единого входа в SSH (в `auth.log` за 00:10–00:18 входов нет). **00:26:26** — второй,
   `vcsso-u2404` (`ubuntu:24.04`). Оба — инструментальные контейнеры атакующего.
3. **00:17** подменён `/root/.ssh/authorized_keys`: легитимный `inventory-collector@hermes-eu`
   (`…IFySDS2+2+q…`, файл `authorized_keys.bak-20261026`) вытеснен ключом
   `ssh-ed25519 AAAA…IGkjc33RiY/HRKm9OxlvglmlQhST8DTVacUndYcuYiRu` (fp `SHA256:A8XW6VbmkR2rrf2Q7fSAetYvlhhDivuixD6IC5aqR3g`).
4. **00:18:09** первый SSH-вход **root с 192.168.40.23 (RDG, RD-шлюз домена)** по этому ключу. Парольный вход
   на tm-host3 закрыт (`PasswordAuthentication no`, `PermitRootLogin prohibit-password`) — работали только по ключам.

`cai` (UID 1000) входит в группу `docker` → учётка `cai` эквивалентна root; это объясняет, почему контейнер
появился раньше первого зафиксированного SSH-входа.

## Хроника — tm-host3 (UTC+5)

| Время | Событие | Источник |
|---|---|---|
| 15.12 00:13:57 | контейнер `vcsso-inspect` (alpine, sleep) — root через Docker API | `config.v2.json`, journal dockerd |
| 00:17 | `/root/.ssh/authorized_keys` заменён ключом атакующего | mtime файла |
| 00:18:09 | SSH **root** с `192.168.40.23` (RDG) по ключу `A8XW6V…` (19:18:09 UTC) | auth.log |
| 00:18:29–30 | создан `w3admin` (UID 1001, в группе **sudo**), задан пароль, `sudoers.d/w3admin: NOPASSWD:ALL` | journal useradd/chpasswd |
| 00:18:38 | первый вход `w3admin` с `192.168.40.23` | auth.log |
| 00:19:12 | проверка сети: `wget --spider` github + `s3.us-east-1.wasabisys.com/ztestxxx/pub/vpro/ve2-linux-amd64.deb` | sudo journal |
| 00:19:59 | `wget cloudflared-linux-amd64.deb` → `dpkg -i` | sudo journal, dpkg.log |
| 00:20:28 | `cloudflared service install <token>` → туннель `48d4342e-f8b0-498f-8440-940093c6f46c`; входы дальше идут **с 127.0.0.1** (через туннель) | sudo journal |
| 00:21:38 | `dpkg -i ve2.deb` = `velociraptor-client 0.77.4`, C2 **`api3.rapidseven.org`** | dpkg.log |
| 00:23:41 / 00:24:11 | `ve3.deb`, `ve2.bin` (сборки на пробу) | sudo journal |
| 00:25–00:28 | подтянут `libc6 2.39` в `/opt/velo-lib`, обёртка `/usr/local/sbin/vmvelo`, юнит переписан, служба поднята | sudo journal |
| 00:26:26 | контейнер `vcsso-u2404` (ubuntu 24.04) | config.v2.json |
| 00:45–01:04 | рекогносцировка: `.ssh`/`authorized_keys`, `.bash_history` root и `cai`, `rclone.conf`, `docker ps`, `docker-compose*.env` (S3/MINIO), поиск `id_*`/`*.pem`/`*.key`, `AXFR` к DC 192.168.40.2, PTR-запросы, скан портов 192.168.40.20/.30/.32 (python, затем nmap), `rpcinfo`/`mount -t nfs 192.168.40.10:/storage`, `iptables -S`, DMI | sudo journal |
| 01:21–01:30 | `rclone.conf` (креды S3), compose Paperless, логи rclone, объём медиа | sudo journal |
| **01:30:47** | `sshpass -p 'Cai$20…' ssh root@192.168.40.8` → **успешный вход на гипервизор** | sudo journal |
| 02:22–02:49 | проверка периметра: `iptables -S`, `ufw status`, `ss -ltnp`, nginx-конфиги, `/var/www/html`, `md5sum` конфига Velociraptor | sudo journal |
| 07:51:11–07:51:57 | 3 входа `w3admin` с `192.168.40.13` (сам на себя, проверка) | auth.log |
| 09:29:25 | последний вход `w3admin` (loopback) | auth.log |
| 11:09:37 | ВМ остановлена (сдерживание) | journal |
| 16:52–16:55 | краткий запуск на asb-1xs (осмотр), выключена | журнал загрузки 0 |

## Хроника — asb-1xs (UTC+5)

| Время | Событие |
|---|---|
| 15.12 00:45–00:52 | с `192.168.40.13`: банер-скан SSH, перебор `root`/`w3admin`/`admin` по паролю (неудачно), 56 запросов к API `:8006` — все `401` |
| 01:03:59 | `192.168.40.23` (RDG) открывает веб-интерфейс PVE (`GET /` → 200) |
| **01:32:53–01:38:13** | **15 успешных входов root с `192.168.40.13` по паролю** (`sshpass`, пароль `Cai$20…` (значение — в Vaultwarden / `~/.hermes/secrets`)) |
| 01:37:21 | поднята служба `cloudflared`, туннель `a664f2c4-e63b-4212-a069-366449e760ee`, ingress `asb1xs-i6721.rapidseven.org → tcp://localhost:22` |
| 01:38:24 | поднята служба `velociraptor_client` (C2 `api2.rapidseven.org`); в `/root/.ssh/authorized_keys` добавлены 2 ключа с комментарием `vc` (`…IERkeYKC…`, `…IF/BVijTD…`) |
| 01:39:43–01:42:26 | 15 входов root с `192.168.40.23`: 2 по паролю, 13 по ключу `SHA256:VzOrO8wh1Lu8PFvcPN6IIQf+h4FvZJSk3dLJMsX39Fs` |
| 01:47:49 | Velociraptor на хосте остановлен (похоже, сам атакующий перезапускал/чистил) |
| 12:20 | **сдерживание**: улики собраны в `/root/evidence-2026-12-15` (+`SHA256SUMS`), службы и пакеты удалены, ключи `vc` вычищены |
| 16:50–16:51 | перезагрузка узла; с тех пор аптайм непрерывный |
| 17.12 13:17 | пароль root сменён (`chage -l root`: 17.12.2026) |

## Кто, откуда, когда (сводка входов)

| Хост | Источник | Учётка | Метод | Кол-во | Окно (UTC+5) |
|---|---|---|---|---|---|
| tm-host3 | 192.168.40.23 (RDG) | **root** | pubkey `A8XW6V…` | 1 | 15.12 00:18:09 |
| tm-host3 | 192.168.40.23 (RDG) | w3admin | pubkey | 4 | 00:18:38–00:20:27 |
| tm-host3 | 127.0.0.1 | w3admin | pubkey | 556 | 00:20:51–09:29:25 (через cloudflared-туннель) |
| tm-host3 | 192.168.40.13 | w3admin | pubkey | 3 | 07:51:11–07:51:57 |
| tm-host3 | 192.168.2.34 (hermes-eu) | cai | pubkey | 320 | автоматика, до 15.12 00:00 |
| asb-1xs | 192.168.40.13 (tm-host3) | **root** | пароль | 15 | 01:32:53–01:38:13 |
| asb-1xs | 192.168.40.23 (RDG) | **root** | пароль ×2, ключ `VzOrO8wh…` ×13 | 15 | 01:39:43–01:42:26 |

Всего root-входов атакующего: **30** (15 с tm-host3 + 15 с RDG) + 1 на tm-host3.

## Шифрование: что затронуто

- **tm-host3 — не шифровался.** `find / -name '*.babyk'` = 0. Роль хоста в кампании — **стенд**: C2-клиент,
  туннель, инструментальные контейнеры, рекогносцировка и переиспользование как точки прыжка (SSH на
  Windows-хосты шёл именно с `192.168.40.13` — см. [[entities/vms-hikcentral-ir-2026-12-15]], [[incident-2026-12-15-asb-ims]]).
- **asb-1xs — не шифровался.** Шифровальщик `e_win.exe` — Windows-бинарь; на гипервизоре нет ни `.babyk`,
  ни запуска `e_win.exe`. Задача атакующего на PVE — закрепиться (туннель + Velociraptor) и получить
  управляемый доступ ко всем ВМ узла.
- Шифрование шло на Windows-хостах и ESXi (`asb-07d`), через GPO `vc enc runner` и ручной запуск
  — см. [[incident-2026-12-15-asb-dc2-babuk]], [[asb-07d-babuk-locker-2026-12-15]].

## Артефакты и IOC (новое к [[IOC и поиск]])

| Артефакт | Значение |
|---|---|
| SSH-ключ tm-host3 | `ssh-ed25519 AAAA…IGkjc33RiY/HRKm9OxlvglmlQhST8DTVacUndYcuYiRu`, fp `SHA256:A8XW6VbmkR2rrf2Q7fSAetYvlhhDivuixD6IC5aqR3g` (без комментария) |
| SSH-ключ asb-1xs | 2× `… vc`: `…IERkeYKC…`, `…IF/BVijTD…`; плюс ключ с RDG `SHA256:VzOrO8wh1Lu8PFvcPN6IIQf+h4FvZJSk3dLJMsX39Fs` |
| `velociraptor_client` 0.77.4 | sha256 `38adab21db7cd5850770ad9123061bd94375e1af85fbe826837ceb831e2ce01a` (идентичен на tm-host3 и asb-1xs) |
| Обёртка | `/usr/local/sbin/vmvelo` → `/opt/velo-lib/ld-linux-x86-64.so.2 --library-path /opt/velo-lib` (обход старого glibc) |
| `cloudflared` | 2026.12.0, deb с `github.com/cloudflare/cloudflared/releases`; токен: аккаунт `93f948d3e215806894904346fdcb4c55` |
| Туннели | `48d4342e-f8b0-498f-8440-940093c6f46c` (tm-host3), `a664f2c4-e63b-4212-a069-366449e760ee` (asb-1xs, `asb1xs-i6721.rapidseven.org` → `tcp://localhost:22`) |
| C2 Velociraptor | `api2.rapidseven.org` (asb-1xs), **`api3.rapidseven.org`** (tm-host3) — новый домен |
| Staging | `https://s3.us-east-1.wasabisys.com/ztestxxx/pub/vpro/ve2-linux-amd64.deb`, `ve3-linux-amd64.deb`, `ve2-linux-amd64.bin` |
| Docker-контейнеры | `vcsso-inspect` (alpine, net=host), `vcsso-u2404` (ubuntu:24.04), оба `sleep 86400` |
| Учётка | `w3admin` UID 1001, пароль, `NOPASSWD:ALL`; ключ в `/home/w3admin/.ssh/authorized_keys` |
| Пароль | root asb-1xs `Cai$20…` (значение — в Vaultwarden / `~/.hermes/secrets`) (найден атакующим, вероятно, в истории/конфигах) — **сменён 17.12** |

Улики: `/home/cai/.hermes/cache/scratch/ir-tm3-20261217/` (журналы, `auth.log`, ssh-ключи, юниты, бинари,
`tm3-forensics.tar.gz`, `tm3-payload-evidence.tar.gz`) и на asb-1xs — `/root/evidence-2026-12-15`,
`/root/ir-clamscan.log`.

## Проверка на вирусы (17.12)

- `clamscan` 1.4.6 (база 28214 от 17.12):
  - **точечный скан диска tm-host3** — `/root /home /opt /usr/local /etc /tmp /var/tmp /srv /var/lib/docker /var/spool`
    (включая все слои контейнеров): **0 находок**, завершён;
  - **полный скан** (`/mnt/ir101` целиком, 31 ГБ, read-only через NBD) — остановлен на ~40 % ради запуска ВМ,
    находок на просканированной части 0. Диск «как было» сохранён снапшотом `data/ir101-pre-clean`
    (см. ниже) — полный скан можно прогнать по нему, не трогая рабочую ВМ;
  - **каталоги asb-1xs** (`/root /tmp /var/tmp /dev/shm /usr/local /etc/systemd/system /opt`): завершён, **0 находок**.
- Побайтовая сверка IOC: `velociraptor_client` = `38adab21…e2ce01a` (бинарь кампании, идентичен на обеих машинах);
  `e_win.exe` / `ForceIO.exe` на диске tm-host3 отсутствуют (Linux-стенд, заражали Windows-хосты по сети).
- Единственные «вирусные» объекты — снятые в карантин компоненты атакующего (Velociraptor, cloudflared, `vmvelo`,
  `/opt/velo-lib`, контейнеры `vcsso-*`), антивирусных детектов на них нет — это легитимные утилиты,
  используемые как инструмент (Velociraptor/cloudflared подписаны, поэтому «вирус» их не ловит).

## Что сделано 17.12

1. Диск ВМ 101 поднят read-only через `qemu-nbd -r` + LVM (`ro,noload`) — сняты журналы, `auth.log`, ключи, юниты, бинари.
2. **Снапшот «как было»**: `lvcreate -s data/vm-101-disk-1 -n ir101-pre-clean` (thin, 21.47 %) — образ до чистки
   сохранён для повторного разбора; **удалить после закрытия дела** (`lvremove data/ir101-pre-clean`), иначе
   он тянет write-amplification в пуле.
3. Оффлайн-чистка (до первого старта, чтобы не дать C2 подняться): юниты `cloudflared*`, `velociraptor_client`
   вынесены в `/root/IR-quarantine-2026-12-17/units`, сняты wants-ссылки, из `/root/.ssh/authorized_keys` убран
   ключ атакующего (возвращён легитимный `inventory-collector@hermes-eu` из `.bak-20261026`), удалена учётка
   `w3admin` (passwd/shadow/group/gshadow/subuid/subgid; `/home/w3admin` — в карантин).
4. ВМ запущена (`qm start 101`), затем чистка изнутри через `qm guest exec`:
   `dpkg --purge cloudflared` — ok; `velociraptor-client` снят принудительно (prerm падал на отсутствующем юните),
   остаток убран правкой `/var/lib/dpkg/status`; удалены `/opt/velo-lib`, `/etc/velociraptor*`, `/usr/local/sbin/vmvelo`,
   `velociraptor.writeback.yaml.bak`.
5. Docker: контейнеры атакующего `vcsso-inspect`, `vcsso-u2404` удалены; **`scanopy-docker-proxy` остановлен**
   (`--restart=no`) — порт **2375 закрыт**.

## Состояние после запуска (17.12, UTC+5)

| Проверка | Результат |
|---|---|
| ВМ 101 | `running`, ping 192.168.40.13 ok, порты 22/80/443 открыты |
| Слушающие порты | 22, 80, 443, 8001 (paperless), 8080 (cadvisor), 9100 (node_exporter), 9323 (docker metrics); **2375 и 8099 — закрыты** |
| Процессы атакующего | `velociraptor_client` = 0, `cloudflared` = 0, `vmvelo` = 0 |
| Юниты | `cloudflared*`, `velociraptor_client` — отсутствуют; `systemctl --failed` пуст |
| Учётки | `w3admin` — no such user; `/root/.ssh/authorized_keys` — 1 ключ (легитимный `inventory-collector@hermes-eu`) |
| Paperless | `paperless-webserver-1` Up (healthy), БД `accepting connections`, `https://192.168.40.13` → 302 (логин), `http` → 301, `tm-doc.ca-ibm.org` → 302 |
| Docker | 14 контейнеров (Paperless prod/sandbox, exporter'ы, gitlab-runner) — все Up |

## Открыто

- **`scanopy-docker-proxy` остановлен, но остался в compose-файле** — при следующем `docker compose up` вернётся
  и снова откроет Docker API без аутентификации. Нужно убрать сервис из compose либо перевесить на
  `127.0.0.1` + TLS. Такой же контейнер был на hermes-host2 (`192.168.2.22`) — проверить tm-host1/2/4.
- **Отозвать туннели в Cloudflare**: `48d4342e…`, `a664f2c4…` (аккаунт `93f948d3…`) — до отзыва туннель
  поднимается с любой машины по токену.
- **Заблокировать** `api2/api3.rapidseven.org`, `s3.us-east-1.wasabisys.com/ztestxxx`, `*.rapidseven.org` на периметре.
- Проверить, что пароль root на **tm-host3** и на остальных Linux-хостах не из того же набора (`Cai$20…` (значение — в Vaultwarden / `~/.hermes/secrets`)).
- Ключ `SHA256:VzOrO8wh…` (RDG, `192.168.40.23`) отсутствовал в снимке `authorized_keys` от 15.12 12:20 —
  установить, куда он был добавлен и когда удалён.
- Причина появления `vcsso-inspect` до первого SSH-входа (00:13:57 против 00:18:09) — сходится с версией
  «Docker API 2375», но прямой записи об API-вызове нет: у dockerd не было логирования запросов.
- После закрытия дела — `lvremove data/ir101-pre-clean` и удалить `/root/IR-quarantine-2026-12-17` внутри гостя
  (там лежат бинарь Velociraptor, юниты и домашний каталог `w3admin`).

## Связанные страницы

[[entities/vms-hikcentral-ir-2026-12-15]] · [[incident-2026-12-15-asb-ims]] · [[incident-2026-12-15-hermes-host2]] ·
[[asb-07d-babuk-locker-2026-12-15]] · [[incident-2026-12-15-hz-host1]] · [[Ротация паролей — 15.12.2026 (Babuk)]] · [[Улики]]
