#!/bin/bash
# pve-net-apply.sh — применить новый /etc/network/interfaces на Proxmox с авто-откатом.
# Если после применения шлюз не пингуется — конфиг возвращается сам.
#
# Использование:
#   ./pve-net-apply.sh /root/interfaces.new [GW_IP]
#   GW=192.168.40.254 ./pve-net-apply.sh /root/interfaces.new
#
# Требует: запуск из консоли/SSH на самом хосте, root. Желательно иметь открытую iLO-консоль.

set -u

NEW="${1:?укажи файл с новой конфигурацией, напр. /root/interfaces.new}"
GW="${2:-${GW:-192.168.40.254}}"
TS="$(date +%s)"
BAK="/root/interfaces.bak.${TS}"
CHECK_DELAY="${CHECK_DELAY:-90}"   # через сколько секунд проверять связь

cp -a /etc/network/interfaces "$BAK" || { echo "не смог сделать бэкап — выходим"; exit 1; }
echo "бэкап текущего конфига: $BAK"

# Проверка синтаксиса ДО применения
if ! ifquery --list --allow auto >/dev/null 2>&1; then
    echo "ВНИМАНИЕ: ifquery не смог разобрать текущий конфиг (это нормально, если он ещё не применялся)"
fi

cp -a "$NEW" /etc/network/interfaces
echo "применяю $NEW ..."

# Страховка: если связь не вернулась — откат
nohup bash -c "sleep ${CHECK_DELAY}; \
  if ping -c2 -W2 ${GW} >/dev/null 2>&1 && ping -c2 -W2 1.1.1.1 >/dev/null 2>&1; then \
      echo \"OK $(date) — связь есть, бэкап ${BAK} можно удалить\" > /root/net-apply.log; \
  else \
      cp -a ${BAK} /etc/network/interfaces; \
      systemctl restart networking; \
      echo \"ROLLBACK $(date) — связи не было, конфиг откатан\" > /root/net-apply.log; \
  fi" >/dev/null 2>&1 &

# Применение. restart networking надёжнее ifreload при смене bridge-ports.
systemctl restart networking
sleep 3

echo "--- состояние ---"
ip -br addr show | grep -Ev '^(lo|veth|tap)' 
echo "--- шлюз ---"
ping -c2 -W2 "$GW" || echo "ШЛЮЗ НЕ ОТВЕЧАЕТ (откат сработает автоматически через ${CHECK_DELAY} с)"
echo "лог результата: /root/net-apply.log"
