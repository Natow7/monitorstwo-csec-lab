#!/bin/bash

echo "=========================================="
echo "      CSEC CYBERSECURITY CLUB"
echo "      MonitorsTwo Lab - Stop"
echo ""
echo "       Created by: Natnael Tariku"
echo "=========================================="
echo ""

if [ "$EUID" -ne 0 ]; then
    echo "[!] Please run with sudo: sudo ./stop-lab.sh"
    exit 1
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

cd "$SCRIPT_DIR/lab"

echo "[*] Stopping lab containers..."
docker compose stop

echo ""
echo "=========================================="
echo "         Lab Stopped Successfully!"
echo "=========================================="
echo ""
echo "🔄 To restart: sudo ./start-lab.sh"
echo "🔄 To reset flags: sudo ./reset-lab.sh"
echo "🗑️  To remove completely: cd lab && sudo docker compose down"
echo "=========================================="
