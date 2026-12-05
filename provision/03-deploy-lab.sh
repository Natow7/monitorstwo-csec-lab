#!/bin/bash
set -euo pipefail

mkdir -p /opt/lab
cp -r /vagrant/lab/* /opt/lab/
cd /opt/lab

docker compose build
docker compose up -d

echo "Waiting for Cacti + DB to come up..."
for i in $(seq 1 30); do
  if curl -fsS -o /dev/null http://localhost/; then
    echo "Web app is responding."
    break
  fi
  sleep 2
done

echo ""
echo "=== Lab deployed ==="
echo "Visit http://192.168.56.10/ and log in with admin / admin"
echo "Then follow the README's 'One-time facilitator setup' step to add marcus."
