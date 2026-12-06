#!/bin/bash

echo "=========================================="
echo "      CSEC CYBERSECURITY CLUB"
echo "  MonitorsTwo Lab - Simulated Deployment"
echo ""
echo "       Created by: Natnael Tariku"
echo "=========================================="
echo ""
echo "Mode: CVE-2021-41091 SIMULATION"
echo "Works with: Any Docker version"
echo ""

if [ "$EUID" -ne 0 ]; then
    echo "[!] Please run with sudo: sudo ./deploy-lab-simulated.sh"
    exit 1
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Detect Docker Compose command (V2 uses "docker compose", V1 uses "docker-compose")
if docker compose version >/dev/null 2>&1; then
    DOCKER_COMPOSE="docker compose"
    echo "[*] Detected Docker Compose V2"
elif docker-compose --version >/dev/null 2>&1; then
    DOCKER_COMPOSE="docker-compose"
    echo "[*] Detected Docker Compose V1"
else
    echo "[!] Docker Compose not found. Please install docker-compose."
    exit 1
fi

# Check Docker
if ! docker ps >/dev/null 2>&1; then
    echo "[!] Docker is not running. Please start Docker first."
    exit 1
fi

echo "[*] Docker version: $(docker --version | awk '{print $3}')"
echo "[*] This deployment uses SIMULATION (safe for any Docker version)"
echo ""

# Stop existing containers
cd "$SCRIPT_DIR/../../lab"
echo "[*] Stopping existing containers..."
$DOCKER_COMPOSE down 2>/dev/null

# Start containers
echo "[*] Starting lab containers..."
$DOCKER_COMPOSE up -d --build

if [ $? -ne 0 ]; then
    echo "[!] Failed to start containers."
    exit 1
fi

echo "[*] Waiting for services..."
sleep 15

# Create marcus user
if ! id marcus >/dev/null 2>&1; then
    echo "[*] Creating marcus user on host..."
    useradd -m -s /bin/bash marcus
    echo "marcus:funkymonkey" | chpasswd
    echo "[+] Marcus user created (password: funkymonkey)"
else
    echo "[*] Marcus user exists"
    echo "marcus:funkymonkey" | chpasswd
    echo "[+] Password reset to: funkymonkey"
fi

# SIMULATE CVE-2021-41091 by opening overlay permissions
echo "[*] Simulating CVE-2021-41091..."
chmod 755 /var/lib/docker 2>/dev/null
chmod 755 /var/lib/docker/overlay2 2>/dev/null
echo "[+] Overlay2 permissions configured (simulation mode)"

# Generate flags
echo "[*] Generating CSEC challenge flags..."
CURRENT_YEAR=$(date +%Y)
USER_RANDOM=$(openssl rand -hex 6)
USER_FLAG="CSEC{cybersec_warrior_${CURRENT_YEAR}_${USER_RANDOM}}"
echo "$USER_FLAG" > /home/marcus/user.txt
chown marcus:marcus /home/marcus/user.txt
chmod 600 /home/marcus/user.txt

ROOT_RANDOM=$(openssl rand -hex 6)
ROOT_FLAG="CSEC{root_access_mastered_${CURRENT_YEAR}_${ROOT_RANDOM}}"
echo "$ROOT_FLAG" > /root/root.txt
chmod 600 /root/root.txt

# Save flags
FLAGS_FILE="$SCRIPT_DIR/current-flags.txt"
cat > "$FLAGS_FILE" << FLAGSEOF
========================================
CSEC MonitorsTwo Lab - Challenge Flags
========================================
Deployment: $(date)
Mode: SIMULATED (CVE-2021-41091)
Created by: Natnael Tariku

User Flag: $USER_FLAG
Root Flag: $ROOT_FLAG

Locations:
  - /home/marcus/user.txt
  - /root/root.txt
========================================
FLAGSEOF

chmod 600 "$FLAGS_FILE"

echo ""
echo "=========================================="
echo "    Lab Deployment Successful!"
echo "=========================================="
echo ""
echo "🎯 Deployment Mode: SIMULATED"
echo "   Docker escape works via permission simulation"
echo ""
echo "🌐 Lab Access:"
echo "  • URL: http://127.0.0.1:8080/cacti/"
echo "  • Login: admin / @CSECCYBERLAB1"
echo ""
echo "🏆 Challenge Flags:"
echo "  • User: $USER_FLAG"
echo "  • Root: $ROOT_FLAG"
echo ""
echo "💾 Flags saved to: $FLAGS_FILE"
echo ""
echo "🛑 To stop: cd $SCRIPT_DIR/../../lab && $DOCKER_COMPOSE down"
echo "🔄 To reset: sudo $SCRIPT_DIR/../reset-lab.sh"
echo ""
echo "=========================================="
echo "Lab created by Natnael Tariku"
echo "CSEC Cybersecurity Club"
echo "LinkedIn: https://www.linkedin.com/in/natnael-tariku/"
echo "Happy Hacking! 🔐"
echo "=========================================="
