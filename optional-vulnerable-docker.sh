#!/bin/bash

echo "=============================================="
echo "⚠️  VULNERABLE DOCKER INSTALLATION SCRIPT"
echo "=============================================="
echo ""
echo "This script installs Docker 20.10.8"
echo "VULNERABLE to CVE-2021-41091"
echo ""
echo "⚠️  WARNINGS:"
echo "  • Your system will have a known security vulnerability"
echo "  • This may break existing Docker containers"
echo "  • Only use on ISOLATED TEST SYSTEMS"
echo "  • NOT for production or personal machines"
echo ""
echo "RECOMMENDED: Use the standard deployment (simulated)"
echo ""
read -p "Type 'I UNDERSTAND THE RISKS' to continue: " confirm

if [ "$confirm" != "I UNDERSTAND THE RISKS" ]; then
    echo ""
    echo "❌ Installation cancelled."
    echo "✅ Use standard deployment: sudo ./deploy-lab.sh"
    exit 1
fi

if [ "$EUID" -ne 0 ]; then
    echo "Please run with sudo"
    exit 1
fi

echo ""
echo "🔍 Detecting system..."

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
echo ""

# Check if Docker is installed
if command -v docker &> /dev/null; then
    CURRENT_VERSION=$(docker --version | awk '{print $3}' | tr -d ',')
    echo "Current Docker version: $CURRENT_VERSION"
    echo ""
    read -p "Remove current Docker? (yes/no): " remove

    if [ "$remove" = "yes" ]; then
        echo "Removing current Docker..."
        systemctl stop docker
        apt-get remove -y docker-ce docker-ce-cli containerd.io docker-compose-plugin 2>/dev/null
        apt-get purge -y docker-ce docker-ce-cli containerd.io 2>/dev/null
        rm -rf /var/lib/docker
        echo "✅ Docker removed"
    else
        echo "❌ Keeping current Docker. Installation cancelled."
        exit 1
    fi
fi

echo ""
echo "📦 Installing Docker 20.10.8 (vulnerable)..."
echo ""

# Install dependencies
apt-get update
apt-get install -y ca-certificates curl gnupg lsb-release

# Add Docker GPG key
mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/$OS/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Add Docker repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$OS \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

# Update package list
apt-get update

# Install specific vulnerable version
echo "Installing Docker 20.10.8..."
apt-get install -y \
    docker-ce=5:20.10.8~3-0~$OS-$(lsb_release -cs) \
    docker-ce-cli=5:20.10.8~3-0~$OS-$(lsb_release -cs) \
    containerd.io

if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Installation failed!"
    echo ""
    echo "Manual installation instructions:"
    echo "1. Visit: https://docs.docker.com/engine/install/"
    echo "2. Find version 20.10.8 for your OS"
    echo "3. Install manually"
    exit 1
fi

# Hold Docker version (prevent auto-upgrade)
apt-mark hold docker-ce docker-ce-cli

# Start Docker
systemctl start docker
systemctl enable docker

# Verify installation
INSTALLED_VERSION=$(docker --version | awk '{print $3}' | tr -d ',')

echo ""
echo "=============================================="
echo "✅ Installation Complete"
echo "=============================================="
echo ""
echo "Installed version: $INSTALLED_VERSION"
echo ""
echo "⚠️  VULNERABILITY STATUS:"
echo "  • CVE-2021-41091: VULNERABLE"
echo "  • This Docker version has known exploits"
echo "  • Use ONLY for educational purposes"
echo ""
echo "Next steps:"
echo "  1. Deploy lab: sudo ./deploy-lab.sh"
echo "  2. The Docker escape will work natively"
echo "  3. No permission simulation needed"
echo ""
echo "To restore secure Docker later:"
echo "  sudo apt-mark unhold docker-ce docker-ce-cli"
echo "  sudo apt-get update"
echo "  sudo apt-get install --only-upgrade docker-ce docker-ce-cli"
echo ""
echo "=============================================="
