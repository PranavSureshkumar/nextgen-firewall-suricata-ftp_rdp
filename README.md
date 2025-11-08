# Next-Generation Firewall + Suricata — Automated FTP & RDP blocking (iptables)

Sensor (Kali): 192.168.64.3  
Attacker (Windows VM): 192.168.64.4

This repo uses **iptables** (not nftables) to implement blacklist chains `BLACKLIST-FTP` and `BLACKLIST-RDP`.
Suricata runs on the sensor and writes `eve.json` and `fast.log`. `jq` parses alerts and the scripts add offending IPs
to the iptables blacklist chains and persist them with `iptables-persistent`.

## Quick deploy (on Kali sensor)
1. Install packages:
   ```bash
   sudo apt update
   sudo apt install -y iptables iptables-persistent suricata jq netcat

