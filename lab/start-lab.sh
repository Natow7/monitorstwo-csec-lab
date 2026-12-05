#!/bin/bash
# Quick start script for MonitorsTwo lab

set -e

echo "================================"
echo "MonitorsTwo Lab Startup"
echo "================================"
echo ""

# Check if running from correct directory
if [ ! -f "docker-compose.yml" ]; then
    echo "❌ Error: Run this script from the lab/ directory"
    echo "   cd /home/ozuna/Labs/htb-monitorstwo-lab/lab"
    exit 1
fi

# Check Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker not found. Please install Docker first."
    exit 1
fi

echo "🔍 Checking Docker version..."
DOCKER_VERSION=$(docker --version | grep -oP '\d+\.\d+\.\d+' | head -1)
echo "   Found: Docker $DOCKER_VERSION"

# Parse version
MAJOR=$(echo $DOCKER_VERSION | cut -d. -f1)
MINOR=$(echo $DOCKER_VERSION | cut -d. -f2)
PATCH=$(echo $DOCKER_VERSION | cut -d. -f3)

# Check if vulnerable to CVE-2021-41091
if [ "$MAJOR" -gt 20 ] || ([ "$MAJOR" -eq 20 ] && [ "$MINOR" -gt 10 ]) || ([ "$MAJOR" -eq 20 ] && [ "$MINOR" -eq 10 ] && [ "$PATCH" -ge 9 ]); then
    echo "⚠️  WARNING: Docker $DOCKER_VERSION is NOT vulnerable to CVE-2021-41091"
    echo "   The final privilege escalation (Phase 9) will not work."
    echo "   You can still complete phases 1-8 (90% of the lab)."
    echo ""
fi

# Check if images exist
if [ -f "backups/monitorstwo-images.tar" ]; then
    echo "📦 Found backup images. Checking if already loaded..."
    if ! docker images | grep -q "lab-cacti-portable"; then
        echo "   Loading images from backup..."
        docker load -i backups/monitorstwo-images.tar
        echo "   ✅ Images loaded"
    else
        echo "   ✅ Images already present"
    fi
else
    echo "📦 No backup found. Building images from Dockerfile..."
    docker compose build
    echo "   ✅ Build complete"
fi

# Start database
echo ""
echo "🚀 Starting MariaDB..."
docker compose up -d db

# Wait for DB
echo "   Waiting for database to be ready..."
for i in {1..30}; do
    if docker compose exec -T db sh -c 'mariadb-admin ping -uroot -p"$MYSQL_ROOT_PASSWORD" --silent' >/dev/null 2>&1; then
        echo "   ✅ Database ready"
        break
    fi
    sleep 2
    echo -n "."
done
echo ""

# Check if database needs restoration
echo "🔍 Checking database state..."
TABLE_COUNT=$(docker compose exec -T db sh -c 'echo "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=\"cacti\";" | mariadb -uroot -p"$MYSQL_ROOT_PASSWORD" -N' 2>/dev/null || echo "0")

if [ "$TABLE_COUNT" -lt 10 ]; then
    if [ -f "backups/monitorstwo-database.sql" ]; then
        echo "   Restoring database from backup..."
        docker compose exec -T db sh -c 'exec mariadb -uroot -p"$MYSQL_ROOT_PASSWORD"' < backups/monitorstwo-database.sql
        echo "   ✅ Database restored (includes marcus user)"
    else
        echo "   ⚠️  No backup found. Fresh database will be created."
        echo "   You'll need to manually create the marcus user via Cacti UI."
    fi
else
    echo "   ✅ Database already populated"
fi

# Start Cacti
echo ""
echo "🚀 Starting Cacti..."
docker compose up -d cacti

# Wait for Cacti
echo "   Waiting for Cacti to be ready..."
for i in {1..30}; do
    if curl -fs http://127.0.0.1:8080/cacti/ >/dev/null 2>&1; then
        echo "   ✅ Cacti ready"
        break
    fi
    sleep 2
    echo -n "."
done
echo ""

# Check marcus user on host
echo ""
echo "🔍 Checking host system..."
if id marcus &>/dev/null; then
    echo "   ✅ marcus user exists on host"
else
    echo "   ⚠️  marcus user NOT found on host"
    echo ""
    echo "   For Phase 8 (SSH access), create the user:"
    echo "   sudo useradd -m -s /bin/bash marcus"
    echo "   sudo passwd marcus   # Set password: funkymonkey"
fi

# Final status
echo ""
echo "================================"
echo "✅ Lab is running!"
echo "================================"
echo ""
echo "🌐 Web Access: http://127.0.0.1:8080/cacti/"
echo "🔑 Default Credentials: admin / admin"
echo ""
echo "📖 Next Steps:"
echo "   1. Read: LOCAL-SETUP-GUIDE.md (in parent directory)"
echo "   2. Start attacking from Phase 1: Reconnaissance"
echo ""
echo "🛑 To stop the lab:"
echo "   docker compose down"
echo ""
echo "⚠️  SECURITY: This lab is INTENTIONALLY VULNERABLE"
echo "   - Only accessible from localhost (127.0.0.1)"
echo "   - Do NOT expose to external networks"
echo "   - Shut down when not in use"
echo ""

docker compose ps
