---
title: Удалённый доступ asb-rds-e1c (DMZ, VLAN 101) — настройки безопасности
created: 2026-12-18
updated: 2026-12-18
type: entity
tags: [security, firewall, proxmox, mikrotik, rds, dmz, vlan101, remote-access]
sources: []
confidence: high
---

# Удалённый доступ asb-rds-e1c — настройки безопасности (DMZ, VLAN 101)

Изолированный терминальный сервер для входа извне: ВМ `asb-rds-e1c` (VM 102 на [[entities/192-168-40-9-asb-07d-esxi|asb-07d]],
Windows Server 2022, `192.168.101.10`) посажена в отдельный **VLAN 101** и закрыта firewall'ом Proxmox
со стороны гипервизора. Единственная точка входа — RDP через туннель на CHR-HZ-01; исходящий трафик —
по белому списку.

## Цепочка трафика

```
клиент (из White list, напр. 185.10.45.82)
   │  TCP 3389 → 94.130.51.188
   ▼
CHR-HZ-01 (192.168.2.1)  dst-nat → 192.168.101.10:3389   [comment tm-e1c.ca-ibm.org]
   │  OSPF route 192.168.101.0/24 via 10.10.30.2%wg-asb.b2 (WireGuard)
   ▼
Router.asb.b2 (CCR2004, 192.168.101.254, vlan101)
   │  L2: VLAN 101 → ICX6610 (192.168.50.240) → asb-07d vmbr0 (vlan-aware)
   ▼
asb-07d (192.168.40.9): vmbr0 + tap102i0, firewall=1, tag=101
   ▼
VM 102 asb-rds-e1c — 192.168.101.10:3389
```

Обратный путь: ВМ → шлюз `192.168.101.254` → mangle `mark-routing` → таблица `table4-HZ` →
`10.10.30.1%wg-hetzner-01` → CHR-HZ-01 (обратный NAT) → клиент.

## 1. Сеть / L2

| Место | Настройка | Проверка |
|---|---|---|
| ICX6610 192.168.50.240 | `vlan 101 name VLAN101`; `tagged ethe 1/1/1 to 1/1/48, 1/2/1 to 1/2/10, 1/3/1 to 1/3/8`; `write memory` | `show vlan 101` — 66 портов (48+10+8) |
| asb-07d `vmbr0` | bridge-vlan-aware yes, `bridge-vids 2-4094`, порт nic4 | `/etc/network/interfaces` |
| VM 102 `102.conf` | `net0: virtio=BC:24:11:78:F4:CA,bridge=vmbr0,firewall=1,tag=101` | `qm config 102` |
| Router.asb.b2 | `vlan101` добавлен в interface list **LAN** (18.12.2026 — это и починило доступ, см. «Грабли») | `/interface list member print` |

## 2. Firewall Proxmox (asb-07d, `pve-firewall` enabled/running)

Файлы: `/etc/pve/firewall/cluster.fw` (ipset'ы) и `/etc/pve/firewall/102.fw` (правила ВМ).
Модель: `policy_out: DROP` — наружу только перечисленное; PVE сам вставляет
`ESTABLISHED,RELATED ACCEPT` и `INVALID DROP` в обе стороны, поэтому явные правила пишутся только на NEW.

### ipset'ы в `cluster.fw`

| ipset | Адреса | Назначение |
|---|---|---|
| `dns` | 192.168.40.2, 192.168.40.28, 192.168.40.44 | DNS: DC + Pi-hole tm-host1/tm-host2 |
| `dc` | 192.168.2.2 (EU-DC1), 192.168.40.2 (asb-dc2) | домен: DNS/Kerberos/LDAP/SMB/RPC/NTP |
| `e1c` | 192.168.30.32 (e1c-srv), 192.168.40.40 (asb-e1c-srv2) | 1С: 1540, 1541, 1545, 1560-1591, 80, 443 |
| `smb` | 192.168.40.5 (asb-fs1), 192.168.30.222 и 192.168.20.1 (cai-obmenka) | файловые шары |
| `broker` | 192.168.40.34 (asb-rds-admin) | RD Connection Broker + RD Licensing |

GC1 192.168.30.9 из `dc` исключён — узел не существует.

### `102.fw` (состояние на 18.12.2026 15:30)

```
[OPTIONS]
ipfilter: 1
dhcp: 0
enable: 1
policy_out: DROP
policy_in: ACCEPT      # ← было DROP; изменено вручную в GUI 18.12 15:30

[IPSET ipfilter-net0]
192.168.101.10

[RULES]
OUT ACCEPT -p icmp -icmp-type echo-request # ping
OUT ACCEPT -dest +dns  -p udp -dport 53
OUT ACCEPT -dest +dns  -p tcp -dport 53
OUT ACCEPT -dest +dc   -p udp/tcp -dport 53   # DNS на DC
OUT ACCEPT -dest +dc   -p tcp/udp -dport 88,464
OUT ACCEPT -dest +dc   -p tcp -dport 389,636,3268,3269
OUT ACCEPT -dest +dc   -p tcp -dport 135,139,445
OUT ACCEPT -dest +dc   -p udp -dport 137,138,123       # NetBIOS, NTP
OUT ACCEPT -dest +dc   -p tcp -dport 49152:65535       # RPC dynamic
OUT ACCEPT -dest +e1c  -p tcp -dport 1540,1541,1545,1560:1591,80,443
OUT ACCEPT -dest 192.168.30.35 -p tcp/udp -dport 3389  # e1c-rdp
OUT ACCEPT -dest 192.168.30.35 -p tcp -dport 5900:5901 # VNC
OUT ACCEPT -dest +smb  -p tcp -dport 445,139,135,49152:65535
OUT ACCEPT -dest +smb  -p udp -dport 137,138
OUT ACCEPT -dest +broker -p tcp -dport 135,139,445,5985,49152:65535
OUT ACCEPT -dest +broker -p udp -dport 137,138
IN  ACCEPT -p tcp -dport 3389          # RDP
IN  ACCEPT -p udp -dport 3389          # RDP UDP
IN  ACCEPT -p icmp -icmp-type echo-request
IN  ACCEPT -source +broker -p tcp -dport 135,139,445,5985,49152:65535
IN  ACCEPT -source +broker -p udp -dport 137,138
IN  ACCEPT -source 192.168.40.35 -p tcp -dport 135,139,445,5985,49152:65535   # hermes: WinRM/диагностика
IN  ACCEPT -source 192.168.40.35 -p udp -dport 137,138
```

(В файле правила записаны по одному на порт — здесь сгруппированы для читабельности.)

### Что даёт `ipfilter: 1` и `dhcp: 0`

- `ipfilter: 1` → `IPSET ipfilter-net0 = 192.168.101.10`: iptables `tap102i0-OUT` режет любой пакет с чужим
  source-IP (`! --match-set PVEFW-102-ipfilter-net0-v4 src -j DROP`) — ВМ не может подменить адрес.
- Автоматический **macfilter**: `! --mac-source bc:24:11:78:f4:ca -j DROP`.
- `dhcp: 0` — DHCP-запросы ВМ дропаются (адрес статический).

### Проверка из ВМ (18.12.2026, до фикса доступа)

| Открыто | Закрыто |
|---|---|
| DNS 192.168.40.28:53; asb-dc2 192.168.40.2:445; EU-DC1 192.168.2.2:88; 1С 192.168.40.40:1540, 192.168.30.32:1541; e1c-rdp 192.168.30.35:3389; asb-fs1 192.168.40.5:445; cai-obmenka 192.168.30.222/192.168.20.1:445; asb-rds-admin 192.168.40.34:445/5985 | asb-07d 192.168.40.9:8006; 192.168.40.35:139; 1.1.1.1:443; 192.168.30.9:3268 |

Команды проверки на гипервизоре:

```bash
pve-firewall compile            # синтаксис
pve-firewall status             # enabled/running
iptables -t nat -L tap102i0-OUT   # ждём macfilter + ipfilter
ipset list PVEFW-102-ipfilter-net0-v4
tcpdump -i nic4 -nn "vlan 101 and tcp port 3389"   # трафик туннеля
```

### Замечания

- **`policy_in: ACCEPT`** — на момент записи (18.12 15:30) входящие не фильтруются: пускают
  ipfilter/macfilter и коннектрак. Рекомендуется вернуть `DROP` (IN-правила для 3389/ICMP/broker уже есть).
- Логирование дропов не включалось (решение пользователя).
- Windows Update/WSUS исходящие не открывались; NTP разрешён только к DC (порт 123, политики с контроллера домена).
- TZ ВМ сейчас `Russian Standard Time` (UTC+3), площадка — UTC+5 (влияет на сопоставление логов).

## 3. Маршрутизация: Router.asb.b2 (CCR2004, 192.168.101.254)

```
/ip firewall mangle add chain=prerouting src-address=192.168.101.10 \
  dst-address-list=!tm-ip-list action=mark-routing new-routing-mark=table4-HZ \
  passthrough=no comment="asb-rds-e1c"
/ip route add dst-address=0.0.0.0/0 gateway=10.10.30.1%wg-hetzner-01 routing-table=table4-HZ
```

- Всё, что ВМ шлёт **не в локальные сети** (`!tm-ip-list`), уходит в туннель к CHR-HZ-01
  (`table4-HZ` → `10.10.30.1%wg-hetzner-01`), где срабатывает обратный NAT.
- **Правило должно стоять ДО** правила `dst-address=185.10.45.0/24 → table1-SL4 (passthrough=no)`:
  иначе ответный трафик к клиенту 185.10.45.82 уходил в SL4 и TCP-handshake не завершался
  (18.12 правило поднято на первую позицию: `/ip firewall mangle move [find comment="asb-rds-e1c"] destination=0`).
- `vlan101` в interface list `LAN` (иначе трафик с/на VLAN101 не подпадал под LAN-правила —
  именно это и блокировало RDP; добавлено 18.12 в GUI).

## 4. Публикация через CHR-HZ-01 (192.168.2.1 / 94.130.51.188)

```
/ip firewall nat add chain=dstnat protocol=tcp dst-address=94.130.51.188 dst-port=3389 \
  src-address-list="White list" action=dst-nat to-addresses=192.168.101.10 to-ports=3389 \
  log=yes comment="tm-e1c.ca-ibm.org"
```

- Доступ только с адресов из `White list` (на 18.12: 188.124.56.122, 188.124.56.126, 94.130.51.161,
  185.10.45.82 — последний добавлен 18.12 09:43 UTC под этого клиента).
- Маршрут к ВМ: OSPF `192.168.101.0/24` через `10.10.30.2%wg-asb.b2` (WireGuard Ашхабад ↔ Hetzner).
  С самой CHR: `ping 192.168.101.10` ок, TCP 3389 до ВМ отвечает (проверено `/tool fetch` 18.12).
- Прочее на CHR не менялось: forward-цепочка по умолчанию accept после `established/related`;
  `anti-abuse №31` (RFC1918 в WAN) не мешает — dst к клиенту публичный.

## 5. Что открыто на самой ВМ

- RDP 3389 (TCP/UDP) — слушают все интерфейсы, `fDenyTSConnections=0`.
- WinRM 5985 — только для `asb-rds-admin` (192.168.40.34) и `hermes` (192.168.40.35) — см. IN-правила.
- Установлены роли RSAT (50 фич) + GPMC.
- Доменная учётка `CAI\hermes` (UPN `hermes@ca-ibm.org`) — WinRM/администрирование; пароль — в
  `~/.hermes/secrets/cai-hermes.env`.
- Проверка 18.12 13:35: сессия `CAI\sr` переподключилась с `185.10.45.82`, Established
  `192.168.101.10:3389 ↔ 185.10.45.82:63993`.

## Грабли 18.12.2026 (почему не шёл RDP через туннель)

1. С PVE было видно: SYN от `185.10.45.82` доходит (VLAN 101), ВМ отвечает SYN-ACK, но ACK от клиента
   не приходит — хендшейк висел 3 попытки; ping/`tracert` из ВМ до 185.10.45.82 при этом работали,
   но `tracert` шёл через `10.1.0.1` (SL4) вместо `10.10.30.1` (Hetzner).
   Причина: mangle-правило `dst-address=185.10.45.0/24 → table1-SL4` стояло выше правила `asb-rds-e1c`
   и перехватывало ответный SYN-ACK. Исправлено переносом правила `asb-rds-e1c` наверх.
2. После этого оставался вопрос прохода через VLAN101: `vlan101` не был в interface list `LAN` на
   Router.asb.b2 → добавление vlan101 в LAN и дало рабочий RDP (пользователь сделал сам в Winbox).
3. Попутно проверено: на ВМ `policy_in` кто-то поменял на ACCEPT (15:30), TZ UTC+3.

## Открытые вопросы

- Вернуть `policy_in: DROP` в `102.fw` (сейчас ACCEPT).
- TZ ВМ → Asia/Yekaterinburg (UTC+5).
- RDS-валидация ролей (broker/licensing на asb-rds-admin) до конца не перепроверена после включения CredSSP.

## Связанные страницы

- [[entities/192-168-40-34-asb-rds-admin]]
- [[entities/192-168-40-9-asb-07d-esxi]]
- [[entities/192-168-50-240-icx6610]]
- [[entities/192-168-2-1-chr-hz-01]]
- [[entities/192-168-100-254-mikrotik]]
