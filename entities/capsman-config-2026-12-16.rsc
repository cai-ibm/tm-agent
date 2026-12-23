# ВНИМАНИЕ: это копия для заметок, RADIUS-секрет вырезан.
# Полный файл с секретом: ~/.hermes/secrets/chr/chr-capsman-apply-2026-12-16.rsc
# =====================================================================
#  CHR.CAPsMAN — конфиг для применения на чистом CHR (RouterOS 7.25.3)
#  Источник: реальный дамп диска ВМ 132 (не реконструкция по логам).
#  Применение:  /import file-name=chr-capsman-apply-2026-12-16.rsc
#  или построчно через консоль/SSH.
#
#  Что внутри:
#    - identity CHR.CAPsMAN, tz Asia/Ashgabat, NTP 192.168.40.28
#    - ether1 = mgmt 192.168.40.213/24, gw 192.168.40.254
#    - ether2 = VLAN 100 (тег на порту PVE) 192.168.100.250/24
#    - RADIUS -> NPS на asb-dc2 (192.168.40.2), общий секрет 24 символа
#    - CAPsMAN (/interface wifi capsman) + security sec-corp-eap (WPA2/WPA3-EAP, PEAP)
#      + datapath dp-cai (local forwarding) + configuration cfg-cai-corp2 (SSID "CAI Corp")
#      + provisioning "all-caps"
#    - 70 статических записей радио (35 двухдиапазонных CAP, MikroTik)
#
#  ВНИМАНИЕ:
#    * country не задан (в экспорте comment=Restored-noCountry) — на части CAP
#      5 ГГц может не подняться, пока не выставлена страна (TM) на радио.
#    * firewall/input-фильтра в конфиге нет — CHR открыт для 192.168.40.0/24
#      и 192.168.100.0/24, сервисы www/telnet/ftp выключены, ssh/api — только с этих подсетей.
#    * секрет RADIUS в открытом виде: файл не выкладывать в общие шары.
# =====================================================================
/interface wifi security
add authentication-types=wpa2-eap,wpa3-eap comment=CAI-Corp-Enterprise eap-methods=peap encryption=ccmp,gcmp group-encryption=ccmp name=sec-corp-eap
/ip service
set ftp disabled=yes
set ssh available-from=192.168.40.0/24,192.168.100.0/24
set telnet disabled=yes
set www disabled=yes
set api available-from=192.168.40.0/24,192.168.100.0/24
/interface wifi capsman
set enabled=yes
/interface wifi datapath
add comment=LocalForwarding name=dp-cai
/ip dns
set servers=192.168.40.28,192.168.40.44
/ip route
add gateway=192.168.40.254
/radius
add address=192.168.40.2 comment=NPS-asb-dc2 secret=<SECRET: ~/.hermes/secrets/capsman-radius.env> service=wireless timeout=3s
/system clock
set time-zone-name=Asia/Ashgabat
/system identity
set name=CHR.CAPsMAN
/system ntp client
set enabled=yes
/system ntp client servers
add address=192.168.40.28
/interface wifi configuration
add comment=Restored-noCountry datapath=dp-cai name=cfg-cai-corp2 security=sec-corp-eap ssid="CAI Corp"
/interface wifi provisioning
add action=create-dynamic-enabled comment=all-caps master-configuration=cfg-cai-corp2
/interface wifi
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi1 radio-mac=F4:1E:57:27:58:20
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi2 radio-mac=D4:01:C3:50:04:2A
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi3 radio-mac=D4:01:C3:50:04:2B
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi4 radio-mac=D4:01:C3:4F:42:5A
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi5 radio-mac=D4:01:C3:4F:42:5B
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi6 radio-mac=F4:1E:57:27:55:36
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi7 radio-mac=D4:01:C3:4F:58:6A
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi8 radio-mac=D4:01:C3:4F:58:6B
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi9 radio-mac=D4:01:C3:4E:D8:9D
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi10 radio-mac=D4:01:C3:4E:D8:9E
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi11 radio-mac=F4:1E:57:29:62:43
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi12 radio-mac=D4:01:C3:4F:22:F7
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi13 radio-mac=D4:01:C3:4F:22:F8
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi14 radio-mac=F4:1E:57:27:59:26
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi15 radio-mac=F4:1E:57:EA:8B:80
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi16 radio-mac=F4:1E:57:EA:8B:81
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi17 radio-mac=D4:01:C3:4D:94:41
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi18 radio-mac=D4:01:C3:4D:94:42
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi19 radio-mac=F4:1E:57:27:5A:0D
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi20 radio-mac=F4:1E:57:29:6B:CC
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi21 radio-mac=D4:01:C3:4F:29:AB
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi22 radio-mac=D4:01:C3:4F:29:AC
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi23 radio-mac=D4:01:C3:4F:4F:EE
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi24 radio-mac=D4:01:C3:4F:4F:EF
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi25 radio-mac=D0:EA:11:86:56:A8
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi26 radio-mac=D0:EA:11:86:56:A9
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi27 radio-mac=D4:01:C3:4F:4A:2C
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi28 radio-mac=D4:01:C3:4F:4A:2D
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi29 radio-mac=F4:1E:57:29:34:E5
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi30 radio-mac=D4:01:C3:50:18:98
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi31 radio-mac=D4:01:C3:50:18:99
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi32 radio-mac=F4:1E:57:EA:14:57
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi33 radio-mac=F4:1E:57:EA:14:58
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi34 radio-mac=D4:01:C3:4F:49:B6
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi35 radio-mac=D4:01:C3:4F:49:B7
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi36 radio-mac=D4:01:C3:4D:98:FD
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi37 radio-mac=D4:01:C3:4D:98:FE
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi38 radio-mac=F4:1E:57:29:3B:59
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi39 radio-mac=F4:1E:57:29:61:3B
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi40 radio-mac=F4:1E:57:29:61:A7
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi41 radio-mac=F4:1E:57:27:53:BD
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi42 radio-mac=F4:1E:57:27:56:39
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi43 radio-mac=D4:01:C3:4F:28:D7
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi44 radio-mac=D4:01:C3:4F:28:D8
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi45 radio-mac=F4:1E:57:EA:83:72
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi46 radio-mac=F4:1E:57:EA:83:73
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi47 radio-mac=D4:01:C3:4F:44:12
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi48 radio-mac=D4:01:C3:4F:44:13
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi49 radio-mac=F4:1E:57:29:60:89
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi50 radio-mac=F4:1E:57:29:61:25
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi51 radio-mac=D4:01:C3:50:04:54
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi52 radio-mac=D4:01:C3:50:04:55
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi53 radio-mac=F4:1E:57:29:60:93
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi54 radio-mac=F4:1E:57:EA:83:F4
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi55 radio-mac=F4:1E:57:EA:83:F5
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi56 radio-mac=D0:EA:11:85:48:C1
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi57 radio-mac=D0:EA:11:85:48:C2
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi58 radio-mac=D4:01:C3:4F:4E:C4
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi59 radio-mac=D4:01:C3:4F:4E:C5
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi60 radio-mac=F4:1E:57:27:55:31
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi61 radio-mac=D4:01:C3:4F:18:AB
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi62 radio-mac=D4:01:C3:4F:18:AC
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi63 radio-mac=D4:01:C3:4F:4D:CA
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi64 radio-mac=D4:01:C3:4F:4D:CB
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi65 radio-mac=F4:1E:57:EA:2A:DC
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi66 radio-mac=F4:1E:57:EA:2A:DD
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi67 radio-mac=F4:1E:57:EA:8A:A4
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi68 radio-mac=F4:1E:57:EA:8A:A5
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi69 radio-mac=F4:1E:57:EA:8B:20
add configuration=cfg-cai-corp2 disabled=no name=cap-wifi70 radio-mac=F4:1E:57:EA:8B:21
/ip address
add address=192.168.40.213/24 interface=ether1 network=192.168.40.0
add address=192.168.100.250/24 comment=CAPsMAN-VLAN100 interface=ether2 network=192.168.100.0
/ip dhcp-client
# DHCP-клиент на ether1 был включён, но неактивен (адрес статический .213) — не восстанавливаем
# add interface=ether1 name=client1

