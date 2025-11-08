#!/bin/bash
# firewall_setup.sh
# Creates iptables chains BLACKLIST-FTP and BLACKLIST-RDP, sets logging and persistence.

set -e

echo "[*] Creating iptables blacklist chains and persistent rules..."

iptables -nL BLACKLIST-FTP >/dev/null 2>&1 || iptables -N BLACKLIST-FTP
iptables -nL BLACKLIST-RDP >/dev/null 2>&1 || iptables -N BLACKLIST-RDP

if ! iptables -S BLACKLIST-FTP | grep -q -- "-j LOG --log-prefix \"BLACKLIST-FTP\""; then
    iptables -I BLACKLIST-FTP -j LOG --log-prefix "BLACKLIST-FTP" --log-level info
fi
if ! iptables -S BLACKLIST-FTP | grep -q -- "-j DROP"; then
    iptables -A BLACKLIST-FTP -j DROP
fi

if ! iptables -S BLACKLIST-RDP | grep -q -- "-j LOG --log-prefix \"BLACKLIST-RDP\""; then
    iptables -I BLACKLIST-RDP -j LOG --log-prefix "BLACKLIST-RDP" --log-level info
fi
if ! iptables -S BLACKLIST-RDP | grep -q -- "-j DROP"; then
    iptables -A BLACKLIST-RDP -j DROP
fi

if ! iptables -C INPUT -i eth0 -p tcp --dport 21 -j BLACKLIST-FTP 2>/dev/null; then
    iptables -I INPUT -i eth0 -p tcp --dport 21 -j BLACKLIST-FTP
fi
if ! iptables -C INPUT -i eth0 -p tcp --dport 3389 -j BLACKLIST-RDP 2>/dev/null; then
    iptables -I INPUT -i eth0 -p tcp --dport 3389 -j BLACKLIST-RDP
#!/bin/bash
# firewall_setup.sh
# Creates iptables chains BLACKLIST-FTP and BLACKLIST-RDP, sets logging and persistence.

set -e

echo "[*] Creating iptables blacklist chains and persistent rules..."

iptables -nL BLACKLIST-FTP >/dev/null 2>&1 || iptables -N BLACKLIST-FTP
iptables -nL BLACKLIST-RDP >/dev/null 2>&1 || iptables -N BLACKLIST-RDP

if ! iptables -S BLACKLIST-FTP | grep -q -- "-j LOG --log-prefix \"BLACKLIST-FTP\""; then
    iptables -I BLACKLIST-FTP -j LOG --log-prefix "BLACKLIST-FTP" --log-level info
fi
if ! iptables -S BLACKLIST-FTP | grep -q -- "-j DROP"; then
    iptables -A BLACKLIST-FTP -j DROP
fi

if ! iptables -S BLACKLIST-RDP | grep -q -- "-j LOG --log-prefix \"BLACKLIST-RDP\""; then
    iptables -I BLACKLIST-RDP -j LOG --log-prefix "BLACKLIST-RDP" --log-level info
fi
if ! iptables -S BLACKLIST-RDP | grep -q -- "-j DROP"; then
    iptables -A BLACKLIST-RDP -j DROP
fi

if ! iptables -C INPUT -i eth0 -p tcp --dport 21 -j BLACKLIST-FTP 2>/dev/null; then
    iptables -I INPUT -i eth0 -p tcp --dport 21 -j BLACKLIST-FTP
fi
if ! iptables -C INPUT -i eth0 -p tcp --dport 3389 -j BLACKLIST-RDP 2>/dev/null; then
    iptables -I INPUT -i eth0 -p tcp --dport 3389 -j BLACKLIST-RDP
fi

echo "[*] Installing iptables-persistent and saving rules..."
DEBIAN_FRONTEND=noninteractive apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y iptables-persistent
iptables-save > /etc/iptables/rules.v4

echo "[*] Firewall setup complete."
iptables -L BLACKLIST-FTP -n --line-numbers
iptables -L BLACKLIST-RDP -n --line-numbers

