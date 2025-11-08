#!/bin/bash
# block_rdp.sh — parse eve.json for SID 1000002 and add source IPs to iptables BLACKLIST-RDP chain.

EVE=/var/log/suricata/eve.json
LOG=/var/log/blocked_ips.log
CHAIN=BLACKLIST-RDP

[ -f "$EVE" ] || exit 0

jq -r 'select(.event_type=="alert" and .alert.sid==1000002) | .src_ip' "$EVE" 2>/dev/null | sort -u | while read -r ip; do
    [ -z "$ip" ] && continue

    case "$ip" in
        127.*|10.*|172.16.*|192.168.*) ;;
        *)
            if ! iptables -C $CHAIN -s "$ip" -j DROP >/dev/null 2>&1; then
                echo "$(date +%F_%T) - Adding RDP block for $ip" >> "$LOG"
                iptables -I $CHAIN 1 -s "$ip" -j LOG --log-prefix "BLACKLIST-RDP " --log-level info
                iptables -I $CHAIN 2 -s "$ip" -j DROP
                iptables-save > /etc/iptables/rules.v4
            fi
            ;;
    esac
done

