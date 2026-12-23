# IOC и поиск

> Обновлено: **23.12.2026 12:10 (UTC+5)** — добавлена Linux-сборка с tm-backup-1 (fingerprints CA/TLS, хеши deb-пакетов, таймлайн). Все времена — локальные (UTC+5), если у строки не указано иное.


## Индикаторы

| Тип | Значение |
|---|---|
| Каталог-стейдж | `C:\ProgramData\vmdata` (внутри `dep.ps1`, `dep<port>.out`, `gpo\`, `killav\`, `enc\`, `oossh.msi`, `ve2.msi`, `cloudflared.exe`) |
| Убийца AV | `ForceIO.exe` (переименованный IObit Unlocker) + `av.bat` (~80 имён процессов) |
| Шифровальщик | `e_win.exe` ~80.9 КБ, строки `****BY BABUK LOCKER****`; файлы `*.babyk`, записка `How To Restore Your Files.txt` |
| Туннель | `cloudflared.exe` из `C:\ProgramData\cloudflared`, C2 `api2.rapidseven.org` |
| DFIR-агент | `Velociraptor.exe` в `C:\Program Files\Velociraptor` |
| SSH-бэкдор | `sshd` в `C:\Program Files\OpenSSH`, правило firewall `vm_ssh`, файл `C:\ProgramData\ssh\administrators_authorized_keys` |
| Ключ | `ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFqY0C9nY6ntnSvTd+KP13oUo3nUGL2SKDzyl2dR8ZQi vc` (+ ещё два ключа в скрипте очистки) |
| Локальный админ | `w3admin` (профили `w3admin` и `w3admin.CAI`), «пароль не истекает» |
| Доменный админ | `w3admin` в `CN=Администраторы домена`, SID `S-1-5-21-…-3111`, создан 14.12 23:32 UTC |
| Задача | `vcren` («vc enc runner»), запуск `runner.bat` из SYSVOL GPO `{7A0B2987-…}` |
| Исключения Defender | `C:\ProgramData\vmdata`, `C:\ProgramData\cloudflared`, `C:\ProgramData\ssh`, `C:\Program Files\OpenSSH`, `C:\Program Files\Velociraptor`, `C:\Windows\Temp\vc`, процесс `powershell.exe` |
| Реестр | политики `DisableAntiSpyware=1`, `DisableAntiVirus=1`, `DisableRealtimeMonitoring=1`; ключ `HKLM\SOFTWARE\Microsoft\Cryptography\RNG`; служба `Cloudflared`, `Velociraptor`, `sshd` |
| Сеть | staging `http://192.168.40.13:8099`, C2 `https://api2.rapidseven.org/` |
| Записка | AccessID `K-3195-E89C-7CD1-51BF-965C-D46A-D2E0-2CF2` |
| Стейджд `Temp\vc` | `C:\Windows\Temp\vc\` — `vc_fi.exe` (= `ForceIO.exe` killav), `vc_avl.dll` (= `av.bat`), `vc_ed25519.pub` (ключ `vc`), `vcsuo5.exe`. **В список путей очистки не входил**, на DC2 пролежал с 15.12 00:26 |
| Туннель suo5 | `C:\Windows\Temp\vc\vcsuo5.exe` — Go-бинарник, SOCKS4/5 + QUIC/HTTP2/ALPN (`suo5`), 11 940 352 б, `E0E83BBC…`; в хеш-таблицах выше его не было |
| Ключи `vc` — по одному на хост | DC2/asb-1xs `…R8ZQi`; BP-EU `…Kd2dN+`; DC2 `Temp\vc` `…CKmdH`; obmenka `…JPnj+`. Искать не по строке ключа, а по comment `vc` и по самому файлу `administrators_authorized_keys` |
| «Сдержано, но не вычищено» | `Cloudflared`/`Velociraptor`/`sshd` в `Stopped`+`Disabled`, но файлы на диске, exclusions в реестре, ключ в `authorized_keys` — ровно так выглядит obmenka (192.168.30.222) на 16.12 |

## Вариант BP-EU (192.168.2.45) — отдельный заход, другие сборки

Тот же оператор и та же записка, но **другие бинарники** и другая раскладка. Если искать только по хешам из таблицы
выше — на BP-EU-подобных хостах ничего не найдётся.

| Тип | Значение на BP-EU |
|---|---|
| Стейджд | `C:\ProgramData\vmdata` (внутри `openssh\`, `killav\`, `enc\`, `mk\`, `mk2\`, `*.ps1`, `*.out`, `asb07d.key`) |
| SSH-бэкдор | `sshd.exe` **из `C:\ProgramData\vmdata\openssh\OpenSSH-Win64\`** (не из `Program Files\OpenSSH`), службы `sshd` + `ssh-agent`, конфиг `C:\ProgramData\ssh` |
| Правило фаервола | **`vm ssh`** (с пробелом, не `vm_ssh`), Allow/Any |
| Ключ `vc` | `ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF06JRYdmZTLII7hpkl+XmoKoxZ5P/GlhOtUebKd2dN+ vc` — **третий экземпляр**, не совпадает с ключом DC2/asb-1xs |
| Задачи | `\i7418dp3`, `\i7418mk`, `\i7418mkc`, `\i7418sys` (автор `BP-EU\veeam`) вместо `vcren` |
| Velociraptor | `C:\Program Files\Velociraptor`, установлен из `vmdata\vmvelo.msi`, C2 `https://api2.rapidseven.org/` |
| cloudflared | служба `Cloudflared`, `vmdata\cloudflared.exe`, токен `vmdata\cftoken.txt` |
| Стейдж-сервер | `http://192.168.40.13:8099` (тот же) |

### SHA256 (сборки BP-EU)

| Файл | Размер | SHA256 |
|---|---|---|
| `e_win.exe` | 80 896 | `99F9FB4859CCE2B5267A80CFD37ED8F3CC9C6F637CE03288F2E5C21B45682EE1` |
| `ForceIO.exe` | 211 266 | `DAB89E9DBA61D6B7CB6321C4FFF3BD729C43AF0D42977778A2E8DE305FC6AB1F` |
| `cloudflared.exe` | 55 584 112 | `D0E5EA55D46D0D28E5B55029F5A960B08751594634EB75E43652AEEB0082BCBA` |
| `Velociraptor.exe` | 74 754 600 | `4570025C080537AE2D5EB6780E84A4439E05BAE42811D9891761F54DA117A36A` |
| `vmvelo.msi` | 29 097 984 | `495215F9B6E0C12214086DAAFA7ED82087B1DAB72217580BA9B48F92C86AAAA6` |
| `client.config.yaml` | 23 898 | `910876DB1C93FC2C2C695E66C7A605680A9CDFB2488238C975A73A21CC133AE0` |
| `plink.exe` | 845 104 | `647549FFE359E3AB5C1D8AD22EE199EB703788705458115993E9196DE0798DF5` |
| `administrators_authorized_keys` | 85 | `16EF449DB3E39B1F737B4BD39C9292C47953B8207452278322C056B0A9132543` |
| `del_all.ps1` / `del2.ps1` | 1 312 / 1 664 | `B27FCDDE…B93962` / `0939776C…E688D` |
| `i7418_sql1.txt` (дамп кредов Veeam) | 10 608 | `19F035C6E263050824C018B72102296ACFF53A6AAF8954215F3F93A7C2041033` |
| `probe_esxi.ps1` | 1 184 | `53507320040B43798EF360FDEFC6392FA5AEA7E69B56D011646E5FC8CD827F9B` |
| `asb07d.key` | 492 | хеш не снимается — ACL «только SYSTEM» (снято `takeown`) |

> Признак «здесь был Veeam-вариант»: службы `Veeam*` не стартуют с `CryptographicException` в
> `Svc.VeeamBackup.log`, при этом `C:\ProgramData\Microsoft\Crypto\RSA\MachineKeys` полон `.babyk`.


## SHA256 артефактов (парк TM / DC2 — другие сборки, чем на BP-EU)

| Файл | SHA256 |
|---|---|
| `e_win.exe` | `2E85BD7BEF0139551A175457487EAFBBF3BA3241EF89EB84B406B8C30B871ACB` |
| `ForceIO.exe` | `B8AD3AEC43FC2348904A7FD61806A5159A102D8393C33E27E90614CA915E5E51` |
| `runner.bat` | `C746A24CB6B0818D48D9E2FC803A9BC59D1A88E7BD4EB3C7A28F83C9DCE9B86F` |
| `av.bat` | `098F0D90AF394E717927B3B2F364BC24D12F6C730648A082CC9E0284843FB429` |
| `cloudflared.exe` | `D0E5EA55D46D0D28E5B55029F5A960B08751594634EB75E43652AEEB0082BCBA` |
| `MsMpEng.exe` (законный, донор для ремонта) | `0365D64D786E4C8EBB34C0F6FB017441B0A34C866D9E6E5673D00C5BFED56AFB` |
| `vcsuo5.exe` (suo5, DC2 `Temp\vc`) | `E0E83BBCDAE5BDDC0CF1367207F454B32B6C110EBFA2A46589C18932FDB946AC` |
| `vc_avl.dll` (= `av.bat`) | `098F0D90AF394E717927B3B2F364BC24D12F6C730648A082CC9E0284843FB429` |
| `vc_fi.exe` (= `ForceIO.exe` killav) | `DAB89E9DBA61D6B7CB6321C4FFF3BD729C43AF0D42977778A2E8DE305FC6AB1F` |
| `vc_ed25519.pub` (ключ `vc` `…CKmdH`) | `0567319977FDA1D821A5F8E4C59B4A730BA1953047797D9731F95F0904F62FE9` |

## Быстрая проверка хоста

Читается без запуска чего-либо (SMB-админшара), выполнять с рабочей станции Windows:

```powershell
$p = @('C:\ProgramData\vmdata','C:\ProgramData\cloudflared','C:\Program Files\Velociraptor',
       'C:\Program Files\OpenSSH','C:\Windows\Temp\vc')
foreach ($d in $p) { "{0,-40} {1}" -f $d, (Test-Path $d) }
Get-LocalUser w3admin -EA 0
Get-ScheduledTask -TaskName vcren -EA 0
Get-MpPreference | Select-Object -ExpandProperty ExclusionPath
Get-MpComputerStatus | Select-Object AMServiceEnabled,AntivirusEnabled,RealTimeProtectionEnabled
Get-ChildItem C:\Users -Filter *.babyk -Depth 2 -Force -EA 0 | Measure-Object
```

Признак «AV убит»: служба `WinDefend` не стартует с ошибкой **7000**, `Get-MpPreference` падает с **`0x800106ba`**, а в
`C:\ProgramData\Microsoft\Windows Defender\Platform\<версия>\` **нет `MsMpEng.exe`** при целых остальных ~150 файлах.

## Проверка парка без Windows (Mac/Linux, impacket) — только чтение

С Mac, у которого есть маршрут в 192.168.40/30/2.x, проверка делается без захода на хост и без установки агентов:
`SMBConnection(...).login()` → `listPath('C$', 'ProgramData\\vmdata\\*')`, чтение
`ProgramData\\ssh\\administrators_authorized_keys`, наличие `MsMpEng.exe` в
`ProgramData\\Microsoft\\Windows Defender\\Platform\\<версия>\\`; реестр — `reg.py 'CAI/hermes:…@<ip>' query -keyName HKLM\…`
(службы `Cloudflared`/`Velociraptor`/`sshd`, задача `vcren`, `Exclusions\Paths`); на хостах с 5985 — WinRM (`pywinrm`, NTLM).

Результат прогона 16.12 01:30–01:50 — 31 хост: заражён **только `cai-obmenka`**; `DC2`, `FS1`, `E1C-SRV2 (.40)` и 27 ПК
чисты от payload (у `DC2` остался `C:\Windows\Temp\vc\` — см. [[Улики]]).

**Не проверено 16.12** (C$ `ACCESS_DENIED` для `CAI\hermes`, 5985 закрыт, локальный админ из реестра ротации не подошёл):
`192.168.30.35` (`E1C-RDP`), `.181` (`CAI-GIIO7`), `.194` (`CAI-BUH1`), `.206` (`CAI-PTO1`),
`.30.12`/`.30.185`/`40.10` (NAS `CAI-MAIN-B2-TM`). Нужны локальные админ-креды этих машин либо ручной прогон владельцем.

## NAS QNAP inv002767 (172.16.1.2) — отдельный ARM-вектор (найдено 21.12.2026)

На NAS остались не только зашифрованные файлы, но и рабочие инструменты атакующего (подробно —
[[incident-2026-12-15-nas-inv002767]]): SSH-ключ `vc` в `/etc/config/ssh/authorized_keys` (root, `PermitRootLogin yes`),
Velociraptor ARM64 в `/share/CACHEDEV1_DATA/.vcs/` (C2 `api2.rapidseven.org`), скрипты `velo_keepalive.sh` и
`qnapcf_keepalive.sh` (cloudflared, `/etc/config/`), Babuk ARM-энкриптор в `Public/.nasenc/` (`e_nas_arm.out`,
`qemu-arm-static*`), `cnt/Backup.babyk` — 186 957 зашифрованных путей только в `Vol2/Backup`.

- Новый ключ `vc` (NAS): `ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHv0fHM9ZXTZe3e/y7dSi0WWEfk+dH+P42AKAuUjnUbt` → `SHA256:fMSJfT93Xv7F5itgPQuTnchOqoUyPPQasH+Z8JUPBSo`.
- SHA256: `velo_arm64` `365e70d0…4fb70`, `velo_arm64_bundle.tgz` `c3cb567e…df799c`, `client_arm64.yaml` `ff4b691a…dcc55`,
  `velo_start.sh`/`velo_keepalive.sh` `b420953d…623cd`, `qnapcf_keepalive.sh` `f093f476…c8e9a`,
  `e_nas_arm.out.babyk` `e09a650d…011a`, `README_babyk.txt` `2b696a67…d9079`.
- Проверка на NAS: `cat /etc/config/ssh/authorized_keys` (искать `vc`), `ls -la /share/CACHEDEV1_DATA/.vcs /etc/config/*keepalive* /share/CACHEDEV1_DATA/Public/.nasenc`, `iptables -L`/`ps w`.

## Linux-сборка на tm-backup-1 (192.168.40.43) — отдельные IOC

Собрано с самого хоста 15.12.2026 (все времена UTC; местное = UTC+5). Хост — Ubuntu, ставили `dpkg -i`, не `apt`.

| Артефакт | Деталь |
|---|---|
| Инфраструктура C2 | домен **`rapidseven.org`** (создан 2026-09-16, registrar Tucows, NS Cloudflare), хосты `api2.rapidseven.org`, `console2.rapidseven.org`, IP **`162.252.198.27`** (BL Networks, US; за nginx, HTTPS/443) |
| TLS-сертификат C2 | Let's Encrypt, notBefore 2026-12-10 20:08:43, notAfter 2027-03-10, SHA-256 `45:AC:E7:36:0D:D5:2D:EB:FA:5E:B2:AF:57:BF:54:94:F6:57:F7:64:9C:D4:C7:2B:AD:74:84:46:C8:4E:A5:96`, SAN `api2`/`console2.rapidseven.org` |
| CA Velociraptor (вшит в клиент) | `O=Velociraptor CA`, notBefore 2026-12-10 21:03:55, notAfter 2036-12-07, SHA-256 `73:0D:4D:88:5A:94:33:CB:BB:28:DF:CC:90:4D:B3:87:A8:F1:B1:2B:4B:D8:AB:AC:DA:14:8D:F3:E8:62:94:93` |
| `/tmp/ve2.deb` | SHA-256 `a8277e2d0d115c84bc72c7facac3249ebddffef45b4eb3cc6f5de9c464fcc6c2` — velociraptor-client 0.77.4, пересобран 2026-12-11 19:31:38, внутри `client.config.yaml` с `server_urls: https://api2.rapidseven.org/` |
| `/tmp/cloudflared.deb` | SHA-256 `463f9762f77350d19cccfa2e8a518f7d69465af9532ef68427c6d1f740c5417d` — **бинарь чистый** (идентичен официальному cloudflared 2026.12.0), запущен с чужим токеном |
| `/etc/velociraptor/client.config.yaml` | C2-конфиг, `nonce: 9oD6+FeaGqs=` |
| `/etc/cloudflared/token` | токен туннеля (root, 240 байт) — разобрать/отозвать |
| Юниты | `/etc/systemd/system/velociraptor_client.service` (`Restart=always`, root, `/usr/local/bin/velociraptor_client`), `cloudflared.service` (`tunnel run --token-file /etc/cloudflared/token`) |
| Прочее | `/etc/velociraptor.writeback.yaml`, `/var/tmp/Velociraptor_Buffer.bin`, `/usr/local/bin/cloudflared -> /usr/bin/cloudflared` |

**Таймлайн (UTC):** 2026-09-16 — регистрация домена · 2026-12-10 20:08 — TLS-сертификат C2 · 21:03 — создан CA Velociraptor
· 2026-12-11 19:31 — клиент пересобран в `.deb` с вшитым конфигом · **2026-12-14 21:21** — `/tmp/ve2.deb` и
`/tmp/cloudflared.deb` появились на `.43` (root) · 21:42:39 — установлен cloudflared 2026.12.0 · 21:42:57 — установлен
velociraptor-client 0.77.4, службы enabled+started · **2026-12-15 02:48** — удалён `/backup/pbs/tm-backup1/.chunks`
· 02:49 — удалены `/backup/backups` (Veeam) и `/backup/Users` · 03:32 — последняя активность в `/backup/SQL` (дампы целы).

**Хантинг по Linux-парку:**

```bash
grep -rl "rapidseven\|api2.rapidseven.org" /etc /opt /usr/local 2>/dev/null
find / -xdev -name "client.config.yaml" -path "*velociraptor*" -exec grep -l rapidseven {} \;
openssl x509 -in <ca> -noout -fingerprint -sha256 | grep -i 730D4D885A9433CB
ls -la /etc/velociraptor /etc/cloudflared /usr/local/bin/velociraptor_client
systemctl status velociraptor_client cloudflared
dpkg -l | grep -E "velociraptor|cloudflared"
journalctl --since "2026-12-10" | grep -iE "velociraptor|cloudflared|rapidseven"
```

**Блокировка:** DNS-синкхол `rapidseven.org`, `*.rapidseven.org`; IP `162.252.198.27/32` (443/tcp), по возможности весь
`162.252.198.0/24`; на шлюзе — drop outbound + логирование (сделано на CHR-HZ-01 и Router.asb.b2, см. [[192-168-2-1-chr-hz-01]]).

## Что делать при находке

1. Не удалять: `.babyk` и записки — улики. Payload-каталоги — в `C:\ProgramData\_IR_quarantine\<имя>_<штамп>`.
2. Снять исключения **только** `Remove-MpPreference -ExclusionPath` (реестр не держит).
3. Проверить Defender и при необходимости восстановить: см. `scripts/IR-Defender-Repair.ps1`.
4. Логи складывать в `\\ASB-DC2\IRLogs$` — так парк отчитывается сам, без опроса.