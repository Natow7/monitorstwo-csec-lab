#!/bin/bash

echo "=========================================="
echo "      CSEC CYBERSECURITY CLUB"
echo "     MonitorsTwo Lab - Start"
echo ""
echo "       Created by: Natnael Tariku"
echo "=========================================="
echo ""

if [ "$EUID" -ne 0 ]; then
    echo "[!] Please run with sudo: sudo ./start-lab.sh"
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

# Check if already deployed
if [ ! -f "$SCRIPT_DIR/../../lab/docker-compose.yml" ]; then
    echo "[!] Lab not deployed yet!"
    echo ""
    echo "First run deployment:"
    echo "  sudo ./deploy-lab-simulated.sh"
    echo ""
    exit 1
fi

cd "$SCRIPT_DIR/../../lab"

# Check if containers exist
if ! $DOCKER_COMPOSE ps | grep -q "lab-cacti-portable"; then
    echo "[!] Lab containers not found!"
    echo ""
    echo "Run deployment first:"
    echo "  sudo ./deploy-lab-simulated.sh"
    echo ""
    exit 1
fi

echo "[*] Starting lab containers..."
$DOCKER_COMPOSE start

echo "[*] Waiting for services to initialize..."
sleep 10

# Check if services are running
if $DOCKER_COMPOSE ps | grep -q "Up"; then
    echo ""
    echo "=========================================="
    echo "         Lab Started Successfully!"
    echo "=========================================="
    echo ""
    echo "🌐 Access: http://localhost:8080/cacti/"
    echo "🔑 Credentials: admin / admin123"
    echo ""
    echo "📖 Walkthrough: See CHEAT-SHEET.md"
    echo ""
    echo "🛑 To stop: sudo ./stop-lab.sh"
    echo "=========================================="
else
    echo ""
    echo "[!] Failed to start lab. Check Docker logs:"
    echo "    $DOCKER_COMPOSE -f ../../lab/docker-compose.yml logs"
    exit 1
fi
