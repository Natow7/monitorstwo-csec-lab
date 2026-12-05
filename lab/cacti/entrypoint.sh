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

echo "[*] Starting PHP-FPM and nginx..."
service php7.4-fpm start
exec nginx -g 'daemon off;'
