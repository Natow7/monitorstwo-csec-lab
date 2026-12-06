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

# Detect Docker Compose command
if docker compose version >/dev/null 2>&1; then
    DOCKER_COMPOSE="docker compose"
elif docker-compose --version >/dev/null 2>&1; then
    DOCKER_COMPOSE="docker-compose"
else
    echo "[!] Docker Compose not found!"
    exit 1
fi

cd "$SCRIPT_DIR/../../lab"

echo "[*] Stopping lab containers..."
$DOCKER_COMPOSE stop

echo ""
echo "=========================================="
echo "         Lab Stopped Successfully!"
echo "=========================================="
echo ""
echo "🔄 To restart: sudo ./start-lab.sh"
echo "🔄 To reset flags: sudo ./reset-lab.sh"
echo "🗑️  To remove completely: cd lab && sudo $DOCKER_COMPOSE down"
echo "=========================================="
