#!/bin/bash

echo "=========================================="
echo "      CSEC CYBERSECURITY CLUB"
echo "    MonitorsTwo Lab Reset Script"
echo ""
echo "       Created by: Natnael Tariku"
echo "=========================================="
echo ""

if [ "$EUID" -ne 0 ]; then
    echo "[!] Please run with sudo: sudo ./reset-lab.sh"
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

echo "[*] Stopping lab..."
cd "$SCRIPT_DIR/../../lab"
$DOCKER_COMPOSE down

echo "[*] Cleaning up..."
docker volume prune -f >/dev/null 2>&1

echo "[*] Restarting lab..."
$DOCKER_COMPOSE up -d

echo "[*] Waiting..."
sleep 15

echo "[*] Generating new flags..."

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
Reset: $(date)
Created by: Natnael Tariku

User Flag: $USER_FLAG
Root Flag: $ROOT_FLAG
========================================
FLAGSEOF

chmod 600 "$FLAGS_FILE"

echo ""
echo "=========================================="
echo "         Lab Reset Complete!"
echo "=========================================="
echo ""
echo "🏆 New Flags:"
echo "  • User: $USER_FLAG"
echo "  • Root: $ROOT_FLAG"
echo ""
echo "✅ Ready for next attendee!"
echo "=========================================="
