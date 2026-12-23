# !!! УСТАРЕЛО (16.12.2026): настоящий конфиг найден на диске ВМ 132 chr-capsman
#     → entities/capsman-config-2026-12-16.rsc (полный — ~/.hermes/secrets/chr/chr-capsman-apply-2026-12-16.rsc).
#     Этот файл оставлен как след реконструкции по логам NPS — не применять.
#
# CHR.CAPsMAN — восстановленная конфигурация (черновик, 15.12.2026)
# Собрано по журналам NPS (Security.evtx от asb-nps) и остаткам данных.
# ВНИМАНИЕ: диск старого CAPsMAN зашифрован целиком — конфига нет, это реконструкция.
# Плейсхолдеры: <RADIUS_SECRET>, <GW_100>, <NPS_IP> — заполнить перед применением.

# 1) Сеть: одна карта, VLAN 100, адрес 192.168.100.250 (как было)
/interface bridge add name=bridge-vlan100 comment="uplink VLAN100"
/interface bridge port add bridge=bridge-vlan100 interface=ether1
/ip address add address=192.168.100.250/24 interface=bridge-vlan100 comment="CAPsMAN (было)"
/ip route add gateway=<GW_100>
/ip dns set servers=192.168.40.28,192.168.40.44 allow-remote-requests=no
/ip service disable telnet,ftp,www,api
/ip service set ssh address=192.168.40.0/24,192.168.100.0/24

# 2) RADIUS на NPS (asb-nps.ca-ibm.org)
/radius add service=wireless address=<NPS_IP> secret=<RADIUS_SECRET> \
    authentication-port=1812 accounting-port=1813 timeout=3s comment="NPS asb-nps"
/radius incoming set accept=no

# 3) CAPsMAN
#    Вариант A (новый пакет wifi, RouterOS 7.13+): /interface wifi capsman
#    Вариант B (легаси wireless):                    /caps-man manager
#    Выбор зависит от моделей CAP (проверить, зарегистрируется ли CAP на /caps-man).
/caps-man manager set enabled=yes certificate=auto
/caps-man manager interface add interface=bridge-vlan100 forbid=no

# 4) Каналы (частотный план подбирался под площадку — восстановить по факту)
/caps-man channel add name=ch-2g band=2ghz-g/n width=20mhz frequency=2412,2437,2462
/caps-man channel add name=ch-5g band=5ghz-a/n/ac width=20/40/80mhz frequency=5180,5220,5260,5500,5580,5745

# 5) Datapath: VLAN приходит из RADIUS (Tunnel-Pvt-Group-ID), клиенты — локально
/caps-man datapath add name=dp-radius local-forwarding=no client-to-client-forwarding=yes \
    vlan-mode=use-tag comment="VLAN из RADIUS (111-117)"

# 6) Безопасность: WPA2/WPA3-Enterprise, PEAP на NPS (+ EAP-TLS для машин)
/caps-man security add name=sec-corp-eap authentication-types=wpa2-eap,wpa3-eap \
    eap-methods=peap encryption=aes-ccm radius-eap-accounting=yes \
    radius-mac-authentication=no group-encryption=aes-ccm

# 7) Конфигурация SSID (единственный SSID по логам — "CAI Corp")
/caps-man configuration add name=cfg-cai-corp ssid="CAI Corp" \
    security=sec-corp-eap datapath=dp-radius channel=ch-5g

# 8) Провизioning для всех CAP
/caps-man provisioning add action=create-dynamic-enabled \
    master-configuration=cfg-cai-corp name-format=identity
# при двухдиапазонных CAP — добавить slave-configurations с 2.4 ГГц

# 9) Сервисное
/system identity set name=CHR.CAPsMAN
/system clock set time-zone-name=Asia/Ashgabat
/system ntp client set enabled=yes servers=192.168.40.28
/snmp set enabled=yes contact=it@ca-ibm.org location="Ashgabat DC"
/tool mac-server set allowed-interface-list=none
/tool mac-winbox set allowed-interface-list=none

# 10) Проверка после применения
# /caps-man remote-cap print          — сколько CAP зарегистрировалось (по логам было 73 радио)
# /log print where topics~"caps"
# /export show-sensitive file=capsman-restored-2026-12-15
