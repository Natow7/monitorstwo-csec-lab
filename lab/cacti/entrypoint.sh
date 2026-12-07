#!/bin/bash
set -e

echo "[*] Waiting for database..."
until mysql --host=db --user=root --password=root_cacti -e 'select 1' >/dev/null 2>&1; do
  sleep 2
done

echo "[*] Checking cacti tables..."
if ! mysql --host=db --user=root --password=root_cacti cacti -e 'show tables' 2>/dev/null | grep -q user_auth; then
  echo "[*] First run: importing Cacti schema (includes stock admin/guest accounts)..."
  mysql --host=db --user=root --password=root_cacti cacti < /var/www/html/cacti/cacti.sql
fi

echo "[*] Enabling CVE-2022-46169 remote polling (already has hosts/data)..."
mysql --host=db --user=root --password=root_cacti cacti -e "INSERT INTO settings (name, value) VALUES ('remote_agent', '1') ON DUPLICATE KEY UPDATE value = '1';" 2>/dev/null
echo "[*] CVE-2022-46169 remote_agent enabled"

echo "[*] Starting PHP-FPM and nginx..."
service php7.4-fpm start
exec nginx -g 'daemon off;'
