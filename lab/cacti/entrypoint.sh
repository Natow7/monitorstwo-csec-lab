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

echo "[*] Configuring CVE-2022-46169 vulnerability..."
mysql --host=db --user=root --password=root_cacti cacti <<EOSQL
-- Enable remote polling for CVE-2022-46169
INSERT INTO settings (name, value) VALUES ('remote_agent', '1') ON DUPLICATE KEY UPDATE value = '1';
-- Add localhost device for polling
INSERT INTO host (id, description, hostname, snmp_community, snmp_version, disabled) 
VALUES (1, 'Localhost', '127.0.0.1', 'public', 1, '') ON DUPLICATE KEY UPDATE hostname = '127.0.0.1';
-- Add data source for exploit
INSERT INTO data_local (id, host_id) VALUES (1, 1) ON DUPLICATE KEY UPDATE host_id = 1;
INSERT INTO data_template_rrd (local_data_id, rrd_name) VALUES (1, 'polling_time') ON DUPLICATE KEY UPDATE rrd_name = 'polling_time';
INSERT INTO poller_item (local_data_id, host_id, rrd_name) VALUES (1, 1, 'polling_time') ON DUPLICATE KEY UPDATE host_id = 1;
EOSQL
echo "[*] CVE-2022-46169 configured and exploitable"

echo "[*] Starting PHP-FPM and nginx..."
service php7.4-fpm start
exec nginx -g 'daemon off;'
