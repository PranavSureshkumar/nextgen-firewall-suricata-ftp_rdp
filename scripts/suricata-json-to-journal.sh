#!/bin/bash
# suricata-json-to-journal.sh — stream Suricata eve.json alerts to systemd journal.

EVE=/var/log/suricata/eve.json

[ -f "$EVE" ] || exit 0

tail -Fn0 "$EVE" | while read -r line; do
    echo "$line" | jq -c 'select(.event_type=="alert")' | while read -r alert; do
        TIMESTAMP=$(echo "$alert" | jq -r '.timestamp')
        SIGNATURE=$(echo "$alert" | jq -r '.alert.signature')
        SRC=$(echo "$alert" | jq -r '.src_ip')
        SPORT=$(echo "$alert" | jq -r '.src_port')
        DST=$(echo "$alert" | jq -r '.dest_ip')
        DPORT=$(echo "$alert" | jq -r '.dest_port')
        PAYLOAD=$(echo "$alert" | jq -r '.payload_printable // "-"')
        logger -t SURICATA "[$TIMESTAMP] $SIGNATURE $SRC:$SPORT -> $DST:$DPORT | $PAYLOAD"
    done
done

