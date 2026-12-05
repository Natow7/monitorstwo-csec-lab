#!/bin/bash

echo "=========================================="
echo "      CSEC CYBERSECURITY CLUB"
echo "    MonitorsTwo Lab Setup Script"
echo ""
echo "       Created by: Natnael Tariku"
echo "=========================================="
echo ""

if [ "$EUID" -ne 0 ]; then
    echo "[!] Please run with sudo: sudo ./deploy-lab.sh"
    exit 1
fi

ACTUAL_USER=${SUDO_USER:-$USER}
ACTUAL_HOME=$(eval echo ~$ACTUAL_USER)

if ! docker ps >/dev/null 2>&1; then
    echo "[!] Docker is not running. Please start Docker first."
    exit 1
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR/lab"

echo "[*] Stopping any existing lab containers..."
docker-compose down 2>/dev/null

echo "[*] Starting CSEC lab containers..."
docker-compose up -d

if [ $? -ne 0 ]; then
    echo "[!] Failed to start containers."
    exit 1
fi

echo "[*] Waiting for services to initialize..."
sleep 15

if ! id marcus >/dev/null 2>&1; then
    echo "[*] Creating marcus user..."
    useradd -m -s /bin/bash marcus
    echo "marcus:funkymonkey" | chpasswd
    echo "[+] Marcus user created"
else
    echo "[*] Marcus user exists"
    echo "marcus:funkymonkey" | chpasswd
    echo "[+] Password reset"
fi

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

FLAGS_FILE="$SCRIPT_DIR/current-flags.txt"
cat > "$FLAGS_FILE" << FLAGSEOF
========================================
CSEC MonitorsTwo Lab - Challenge Flags
========================================
Deployment: $(date)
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
echo "       Lab Deployment Successful!"
echo "=========================================="
echo ""
echo "🎯 CSEC Lab Access:"
echo "  • URL: http://127.0.0.1:8080/cacti/"
echo "  • Login: admin / @CSECCYBERLAB1"
echo ""
echo "🏆 Challenge Flags:"
echo "  • User: $USER_FLAG"
echo "  • Root: $ROOT_FLAG"
echo ""
echo "💾 Flags saved to: $FLAGS_FILE"
echo ""
echo "=========================================="
echo "Lab created by Natnael Tariku"
echo "CSEC Cybersecurity Club"
echo "Happy Hacking! 🔐"
echo "=========================================="
