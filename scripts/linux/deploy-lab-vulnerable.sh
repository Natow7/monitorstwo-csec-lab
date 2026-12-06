#!/bin/bash

echo "=========================================="
echo "      CSEC CYBERSECURITY CLUB"
echo "  MonitorsTwo Lab - Vulnerable Deployment"
echo ""
echo "       Created by: Natnael Tariku"
echo "=========================================="
echo ""
echo "⚠️  WARNING: VULNERABLE DOCKER INSTALLATION"
echo ""
echo "This will:"
echo "  1. Remove current Docker"
echo "  2. Install Docker 20.10.8 (VULNERABLE)"
echo "  3. Deploy the lab with native CVE-2021-41091"
echo ""
echo "Only use on ISOLATED TEST SYSTEMS!"
echo ""
read -p "Type 'I UNDERSTAND THE RISKS' to continue: " confirm

if [ "$confirm" != "I UNDERSTAND THE RISKS" ]; then
    echo ""
    echo "❌ Deployment cancelled."
    echo "✅ Use safe deployment: sudo ./deploy-lab-simulated.sh"
    exit 1
fi

if [ "$EUID" -ne 0 ]; then
    echo "Please run with sudo"
    exit 1
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Detect Docker Compose command (V2 uses "docker compose", V1 uses "docker-compose")
detect_docker_compose() {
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
}

echo ""
echo "=============================================="
echo "STEP 1: Installing Vulnerable Docker 20.10.8"
echo "=============================================="
echo ""

# Detect OS
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
    VERSION=$VERSION_ID
else
    echo "❌ Cannot detect OS"
    exit 1
fi

echo "OS: $OS $VERSION"

# Remove current Docker if exists
if command -v docker &> /dev/null; then
    CURRENT_VERSION=$(docker --version | awk '{print $3}' | tr -d ',')
    echo "Current Docker: $CURRENT_VERSION"
    echo "Removing..."
    systemctl stop docker
    apt-get remove -y docker-ce docker-ce-cli containerd.io docker-compose-plugin 2>/dev/null
    apt-get purge -y docker-ce docker-ce-cli containerd.io 2>/dev/null
    echo "✅ Docker removed"
fi

# Install dependencies
echo "Installing dependencies..."
apt-get update -qq
apt-get install -y ca-certificates curl gnupg lsb-release -qq

# Add Docker repository
mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/$OS/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$OS \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -qq

# Install Docker 20.10.8
echo "Installing Docker 20.10.8 (vulnerable)..."
apt-get install -y \
    docker-ce=5:20.10.8~3-0~$OS-$(lsb_release -cs) \
    docker-ce-cli=5:20.10.8~3-0~$OS-$(lsb_release -cs) \
    containerd.io -qq

if [ $? -ne 0 ]; then
    echo "❌ Docker installation failed!"
    exit 1
fi

# Hold version
apt-mark hold docker-ce docker-ce-cli

# Start Docker
systemctl start docker
systemctl enable docker
sleep 3

INSTALLED_VERSION=$(docker --version | awk '{print $3}' | tr -d ',')
echo "✅ Docker $INSTALLED_VERSION installed (VULNERABLE)"

echo ""
echo "=============================================="
echo "STEP 2: Deploying Lab Environment"
echo "=============================================="
echo ""

# Detect Docker Compose version
detect_docker_compose

# Stop existing containers
cd "$SCRIPT_DIR/../../lab"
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

# NO permission simulation needed - CVE exists natively!
echo "[*] CVE-2021-41091 exists NATIVELY in Docker 20.10.8"
echo "[+] No simulation needed - real vulnerability present"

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
Mode: VULNERABLE (CVE-2021-41091 NATIVE)
Docker Version: $INSTALLED_VERSION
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
echo "⚠️  Deployment Mode: VULNERABLE"
echo "   Docker 20.10.8 with NATIVE CVE-2021-41091"
echo "   Your system has a REAL security vulnerability"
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
echo "⚠️  To restore secure Docker later:"
echo "   sudo apt-mark unhold docker-ce docker-ce-cli"
echo "   sudo apt-get update"
echo "   sudo apt-get install --only-upgrade docker-ce docker-ce-cli"
echo ""
echo "=========================================="
echo "Lab created by Natnael Tariku"
echo "CSEC Cybersecurity Club"
echo "LinkedIn: https://www.linkedin.com/in/natnael-tariku/"
echo "Happy Hacking! 🔐"
echo "=========================================="
